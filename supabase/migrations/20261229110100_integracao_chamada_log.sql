-- E039 — Registro de cada chamada de saída a serviço externo.
-- Contrato: plano/contrato/dados_01_base_e_transversais.md, parte B (tabela
-- `integracao_chamada_log`); plano/contrato/permissoes.md, grupo G13 (Infra de
-- dados): tabela de infraestrutura, RLS ligada e nenhuma política — só a chave
-- de serviço e função SECURITY DEFINER chegam nela.
--
-- Divergências registradas no PROGRESSO.md:
--   D-27 — `execucao_id` nasce sem chave estrangeira: `fonte_execucao` só existe
--          na E092 e a restrição entra na E167 (plano/contrato/fks_tardias.md).
--   D-28 — a tabela não recebe `tenant_id` nem colunas de autoria: é registro de
--          infraestrutura ([SEM PADRAO] no contrato), compartilhado por todas as
--          empresas, e o registro de chamada não é ato de um usuário.
--   D-29 — a limpeza de linha com mais de 180 dias é da rotina `rotina_limpar_infra`
--          (E191), dona da tabela; aqui não há grant de delete nem gatilho de
--          updated_at (a tabela é só de inserção e leitura).
--
-- Idempotente. Reversão em supabase/rollbacks/20261229110100_revert_integracao_chamada_log.sql

-- 1. Tabela: só as colunas do contrato, mais o id.
create table if not exists public.integracao_chamada_log (
  id uuid primary key default gen_random_uuid(),
  destino text not null,
  operacao text not null,
  metodo text not null,
  url_sem_segredo text not null,
  status_http integer,
  duracao_ms integer,
  tentativa smallint not null default 1,
  erro text,
  correlacao_id uuid,
  execucao_id uuid,
  ocorrido_em timestamptz not null default now()
);

comment on table public.integracao_chamada_log is
  'Registro de cada chamada de saída a serviço externo: para depurar e para medir custo. Nunca guarda corpo de requisição com dado sensível nem cabeçalho de autenticação; a URL é gravada já sem chave, token ou senha na consulta (módulo _shared, E223).';
comment on column public.integracao_chamada_log.id is
  'Identificador da chamada registrada.';
comment on column public.integracao_chamada_log.destino is
  'Código da fonte (fonte_dados.codigo) ou do sistema de destino.';
comment on column public.integracao_chamada_log.operacao is
  'Operação chamada, no vocabulário do conector (por exemplo, consultar_embarques).';
comment on column public.integracao_chamada_log.metodo is
  'Método HTTP usado na chamada.';
comment on column public.integracao_chamada_log.url_sem_segredo is
  'URL chamada, já sem usuário e senha e com o valor de toda consulta que pareça chave, token ou assinatura trocado por ***.';
comment on column public.integracao_chamada_log.status_http is
  'Código HTTP da resposta; nulo quando a chamada não chegou a respondê.';
comment on column public.integracao_chamada_log.duracao_ms is
  'Duração da tentativa em milissegundos.';
comment on column public.integracao_chamada_log.tentativa is
  'Número da tentativa: 1 na primeira, 2 no primeiro retry, e assim por diante.';
comment on column public.integracao_chamada_log.erro is
  'Mensagem curta do erro (até 500 caracteres), sem corpo de resposta com dado de fonte paga nem cabeçalho de autenticação.';
comment on column public.integracao_chamada_log.correlacao_id is
  'Identificador da execução que gerou a chamada; o mesmo de fonte_execucao.correlacao_id.';
comment on column public.integracao_chamada_log.execucao_id is
  'Execução de fonte a que a chamada pertence; a chave estrangeira entra na E167.';
comment on column public.integracao_chamada_log.ocorrido_em is
  'Momento da chamada; linha com mais de 180 dias é apagada por rotina_limpar_infra (E191).';

-- 2. Restrições de sanidade dos números e do retry.
alter table public.integracao_chamada_log drop constraint if exists ck_integracao_chamada_log_tentativa;
alter table public.integracao_chamada_log add constraint ck_integracao_chamada_log_tentativa
  check (tentativa >= 1);

