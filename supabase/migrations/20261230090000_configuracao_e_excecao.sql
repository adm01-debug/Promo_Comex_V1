-- --------------------------------------------------------------------------
-- E033 - configuracao_sistema e excecao_exportacao.
-- Parametros gerais por empresa e a excecao, dada pelo dono por escrito e
-- com prazo, a regra de que nenhuma informacao sai do sistema.
-- Contrato: plano/contrato/dados_01_base_e_transversais.md (as duas tabelas),
-- plano/contrato/regras_complementares.md (parametros iniciais) e
-- plano/contrato/permissoes.md (G10).
-- --------------------------------------------------------------------------

begin;

create table if not exists public.configuracao_sistema (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants (id) on delete restrict,
  chave        text not null,
  valor        jsonb not null,
  descricao    text not null,
  tipo_valor   text not null,
  editavel_por text not null default 'admin',
  created_at   timestamptz not null default now(),
  created_by   uuid,
  updated_at   timestamptz not null default now(),
  updated_by   uuid,
  constraint uq_configuracao_sistema_chave unique (tenant_id, chave),
  constraint ck_configuracao_sistema_tipo
    check (tipo_valor in ('texto', 'numero', 'booleano', 'lista', 'objeto')),
  constraint ck_configuracao_sistema_editavel_por
    check (editavel_por in ('coordinator', 'diretor', 'admin'))
);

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

create table if not exists public.excecao_exportacao (
  id                 uuid primary key default gen_random_uuid(),
  tenant_id          uuid not null references public.tenants (id) on delete restrict,
  usuario_id         uuid not null,
  escopo             text not null,
  motivo             text not null,
  autorizada_por     text not null,
  evidencia_anexo_id uuid references public.anexo (id) on delete restrict,
  valida_de          timestamptz not null default now(),
  valida_ate         timestamptz,
  revogada_em        timestamptz,
  revogada_por       uuid,
  created_at         timestamptz not null default now(),
  created_by         uuid,
  updated_at         timestamptz not null default now(),
  updated_by         uuid,
  constraint ck_excecao_exportacao_prazo
    check (valida_ate is null or valida_ate > valida_de),
  constraint ck_excecao_exportacao_revogacao
    check ((revogada_em is null) = (revogada_por is null))
);

comment on table public.excecao_exportacao is
  'Excecao, concedida pelo dono por escrito e com prazo, a regra de que nenhuma informacao sai do sistema (E033). Sem linha vigente, nenhum botao de exportar aparece e usuario_pode_exportar recusa.';
comment on column public.excecao_exportacao.escopo is
  'Rota da tela, codigo do relatorio ou * (vale para qualquer escopo).';
comment on column public.excecao_exportacao.autorizada_por is
  'Nome do dono que autorizou; a autorizacao escrita vai em evidencia_anexo_id.';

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
-- depois de valida_ate e depois de revogada_em.
create or replace function public.usuario_pode_exportar(p_escopo text)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
      from public.excecao_exportacao e
     where e.usuario_id = auth.uid()
       and e.tenant_id = public.current_tenant_id()
       and e.escopo in (p_escopo, '*')
       and e.revogada_em is null
       and e.valida_de <= now()
       and (e.valida_ate is null or e.valida_ate > now())
  );
$$;

comment on function public.usuario_pode_exportar(text) is
  'Verdadeiro so com excecao vigente do usuario para o escopo ou para * (E033). Sem linha, falso.';

revoke all on function public.usuario_pode_exportar(text) from public, anon;
grant execute on function public.usuario_pode_exportar(text) to authenticated;

alter table public.excecao_exportacao enable row level security;

drop policy if exists tenant_isolation_excecao_exportacao on public.excecao_exportacao;
create policy tenant_isolation_excecao_exportacao on public.excecao_exportacao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

-- O dono concede e revoga em /config/usuarios; a tela e de admin. O proprio
-- usuario ve as suas excecoes, para saber ate quando pode exportar.
drop policy if exists excecao_exportacao_leitura on public.excecao_exportacao;
create policy excecao_exportacao_leitura on public.excecao_exportacao
  for select to authenticated
  using (
    comex_papel_em(array['admin']::public.app_role[])
    or usuario_id = (select auth.uid())
  );

