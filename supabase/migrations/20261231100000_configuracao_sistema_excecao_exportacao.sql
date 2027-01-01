-- E033: configuracao_sistema (parametros gerais por empresa) e excecao_exportacao
-- (a unica porta pela qual algum dado sai do sistema). Contrato:
-- plano/contrato/dados_01_base_e_transversais.md (parte B) e regras_complementares.
--
-- Sem linha vigente em excecao_exportacao, nenhuma exportacao acontece: a tela
-- nao mostra o botao (usuario_pode_exportar) e a funcao de exportacao recusa.
-- As duas tabelas nao tem cancelado_em: configuracao_sistema e tabela de
-- parametro e excecao_exportacao tem fim proprio (revogada_em/revogada_por).

create table if not exists public.configuracao_sistema (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  chave text not null,
  valor jsonb not null,
  descricao text not null,
  tipo_valor text not null,
  editavel_por text not null default 'admin',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint ck_configuracao_sistema_chave check (chave ~ '^[a-z][a-z0-9_]*$'),
  constraint ck_configuracao_sistema_descricao check (nullif(btrim(descricao), '') is not null),
  constraint ck_configuracao_sistema_tipo
    check (tipo_valor in ('texto', 'numero', 'booleano', 'lista', 'objeto')),
  constraint ck_configuracao_sistema_editavel_por
    check (editavel_por in ('admin', 'diretor', 'coordinator', 'buyer', 'finance')),
  -- O tipo declarado tem que bater com o json que esta gravado. Sem isso, a
  -- tela que le "tolerancia_eta_dias" como numero recebe texto e cala o alerta.
  constraint ck_configuracao_sistema_valor_conforme_tipo
    check (
      valor <> 'null'::jsonb
      and case tipo_valor
            when 'texto' then jsonb_typeof(valor) = 'string'
            when 'numero' then jsonb_typeof(valor) = 'number'
            when 'booleano' then jsonb_typeof(valor) = 'boolean'
            when 'lista' then jsonb_typeof(valor) = 'array'
            else jsonb_typeof(valor) = 'object'
          end
    ),
  constraint uq_configuracao_sistema_chave unique (tenant_id, chave)
);

comment on table public.configuracao_sistema is
  'Parametros gerais do sistema, por empresa. Toda rotina e toda tela le daqui; nao ha valor fixo no codigo.';
comment on column public.configuracao_sistema.valor is
  'Parametro em json, sempre conforme o tipo_valor: texto e string, numero e number, booleano e true/false, lista e array, objeto e objeto.';
comment on column public.configuracao_sistema.editavel_por is
  'Papel minimo que pode alterar esta chave. Quem esta abaixo dele nao altera, nem sendo coordenador.';
comment on column public.configuracao_sistema.descricao is
  'O que o parametro faz, em portugues, para a tela de configuracao mostrar sem redigitar.';

create index if not exists idx_configuracao_sistema_tenant_id on public.configuracao_sistema (tenant_id);
create index if not exists idx_configuracao_sistema_tipo_valor on public.configuracao_sistema (tipo_valor);

drop trigger if exists a_fill_tenant_id on public.configuracao_sistema;
create trigger a_fill_tenant_id
  before insert on public.configuracao_sistema
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_configuracao_sistema_updated_at on public.configuracao_sistema;
create trigger trg_configuracao_sistema_updated_at
  before update on public.configuracao_sistema
  for each row execute function public.comex_marcar_atualizacao();

alter table public.configuracao_sistema enable row level security;

drop policy if exists tenant_isolation_configuracao_sistema on public.configuracao_sistema;
create policy tenant_isolation_configuracao_sistema on public.configuracao_sistema
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G10: todos da empresa leem os parametros (as telas dependem deles).
drop policy if exists configuracao_sistema_leitura on public.configuracao_sistema;
create policy configuracao_sistema_leitura on public.configuracao_sistema
  for select to authenticated
  using (
    public.comex_papel_em(
      array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
    )
  );

-- G10: grava coordenador e administrador; cada chave ainda respeita
-- editavel_por, conferido por gatilho porque depende do OLD.
drop policy if exists configuracao_sistema_insercao on public.configuracao_sistema;
create policy configuracao_sistema_insercao on public.configuracao_sistema
  for insert to authenticated
  with check (
    public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])
  );