alter table public.integracao_chamada_log drop constraint if exists ck_integracao_chamada_log_duracao;
alter table public.integracao_chamada_log add constraint ck_integracao_chamada_log_duracao
  check (duracao_ms is null or duracao_ms >= 0);

alter table public.integracao_chamada_log drop constraint if exists ck_integracao_chamada_log_status;
alter table public.integracao_chamada_log add constraint ck_integracao_chamada_log_status
  check (status_http is null or status_http between 100 and 599);

alter table public.integracao_chamada_log drop constraint if exists ck_integracao_chamada_log_erro;
alter table public.integracao_chamada_log add constraint ck_integracao_chamada_log_erro
  check (erro is null or char_length(erro) <= 500);

-- 3. Índices: o caminho por destino e tempo (depuração e custo) e o por correlação.
create index if not exists idx_integracao_chamada_log_destino
  on public.integracao_chamada_log (destino, ocorrido_em desc);

create index if not exists idx_integracao_chamada_log_correlacao
  on public.integracao_chamada_log (correlacao_id);

create index if not exists idx_integracao_chamada_log_execucao
  on public.integracao_chamada_log (execucao_id);

-- 4. G13: RLS ligada, nenhuma política, nada para anon nem authenticated.
alter table public.integracao_chamada_log enable row level security;

revoke all on public.integracao_chamada_log from public, anon, authenticated;
grant select, insert on public.integracao_chamada_log to service_role;

-- 5. Prova dentro da migração: o que esta etapa prometeu está de pé.
do $prova$
declare
  v_pol integer;
  v_fk integer;
  v_etapa boolean;
  v_faltando text;
begin
  if to_regclass('public.integracao_chamada_log') is null then
    raise exception 'E039: tabela public.integracao_chamada_log ausente';
  end if;

  if not (select relrowsecurity from pg_class
           where oid = 'public.integracao_chamada_log'::regclass) then
    raise exception 'E039: integracao_chamada_log sem RLS';
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'integracao_chamada_log';
  if v_pol <> 0 then
    raise exception 'E039: integracao_chamada_log e infraestrutura e nao pode ter politica (tem %)', v_pol;
  end if;

  -- A etapa E167 (plano/contrato/fks_tardias.md) muda esta tabela; depois
  -- dela esta prova deixa de valer. Pergunta pelo nome da etapa por SQL
  -- dinamico: antes da E166a a funcao nem existe.
  v_etapa := false;
  if to_regclass('public.comentario') is not null
     and exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_fase_aplicada') then
    execute 'select public.comex_fase_aplicada(''F12'', ''E167'')' into v_etapa;
  end if;
  if not v_etapa then
    select count(*) into v_fk from pg_constraint
     where conrelid = 'public.integracao_chamada_log'::regclass and contype = 'f';
    if v_fk <> 0 then
      raise exception 'E039: integracao_chamada_log nao pode ter a chave de execucao ainda (tem %)', v_fk;
    end if;
  end if;

  if exists (
    select 1 from information_schema.columns
     where table_schema = 'public' and table_name = 'integracao_chamada_log'
       and column_name = 'tenant_id'
  ) then
    raise exception 'E039: integracao_chamada_log nao tem tenant_id';
  end if;

  foreach v_faltando in array array['idx_integracao_chamada_log_destino',
                                    'idx_integracao_chamada_log_correlacao']
  loop
    if to_regclass('public.' || v_faltando) is null then
      raise exception 'E039: indice ausente em integracao_chamada_log: %', v_faltando;
    end if;
  end loop;

  foreach v_faltando in array array['anon', 'authenticated']
  loop
    if has_table_privilege(v_faltando, 'public.integracao_chamada_log', 'select')
       or has_table_privilege(v_faltando, 'public.integracao_chamada_log', 'insert') then
      raise exception 'E039: % alcanca integracao_chamada_log', v_faltando;
    end if;
  end loop;

  if not has_table_privilege('service_role', 'public.integracao_chamada_log', 'select')
     or not has_table_privilege('service_role', 'public.integracao_chamada_log', 'insert') then
    raise exception 'E039: service_role precisa ler e gravar integracao_chamada_log';
  end if;
end
$prova$;