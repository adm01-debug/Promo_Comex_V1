-- --------------------------------------------------------------------------
-- E033 (parte do trabalho F03, recuperada das PRs #34/#37/#40/#41).
-- A E033 da main (20261231100000 e 20261231100100) ja define tabelas, politicas,
-- grants, configuracao_proteger e usuario_pode_exportar. Este arquivo acrescenta
-- o que so existia no trabalho descartado, ajustado ao contrato da main:
--   configuracao_do_sistema: leitura da chave pela empresa da sessao;
--   configuracao_sistema_conferir_valor: valor conforme tipo_valor;
--   configuracao_sistema_conferir_papel: papel minimo da chave, inclusive no INSERT;
--   excecao_exportacao.valida_ate opcional: a main exige prazo, entao sem validade o prazo e 1 ano.
-- Nada aqui recria tabela, politica ou grant que a main ja tenha.
-- --------------------------------------------------------------------------

-- --------------------------------------------------------------------------
-- E033 - configuracao_sistema e excecao_exportacao.
-- Parametros gerais por empresa e a excecao, dada pelo dono por escrito e
-- com prazo, a regra de que nenhuma informacao sai do sistema.
-- Contrato: plano/contrato/dados_01_base_e_transversais.md (as duas tabelas),
-- plano/contrato/regras_complementares.md (parametros iniciais) e
-- plano/contrato/permissoes.md (G10).
-- --------------------------------------------------------------------------

begin;

do $ver$ begin if to_regclass('public.configuracao_sistema') is null then raise exception 'E033: configuracao_sistema precisa vir da 20261231100000'; end if; end; $ver$;

comment on table public.configuracao_sistema is
  'Parametros gerais do sistema, por empresa (E033). Cada chave tem papel minimo em editavel_por; coordinator alterando chave editavel_por = admin e recusado.';
comment on column public.configuracao_sistema.editavel_por is
  'Papel minimo que pode alterar a chave: coordinator, diretor ou admin.';
comment on column public.configuracao_sistema.valor is
  'Valor em jsonb: o tipo esta declarado em tipo_valor e e conferido pelo gatilho configuracao_sistema_conferir_valor.';

create index if not exists idx_configuracao_sistema_tenant_id on public.configuracao_sistema (tenant_id);

drop trigger if exists a_fill_tenant_id on public.configuracao_sistema;
create trigger a_fill_tenant_id
  before insert on public.configuracao_sistema
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_configuracao_sistema_updated_at on public.configuracao_sistema;
create trigger trg_configuracao_sistema_updated_at
  before update on public.configuracao_sistema
  for each row execute function public.comex_marcar_atualizacao();

-- O valor tem de casar com o tipo declarado em tipo_valor; sem isso uma chave
-- marcada como booleano aceitaria "sim" e quebraria quem le com ->> 'valor'.
create or replace function public.configuracao_sistema_conferir_valor()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.tipo_valor = 'texto' and jsonb_typeof(new.valor) <> 'string' then
    raise exception 'CX040: a chave % e do tipo texto e o valor nao e texto.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'numero' and jsonb_typeof(new.valor) <> 'number' then
    raise exception 'CX040: a chave % e do tipo numero e o valor nao e numero.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'booleano' and jsonb_typeof(new.valor) <> 'boolean' then
    raise exception 'CX040: a chave % e do tipo booleano e o valor nao e booleano.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'lista' and jsonb_typeof(new.valor) <> 'array' then
    raise exception 'CX040: a chave % e do tipo lista e o valor nao e lista.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'objeto' and jsonb_typeof(new.valor) <> 'object' then
    raise exception 'CX040: a chave % e do tipo objeto e o valor nao e objeto.', new.chave
      using errcode = '22023';
  end if;

  if tg_op = 'UPDATE'
     and (new.chave is distinct from old.chave
          or new.tenant_id is distinct from old.tenant_id) then
    raise exception 'CX040: a chave e a empresa de configuracao_sistema nao mudam; troque o valor.'
      using errcode = '22023';
  end if;

  return new;
end;
$$;

revoke all on function public.configuracao_sistema_conferir_valor() from public, anon, authenticated;

drop trigger if exists trg_configuracao_sistema_valor on public.configuracao_sistema;
create trigger trg_configuracao_sistema_valor
  before insert or update on public.configuracao_sistema
  for each row execute function public.configuracao_sistema_conferir_valor();

-- Leitura de uma chave para as funcoes e rotinas: devolve o valor jsonb ou o
-- padrao informado. Nao expoe a tabela e nao depende do papel de quem chama
-- porque quem chama e codigo de servidor.
create or replace function public.configuracao_do_sistema(p_chave text, p_padrao jsonb default null)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select coalesce(
    (select valor from public.configuracao_sistema
      where tenant_id = public.current_tenant_id()
        and chave = p_chave),
    p_padrao
  );
$$;

comment on function public.configuracao_do_sistema(text, jsonb) is
  'Le uma chave de configuracao da empresa da sessao (E033); devolve p_padrao quando a chave nao existe.';

revoke all on function public.configuracao_do_sistema(text, jsonb) from public, anon;
grant execute on function public.configuracao_do_sistema(text, jsonb) to authenticated, service_role;

alter table public.configuracao_sistema enable row level security;

drop policy if exists tenant_isolation_configuracao_sistema on public.configuracao_sistema;
create policy tenant_isolation_configuracao_sistema on public.configuracao_sistema
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G10: todos da empresa leem; coordinator e admin criam; admin altera; o papel
-- minimo da chave (editavel_por) e conferido pelo gatilho abaixo.
drop policy if exists configuracao_sistema_leitura on public.configuracao_sistema;
create policy configuracao_sistema_leitura on public.configuracao_sistema
  for select to authenticated
  using (true);

drop policy if exists configuracao_sistema_criacao on public.configuracao_sistema;
create policy configuracao_sistema_criacao on public.configuracao_sistema
  for insert to authenticated
  with check (comex_papel_em(array['coordinator', 'diretor', 'admin']::public.app_role[]));

drop policy if exists configuracao_sistema_alteracao on public.configuracao_sistema;
create policy configuracao_sistema_alteracao on public.configuracao_sistema
  for update to authenticated
  using (comex_papel_em(array['coordinator', 'diretor', 'admin']::public.app_role[]))
  with check (comex_papel_em(array['coordinator', 'diretor', 'admin']::public.app_role[]));

grant select, insert, update on public.configuracao_sistema to authenticated;
revoke all on public.configuracao_sistema from anon;
grant all on public.configuracao_sistema to service_role;

-- A politica acima deixa o coordinator tocar a linha; a recusa por papel
-- minimo da chave (editavel_por) e feita aqui, porque RLS nao ve OLD.
create or replace function public.configuracao_sistema_conferir_papel()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_e_admin    boolean;
  v_e_diretor  boolean;
  v_tem_sessao boolean;
begin
  -- Sem usuario na sessao (rotina, service_role, carga) passa: a carga e as
  -- rotinas gravam com a empresa em current_setting, nao pelo token.
  v_tem_sessao := (select auth.uid()) is not null;
  if not v_tem_sessao then
    return new;
  end if;

  v_e_admin := public.comex_papel_em(array['admin']::public.app_role[]);
  v_e_diretor := v_e_admin
    or public.comex_papel_em(array['diretor']::public.app_role[]);

  if new.editavel_por = 'admin' and not v_e_admin then
    raise exception 'CX000: a chave % so e alterada por administrador.', new.chave
      using errcode = '42501';
  end if;

  if new.editavel_por = 'diretor' and not v_e_diretor then
    raise exception 'CX000: a chave % so e alterada por diretor ou administrador.', new.chave
      using errcode = '42501';
  end if;

  if new.editavel_por = 'coordinator' and not v_e_diretor
     and not public.comex_papel_em(array['coordinator']::public.app_role[]) then
    raise exception 'CX000: a chave % so e alterada por coordenador, diretor ou administrador.', new.chave
      using errcode = '42501';
  end if;

  return new;
end;
$$;

revoke all on function public.configuracao_sistema_conferir_papel() from public, anon, authenticated;

drop trigger if exists trg_configuracao_sistema_papel on public.configuracao_sistema;
create trigger trg_configuracao_sistema_papel
  before insert or update on public.configuracao_sistema
  for each row execute function public.configuracao_sistema_conferir_papel();

-- --------------------------------------------------------------------------

do $ver2$ begin if to_regclass('public.excecao_exportacao') is null then raise exception 'E033: excecao_exportacao precisa vir da 20261231100000'; end if; end; $ver2$;


create index if not exists idx_excecao_exportacao_usuario on public.excecao_exportacao (usuario_id, valida_ate);
create index if not exists idx_excecao_exportacao_tenant_id on public.excecao_exportacao (tenant_id);

drop trigger if exists a_fill_tenant_id on public.excecao_exportacao;
create trigger a_fill_tenant_id
  before insert on public.excecao_exportacao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_excecao_exportacao_updated_at on public.excecao_exportacao;
create trigger trg_excecao_exportacao_updated_at
  before update on public.excecao_exportacao
  for each row execute function public.comex_marcar_atualizacao();

-- A funcao que a tela consulta antes de mostrar o botao de exportar. Falsa sem
-- linha vigente; verdadeira com linha vigente para o escopo ou para *; falsa
-- A main (20261231100100) faz valida_ate obrigatoria. A tela de excecao do trabalho
-- F03 permite conceder sem prazo: sem validade, o prazo e de 1 ano (nunca eterno).
alter table public.excecao_exportacao
  alter column valida_ate drop not null;

alter table public.excecao_exportacao
  drop constraint if exists ck_excecao_exportacao_valida_ate;

alter table public.excecao_exportacao
  add constraint ck_excecao_exportacao_valida_ate
  check (valida_ate is null or valida_ate > valida_de);

create or replace function public.excecao_exportacao_padrao()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
begin
  if new.valida_ate is null then
    new.valida_ate := new.valida_de + interval '1 year';
  end if;
  return new;
end;
$fn$;

comment on function public.excecao_exportacao_padrao() is
  'Gatilho de excecao_exportacao: sem prazo informado, vale por 1 ano a partir de valida_de. Nenhuma excecao fica eterna.';

revoke all on function public.excecao_exportacao_padrao() from public, anon, authenticated;

drop trigger if exists trg_excecao_exportacao_padrao on public.excecao_exportacao;
create trigger trg_excecao_exportacao_padrao
  before insert or update on public.excecao_exportacao
  for each row execute function public.excecao_exportacao_padrao();


-- --------------------------------------------------------------------------
-- Prova (padrao das migrations do Comex).
-- --------------------------------------------------------------------------
do $prova$
declare
  v_falhas text[] := '{}';
  v_n integer;
  v_tenant uuid;
  v_validade timestamptz;
begin
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'configuracao_do_sistema' and p.prosecdef) then
    v_falhas := v_falhas || array['E033: falta configuracao_do_sistema security definer'];
  end if;

  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public'
                and p.proname in ('configuracao_do_sistema', 'configuracao_sistema_conferir_valor',
                                  'configuracao_sistema_conferir_papel', 'excecao_exportacao_padrao')
                and not exists (select 1 from unnest(coalesce(p.proconfig, '{}'::text[])) c
                                 where c like 'search_path=%')) then
    v_falhas := v_falhas || array['E033: funcoes sem search_path fixo'];
  end if;

  if has_function_privilege('anon', 'public.configuracao_do_sistema(text, jsonb)', 'execute') then
    v_falhas := v_falhas || array['E033: anon executa configuracao_do_sistema'];
  end if;

  select count(*) into v_n from pg_trigger
   where tgrelid = 'public.configuracao_sistema'::regclass
     and tgname in ('trg_configuracao_sistema_valor', 'trg_configuracao_sistema_papel');
  if v_n <> 2 then
    v_falhas := v_falhas || array['E033: gatilhos de valor/papel: ' || v_n || ', esperado 2'];
  end if;

  if not exists (select 1 from pg_trigger
                  where tgrelid = 'public.excecao_exportacao'::regclass
                    and tgname = 'trg_excecao_exportacao_padrao') then
    v_falhas := v_falhas || array['E033: falta trg_excecao_exportacao_padrao'];
  end if;

  -- valor fora do tipo e recusado
  begin
    insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
    select t.id, 'prova_valor_errado', '"texto"'::jsonb, 'prova', 'numero', 'admin'
      from public.tenants t limit 1;
    v_falhas := v_falhas || array['E033: valor texto aceito como numero'];
  exception when check_violation or raise_exception or data_exception then
    null;
  end;

  -- excecao sem prazo recebe 1 ano
  select t.id into v_tenant from public.tenants t limit 1;
  if v_tenant is not null then
    insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por)
    values (v_tenant, gen_random_uuid(), '/prova', 'prova', 'dono')
    returning valida_ate into v_validade;
    if v_validade is null or v_validade < now() + interval '11 months' then
      v_falhas := v_falhas || array['E033: excecao sem prazo nao recebeu 1 ano'];
    end if;
    delete from public.excecao_exportacao where escopo = '/prova';
    delete from public.configuracao_sistema where chave = 'prova_valor_errado';
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033 (rotinas): %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