drop policy if exists configuracao_sistema_alteracao on public.configuracao_sistema;
create policy configuracao_sistema_alteracao on public.configuracao_sistema
  for update to authenticated
  using (public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]))
  with check (public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]));

revoke all on public.configuracao_sistema from anon;
revoke delete on public.configuracao_sistema from authenticated;
grant select, insert, update on public.configuracao_sistema to authenticated;
grant all on public.configuracao_sistema to service_role;

create table if not exists public.excecao_exportacao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  usuario_id uuid not null,
  escopo text not null,
  motivo text not null,
  autorizada_por text not null,
  evidencia_anexo_id uuid references public.anexo (id),
  valida_de timestamptz not null default now(),
  valida_ate timestamptz not null,
  revogada_em timestamptz,
  revogada_por uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint ck_excecao_exportacao_escopo
    check (escopo = '*' or escopo ~ '^/[a-z0-9_/?=-]*$'),
  constraint ck_excecao_exportacao_motivo check (nullif(btrim(motivo), '') is not null),
  constraint ck_excecao_exportacao_autorizada_por
    check (nullif(btrim(autorizada_por), '') is not null),
  constraint ck_excecao_exportacao_validade check (valida_ate > valida_de),
  constraint ck_excecao_exportacao_revogacao
    check (revogada_em is null or revogada_em >= valida_de)
);

comment on table public.excecao_exportacao is
  'Excecao a regra de que nenhuma informacao sai do sistema. So o dono concede, por escrito (evidencia_anexo_id) e com prazo. Sem linha vigente aqui, a exportacao e recusada.';
comment on column public.excecao_exportacao.escopo is
  'Rota da tela, codigo do relatorio ou * para tudo. Toda tela e todo relatorio conferem o proprio escopo.';
comment on column public.excecao_exportacao.autorizada_por is
  'Nome do dono que autorizou, por escrito. A autorizacao escrita fica em evidencia_anexo_id.';
comment on column public.excecao_exportacao.evidencia_anexo_id is
  'Anexo com a autorizacao escrita. E o que o dono assinou; sem ele a excecao nao vale.';
comment on column public.excecao_exportacao.revogada_em is
  'Fim proprio da excecao. Revogada nao autoriza mais nada e nao volta atras.';

create index if not exists idx_excecao_exportacao_usuario_id on public.excecao_exportacao (usuario_id, valida_ate);
create index if not exists idx_excecao_exportacao_tenant_id on public.excecao_exportacao (tenant_id);
create index if not exists idx_excecao_exportacao_evidencia_anexo_id on public.excecao_exportacao (evidencia_anexo_id);

drop trigger if exists a_fill_tenant_id on public.excecao_exportacao;
create trigger a_fill_tenant_id
  before insert on public.excecao_exportacao
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_excecao_exportacao_updated_at on public.excecao_exportacao;
create trigger trg_excecao_exportacao_updated_at
  before update on public.excecao_exportacao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.excecao_exportacao enable row level security;

drop policy if exists tenant_isolation_excecao_exportacao on public.excecao_exportacao;
create policy tenant_isolation_excecao_exportacao on public.excecao_exportacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- G26: leem coordenador, diretor e administrador, mais o proprio dono da excecao.
drop policy if exists excecao_exportacao_leitura on public.excecao_exportacao;
create policy excecao_exportacao_leitura on public.excecao_exportacao
  for select to authenticated
  using (
    public.comex_papel_em(array['coordinator', 'diretor', 'admin']::public.app_role[])
    or usuario_id = (select auth.uid())
  );

drop policy if exists excecao_exportacao_insercao on public.excecao_exportacao;
create policy excecao_exportacao_insercao on public.excecao_exportacao
  for insert to authenticated
  with check (public.comex_papel_em(array['diretor', 'admin']::public.app_role[]));

-- Revogar e alterar prazos: diretor e administrador. A tabela nao tem DELETE.
drop policy if exists excecao_exportacao_alteracao on public.excecao_exportacao;
create policy excecao_exportacao_alteracao on public.excecao_exportacao
  for update to authenticated
  using (public.comex_papel_em(array['diretor', 'admin']::public.app_role[]))
  with check (public.comex_papel_em(array['diretor', 'admin']::public.app_role[]));

revoke all on public.excecao_exportacao from anon;
revoke delete on public.excecao_exportacao from authenticated;
grant select, insert, update on public.excecao_exportacao to authenticated;
grant all on public.excecao_exportacao to service_role;