drop policy if exists excecao_exportacao_concessao on public.excecao_exportacao;
create policy excecao_exportacao_concessao on public.excecao_exportacao
  for insert to authenticated
  with check (comex_papel_em(array['admin']::public.app_role[]));

-- Revogar e preencher revogada_em/revogada_por, nunca apagar.
drop policy if exists excecao_exportacao_revogacao on public.excecao_exportacao;
create policy excecao_exportacao_revogacao on public.excecao_exportacao
  for update to authenticated
  using (comex_papel_em(array['admin']::public.app_role[]))
  with check (comex_papel_em(array['admin']::public.app_role[]));

grant select, insert, update on public.excecao_exportacao to authenticated;
revoke all on public.excecao_exportacao from anon;
grant all on public.excecao_exportacao to service_role;
-- --------------------------------------------------------------------------
-- Carga dos parametros iniciais (plano/contrato/regras_complementares.md).
-- Vai para a empresa da carga: comex.carga_tenant_id, se preenchida; senao a
-- empresa_padrao_rotinas; senao a mais antiga de tenants. Sem empresa, nao
-- grava e avisa - a carga e repetida quando a empresa real existir.
-- --------------------------------------------------------------------------
do $carga$
declare
  v_tenant uuid;
begin
  v_tenant := nullif(current_setting('comex.carga_tenant_id', true), '')::uuid;

  if v_tenant is null then
    select valor #>> '{}' into v_tenant
      from public.configuracao_sistema
     where chave = 'empresa_padrao_rotinas'
       and jsonb_typeof(valor) = 'string'
       and valor #>> '{}' ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
     limit 1;
  end if;

  if v_tenant is null then
    select id into v_tenant from public.tenants order by created_at limit 1;
  end if;

  if v_tenant is null then
    raise notice 'E033: sem empresa para a carga; os parametros iniciais nao foram gravados.';
    return;
  end if;

  insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
  values
    (v_tenant, 'empresa_padrao_rotinas', '""'::jsonb,
     'Empresa com que gravam a rotina e o conector sem usuario (a matriz importadora).', 'texto', 'admin'),
    (v_tenant, 'recebimento_modo', '"comex"'::jsonb,
     'comex lanca o recebimento aqui; estoki so espelha.', 'texto', 'admin'),
    (v_tenant, 'link_publico_processo_ativo', 'false'::jsonb,
     'Link publico de acompanhamento do processo. Nasce desligado (decisao D-08).', 'booleano', 'admin'),
    (v_tenant, 'link_publico_despesa_ativo', 'false'::jsonb,
     'Link publico de lancamento de despesa pelo parceiro. Nasce desligado (decisao D-08).', 'booleano', 'admin'),
    (v_tenant, 'alcada_pagamento_usd', '0'::jsonb,
     'Alcada de pagamento em USD: 0 pede segunda aprovacao em todo pagamento; positivo, so acima do valor (decisao D-14).', 'numero', 'admin'),
    (v_tenant, 'estado_sede', '""'::jsonb,
     'Unidade da federacao da sede, usada no comparador e no simulador. A tela pede quando vazio.', 'texto', 'admin'),
    (v_tenant, 'moeda_padrao', '"USD"'::jsonb,
     'Moeda dos formularios.', 'texto', 'admin'),
    (v_tenant, 'remetente_email', '""'::jsonb,
     'Remetente dos avisos e convites. Vazio: nenhum e-mail sai.', 'texto', 'admin'),
    (v_tenant, 'tolerancia_conferencia_peso_pct', '0'::jsonb,
     'Tolerancia percentual na conferencia cruzada de peso.', 'numero', 'coordinator'),
    (v_tenant, 'tolerancia_conferencia_valor_pct', '0'::jsonb,
     'Tolerancia percentual na conferencia cruzada de valor.', 'numero', 'coordinator'),
    (v_tenant, 'radar_margem_seguranca_pct', '5'::jsonb,
     'Aviso do radar antes de atingir o limite da margem.', 'numero', 'coordinator'),
    (v_tenant, 'tolerancia_eta_dias', '2'::jsonb,
     'Dias de tolerancia para o alerta ETA_MUDOU.', 'numero', 'coordinator'),
    (v_tenant, 'margem_erro_cenarios_pct', '3'::jsonb,
     'Diferenca percentual abaixo da qual o comparador considera empate.', 'numero', 'coordinator'),
    (v_tenant, 'teto_ia_usd_mes', '0'::jsonb,
     'Teto mensal de gasto com IA em USD. Zero desliga a IA.', 'numero', 'admin')
  on conflict (tenant_id, chave) do nothing;

  raise notice 'E033: parametros iniciais gravados para a empresa %.', v_tenant;