-- Parametros iniciais (regras_complementares.md). Nasce uma linha por chave em
-- cada empresa: a rotina roda para toda tenant existente e quem criar empresa
-- depois recebe os padroes pela mesma funcao.
create or replace function public.configuracao_sistema_semear(p_tenant_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_quantidade integer;
begin
  if p_tenant_id is null then
    raise exception 'Semear configuracao exige a empresa.' using errcode = '22004';
  end if;
  if not exists (select 1 from public.tenants t where t.id = p_tenant_id) then
    raise exception 'Empresa % nao existe.' , p_tenant_id using errcode = '23503';
  end if;

  insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
  select p_tenant_id, p.chave, p.valor, p.descricao, p.tipo_valor, p.editavel_por
    from (values
      ('empresa_padrao_rotinas', '{"matriz": true}'::jsonb,
       'Empresa usada pelas rotinas e conectores que gravam sem usuario. A matriz importadora nasce marcada com matriz verdadeiro.',
       'objeto', 'admin'),
      ('recebimento_modo', '"comex"'::jsonb,
       'Onde o recebimento e lancado: comex lanca aqui; estoki so espelha.',
       'texto', 'admin'),
      ('link_publico_processo_ativo', 'false'::jsonb,
       'Liga o link publico de acompanhamento do processo para o parceiro. Nasce desligado: so o dono liga.',
       'booleano', 'admin'),
      ('link_publico_despesa_ativo', 'false'::jsonb,
       'Liga o link publico de lancamento de despesa pelo parceiro. Nasce desligado: so o dono liga.',
       'booleano', 'admin'),
      ('alcada_pagamento_usd', '0'::jsonb,
       'Valor em dolar a partir do qual o pagamento ao exterior pede segunda aprovacao: 0 pede em todo pagamento.',
       'numero', 'diretor'),
      ('estado_sede', '""'::jsonb,
       'Estado da sede, usado no comparador e no simulador. A tela pede enquanto estiver vazio.',
       'texto', 'admin'),
      ('moeda_padrao', '"USD"'::jsonb,
       'Moeda que vem escolhida nos formularios.',
       'texto', 'admin'),
      ('remetente_email', '""'::jsonb,
       'Remetente dos avisos e convites. Vazio quer dizer que nenhum e-mail sai.',
       'texto', 'admin'),
      ('tolerancia_conferencia_peso_pct', '0'::jsonb,
       'Diferenca de peso, em porcentagem, aceita na conferencia cruzada sem virar divergencia.',
       'numero', 'admin'),
      ('tolerancia_conferencia_valor_pct', '0'::jsonb,
       'Diferenca de valor, em porcentagem, aceita na conferencia cruzada sem virar divergencia.',
       'numero', 'admin'),
      ('radar_margem_seguranca_pct', '5'::jsonb,
       'Margem de seguranca, em porcentagem, para avisar antes de passar do limite.',
       'numero', 'admin'),
      ('tolerancia_eta_dias', '2'::jsonb,
       'Atraso em dias que nao dispara o alerta ETA_MUDOU.',
       'numero', 'admin'),
      ('margem_erro_cenarios_pct', '3'::jsonb,
       'Diferenca, em porcentagem, menor que o empate entre cenarios no comparador.',
       'numero', 'admin'),
      ('teto_ia_usd_mes', '0'::jsonb,
       'Teto mensal em dolar gasto com IA. Zero deixa a IA desligada.',
       'numero', 'admin')
    ) as p (chave, valor, descricao, tipo_valor, editavel_por)
  on conflict (tenant_id, chave) do nothing;

  get diagnostics v_quantidade = row_count;
  return v_quantidade;
end;
$fn$;

comment on function public.configuracao_sistema_semear(uuid) is
  'Grava os parametros iniciais das regras complementares na empresa. Nao sobrescreve chave ja existente: rodar de novo so acrescenta o que faltar.';

revoke all on function public.configuracao_sistema_semear(uuid) from public, anon, authenticated;
grant execute on function public.configuracao_sistema_semear(uuid) to service_role;

select public.configuracao_sistema_semear(t.id) from public.tenants t;

do $prova$
declare
  v_falhas text[] := '{}';
  v_qtd integer;
begin
  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'configuracao_sistema';
  if v_qtd <> 11 then
    v_falhas := v_falhas || array['configuracao_sistema deveria ter 11 colunas (5 do contrato e 6 padrao); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'excecao_exportacao';
  if v_qtd <> 15 then
    v_falhas := v_falhas || array['excecao_exportacao deveria ter 15 colunas (9 do contrato e 6 padrao); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd from pg_policies where schemaname = 'public' and tablename = 'configuracao_sistema';
  if v_qtd not in (4, 5) then
    v_falhas := v_falhas || array['configuracao_sistema deveria ter 4 politicas (5 com a insercao da E033/100100); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd from pg_policies where schemaname = 'public' and tablename = 'excecao_exportacao';
  if v_qtd not in (4, 6) then
    v_falhas := v_falhas || array['excecao_exportacao deveria ter 4 politicas (6 com as 2 da E033/100100); tem ' || v_qtd];
  end if;

  if not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'configuracao_sistema'
       and policyname = 'tenant_isolation_configuracao_sistema' and permissive = 'RESTRICTIVE'
  ) then
    v_falhas := v_falhas || array['falta a politica restritiva de empresa em configuracao_sistema'];
  end if;

  if not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'excecao_exportacao'
       and policyname = 'tenant_isolation_excecao_exportacao' and permissive = 'RESTRICTIVE'
  ) then
    v_falhas := v_falhas || array['falta a politica restritiva de empresa em excecao_exportacao'];
  end if;

  if has_table_privilege('authenticated', 'public.configuracao_sistema', 'delete') then
    v_falhas := v_falhas || array['authenticated nao pode ter delete em configuracao_sistema'];
  end if;

  if has_table_privilege('authenticated', 'public.excecao_exportacao', 'delete') then
    v_falhas := v_falhas || array['authenticated nao pode ter delete em excecao_exportacao'];
  end if;

  if has_table_privilege('anon', 'public.configuracao_sistema', 'select')
     or has_table_privilege('anon', 'public.excecao_exportacao', 'select') then
    v_falhas := v_falhas || array['anon nao le nem configuracao_sistema nem excecao_exportacao'];
  end if;

  if not exists (
    select 1 from pg_trigger
     where tgrelid = 'public.configuracao_sistema'::regclass and tgname = 'trg_configuracao_sistema_updated_at'
  ) then
    v_falhas := v_falhas || array['falta o gatilho trg_configuracao_sistema_updated_at'];
  end if;

  if not exists (
    select 1 from pg_trigger
     where tgrelid = 'public.excecao_exportacao'::regclass and tgname = 'trg_excecao_exportacao_updated_at'
  ) then
    v_falhas := v_falhas || array['falta o gatilho trg_excecao_exportacao_updated_at'];
  end if;

  if not exists (
    select 1 from pg_constraint
     where conrelid = 'public.excecao_exportacao'::regclass
       and confrelid = 'public.anexo'::regclass and contype = 'f'
  ) then
    v_falhas := v_falhas || array['falta a chave estrangeira de evidencia_anex_id para anexo'];
  end if;

  if not exists (
    select 1 from pg_constraint
     where conrelid = 'public.excecao_exportacao'::regclass and conname = 'uq_excecao_exportacao_validade'
        or (conrelid = 'public.excecao_exportacao'::regclass and contype = 'c' and pg_get_constraintdef(oid) like '%valida_ate > valida_de%')
  ) then
    v_falhas := v_falhas || array['falta a conferencia de validade da excecao'];
  end if;

  -- Todo parametro inicial tem que ter entrado em toda empresa, com o tipo certo.
  select count(*) into v_qtd
    from public.tenants t
   where (select count(*) from public.configuracao_sistema c where c.tenant_id = t.id) <> 14;
  if v_qtd > 0 then
    v_falhas := v_falhas || array[v_qtd || ' empresa(s) sem os 14 parametros iniciais'];
  end if;
  if not exists (select 1 from public.tenants) and exists (select 1 from public.configuracao_sistema) then
    v_falhas := v_falhas || array['parametro sem empresa: configuracao_sistema deveria estar vazia'];
  end if;

  if exists (
    select 1 from public.configuracao_sistema
     where (chave = 'recebimento_modo' and valor <> '"comex"'::jsonb)
        or (chave = 'radar_margem_seguranca_pct' and valor <> '5'::jsonb)
        or (chave = 'link_publico_processo_ativo' and valor <> 'false'::jsonb)
        or (chave = 'alcada_pagamento_usd' and valor <> '0'::jsonb)
  ) then
    v_falhas := v_falhas || array['parametro inicial com valor diferente do contrato'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