end;
$carga$;

-- --------------------------------------------------------------------------
-- Prova (padrao das migrations do Comex).
-- --------------------------------------------------------------------------
do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
begin
  select count(*) into v_n
    from information_schema.tables
   where table_schema = 'public'
     and table_name in ('configuracao_sistema', 'excecao_exportacao');
  if v_n <> 2 then
    v_falhas := v_falhas || array['E033: tabelas: ' || v_n || ', esperado 2'];
  end if;

  select count(*) into v_n
    from pg_policies
   where schemaname = 'public' and tablename = 'configuracao_sistema';
  if v_n <> 4 then
    v_falhas := v_falhas || array['E033: politicas de configuracao_sistema: ' || v_n || ', esperado 4'];
  end if;

  select count(*) into v_n
    from pg_policies
   where schemaname = 'public' and tablename = 'excecao_exportacao';
  if v_n <> 4 then
    v_falhas := v_falhas || array['E033: politicas de excecao_exportacao: ' || v_n || ', esperado 4'];
  end if;

  if not exists (select 1 from pg_class
                  where oid = 'public.configuracao_sistema'::regclass and relrowsecurity)
     or not exists (select 1 from pg_class
                     where oid = 'public.excecao_exportacao'::regclass and relrowsecurity) then
    v_falhas := v_falhas || array['E033: RLS desligada'];
  end if;

  if has_table_privilege('anon', 'public.configuracao_sistema', 'select')
     or has_table_privilege('anon', 'public.excecao_exportacao', 'select') then
    v_falhas := v_falhas || array['E033: anon nao pode ler'];
  end if;

  if not has_table_privilege('authenticated', 'public.configuracao_sistema', 'update')
     or not has_table_privilege('authenticated', 'public.excecao_exportacao', 'update') then
    v_falhas := v_falhas || array['E033: authenticated precisa de UPDATE (cancelar e revogar)'];
  end if;

  if has_function_privilege('anon', 'public.usuario_pode_exportar(text)', 'execute')
     or has_function_privilege('anon', 'public.configuracao_do_sistema(text, jsonb)', 'execute') then
    v_falhas := v_falhas || array['E033: anon nao executa as funcoes'];
  end if;

  if not exists (select 1 from pg_constraint
                  where conrelid = 'public.configuracao_sistema'::regclass
                    and conname = 'uq_configuracao_sistema_chave') then
    v_falhas := v_falhas || array['E033: (tenant_id, chave) tem de ser unico'];
  end if;

  if not exists (select 1 from pg_proc where proname = 'usuario_pode_exportar') then
    v_falhas := v_falhas || array['E033: falta usuario_pode_exportar'];
  end if;

  if not exists (select 1 from pg_proc where proname = 'configuracao_do_sistema') then
    v_falhas := v_falhas || array['E033: falta configuracao_do_sistema'];
  end if;

  select count(*) into v_n from pg_trigger
   where tgrelid = 'public.configuracao_sistema'::regclass
     and tgname in ('a_fill_tenant_id', 'trg_configuracao_sistema_updated_at',
                    'trg_configuracao_sistema_valor', 'trg_configuracao_sistema_papel');
  if v_n <> 4 then
    v_falhas := v_falhas || array['E033: gatilhos de configuracao_sistema: ' || v_n || ', esperado 4'];
  end if;

  select count(*) into v_n from public.configuracao_sistema
   where chave in ('alcada_pagamento_usd', 'moeda_padrao', 'tolerancia_eta_dias');
  if v_n <> 0 and v_n <> 3 then
    v_falhas := v_falhas || array['E033: carga de parametros incompleta: ' || v_n || ' de 3 chaves-chave'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
