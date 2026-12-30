-- E102 — fornecedor_classe_evidencia: as evidencias que sustentam a
-- classificacao fabrica ou trading. A classe final em
-- fornecedor_exterior.classe e a soma ponderada destas linhas; nenhum sinal
-- isolado decide e o estado indefinido e aceito. Quem soma e
-- recalcular_classe_fornecedor (E189), nunca um gatilho desta tabela.

create table if not exists public.fornecedor_classe_evidencia (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id) on delete cascade,
  fornecedor_id uuid not null references public.fornecedor_exterior (id) on delete cascade,
  tipo text not null,
  aponta_para text not null,
  peso smallint not null,
  descricao text not null,
  fonte_url text,
  fonte_id uuid references public.fonte_dados (id),
  anexo_id uuid references public.anexo (id),
  observado_em date not null,
  registrado_por uuid,
  automatica boolean not null default false,
  cancelado_em timestamptz,
  cancelado_por uuid,
  motivo_cancelamento text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid,
  updated_by uuid,
  constraint ck_fornecedor_classe_evidencia_tipo check (tipo in (
    'registro_empresarial', 'anatel_fabricante', 'fabricante_declarado_no_embarque',
    'auditoria_presencial_marketplace', 'selo_marketplace', 'nome_razao_social',
    'variedade_de_ncm', 'endereco', 'porte', 'site_proprio', 'visita',
    'video_fabrica', 'documento_fornecedor', 'declaracao_do_fornecedor'
  )),
  constraint ck_fornecedor_classe_evidencia_aponta_para
    check (aponta_para in ('fabrica', 'trading', 'agente_de_carga', 'neutro')),
  constraint ck_fornecedor_classe_evidencia_peso check (peso between -5 and 5),
  constraint ck_fornecedor_classe_evidencia_sinal check (
    (aponta_para = 'fabrica' and peso > 0)
    or (aponta_para in ('trading', 'agente_de_carga') and peso < 0)
    or (aponta_para = 'neutro' and peso = 0)
  ),
  constraint ck_fornecedor_classe_evidencia_descricao check (btrim(descricao) <> ''),
  constraint ck_fornecedor_classe_evidencia_url
    check (fonte_url is null or fonte_url ~* '^https?://'),
  constraint ck_fornecedor_classe_evidencia_cancelamento
    check (cancelado_em is null or nullif(btrim(motivo_cancelamento), '') is not null)
);

comment on table public.fornecedor_classe_evidencia is
  'Evidencias que sustentam a classificacao fabrica ou trading. A classe final em fornecedor_exterior.classe e a soma ponderada destas linhas; nenhum sinal isolado decide e indefinido e aceito. Quem soma e recalcular_classe_fornecedor (E189), que considera so cancelado_em is null.';
comment on column public.fornecedor_classe_evidencia.peso is
  'Convencao de sinal: a classe do fornecedor e a soma dos pesos. Evidencia de fabrica soma (1 a 5), de trading ou de agente de carga subtrai (-1 a -5) e evidencia neutra vale 0; o CHECK ck_fornecedor_classe_evidencia_sinal garante isso. Nome com Trading, Import & Export ou Supply Chain e sinal de peso baixo, e capital social nao e evidencia.';
comment on column public.fornecedor_classe_evidencia.aponta_para is
  'Sentido da evidencia: fabrica, trading, agente_de_carga ou neutro.';
comment on column public.fornecedor_classe_evidencia.registrado_por is
  'Quem registrou a evidencia a mao. Evidencia automatica (automatica = true) e criada por regra ou conector e pode nao ter pessoa.';
comment on column public.fornecedor_classe_evidencia.automatica is
  'Verdadeiro quando a linha foi criada por regra (gerar_evidencias_automaticas, E189) ou por conector, e nao por pessoa.';
comment on column public.fornecedor_classe_evidencia.observado_em is
  'Data em que a evidencia foi observada na fonte.';
comment on column public.fornecedor_classe_evidencia.cancelado_em is
  'Evidencia cancelada sai da soma. Cancelar so pela politica de cancelamento (coordenador e administrador) e exige motivo.';

create index if not exists idx_fornecedor_classe_evidencia_fornecedor_id
  on public.fornecedor_classe_evidencia (fornecedor_id);
create index if not exists idx_fornecedor_classe_evidencia_tenant_id
  on public.fornecedor_classe_evidencia (tenant_id);

-- Com usuario na sessao e registrado_por nulo, o registrador e o usuario. A
-- evidencia automatica (E189, conector) nao tem pessoa e passa com nulo.
create or replace function public.fornecedor_classe_evidencia_definir_autor()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_usuario uuid := (select auth.uid());
begin
  if new.registrado_por is null and v_usuario is not null then
    new.registrado_por := v_usuario;
  end if;
  return new;
end;
$fn$;

revoke all on function public.fornecedor_classe_evidencia_definir_autor()
  from public, anon, authenticated;

drop trigger if exists trg_fornecedor_classe_evidencia_autor on public.fornecedor_classe_evidencia;
create trigger trg_fornecedor_classe_evidencia_autor
  before insert on public.fornecedor_classe_evidencia
  for each row execute function public.fornecedor_classe_evidencia_definir_autor();

drop trigger if exists a_fill_tenant_id on public.fornecedor_classe_evidencia;
create trigger a_fill_tenant_id
  before insert on public.fornecedor_classe_evidencia
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_fornecedor_classe_evidencia_updated_at on public.fornecedor_classe_evidencia;
create trigger trg_fornecedor_classe_evidencia_updated_at
  before update on public.fornecedor_classe_evidencia
  for each row execute function public.comex_marcar_atualizacao();

alter table public.fornecedor_classe_evidencia enable row level security;

drop policy if exists tenant_isolation_fornecedor_classe_evidencia on public.fornecedor_classe_evidencia;
create policy tenant_isolation_fornecedor_classe_evidencia on public.fornecedor_classe_evidencia
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists fornecedor_classe_evidencia_leitura on public.fornecedor_classe_evidencia;
create policy fornecedor_classe_evidencia_leitura on public.fornecedor_classe_evidencia
  for select to authenticated
  using (public.comex_papel_em(
    array['admin', 'coordinator', 'buyer', 'finance', 'viewer', 'diretor', 'assistente']::public.app_role[]
  ));

-- O assistente cria evidencia mas nao altera.
drop policy if exists fornecedor_classe_evidencia_insercao on public.fornecedor_classe_evidencia;
create policy fornecedor_classe_evidencia_insercao on public.fornecedor_classe_evidencia
  for insert to authenticated
  with check (
    public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[])
    and (registrado_por is null or registrado_por = (select auth.uid()))
  );

drop policy if exists fornecedor_classe_evidencia_alteracao on public.fornecedor_classe_evidencia;
create policy fornecedor_classe_evidencia_alteracao on public.fornecedor_classe_evidencia
  for update to authenticated
  using (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
  with check (public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]));

-- Cancelar e preencher cancelado_em: so coordenador e administrador.
drop policy if exists fornecedor_classe_evidencia_cancelamento on public.fornecedor_classe_evidencia;
create policy fornecedor_classe_evidencia_cancelamento on public.fornecedor_classe_evidencia
  for update to authenticated
  using (
    public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])
    and (cancelado_em is not null or true)
  );

-- Cancelamento com motivo e sem volta atras.
create or replace function public.fornecedor_classe_evidencia_proteger()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
begin
  if old.cancelado_em is not null then
    raise exception 'Evidencia cancelada nao volta atras e nao muda.' using errcode = '22023';
  end if;

  if new.cancelado_em is not null then
    if nullif(btrim(new.motivo_cancelamento), '') is null then
      raise exception 'Cancelar evidencia exige motivo.' using errcode = '23514';
    end if;
  end if;

  return new;
end;
$fn$;

revoke all on function public.fornecedor_classe_evidencia_proteger() from public, anon, authenticated;

drop trigger if exists trg_fornecedor_classe_evidencia_protecao on public.fornecedor_classe_evidencia;
create trigger trg_fornecedor_classe_evidencia_protecao
  before update on public.fornecedor_classe_evidencia
  for each row execute function public.fornecedor_classe_evidencia_proteger();

revoke all on public.fornecedor_classe_evidencia from anon;
revoke delete on public.fornecedor_classe_evidencia from authenticated;
grant select, insert, update on public.fornecedor_classe_evidencia to authenticated;
grant all on public.fornecedor_classe_evidencia to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_qtd integer;
  v_def text;
begin
  select count(*) into v_qtd
    from information_schema.columns
   where table_schema = 'public' and table_name = 'fornecedor_classe_evidencia';
  if v_qtd <> 20 then
    v_falhas := v_falhas || array['fornecedor_classe_evidencia deveria ter 20 colunas (11 do contrato, 3 de cancelamento e 6 padrao); tem ' || v_qtd];
  end if;

  select count(*) into v_qtd
    from pg_policies
   where schemaname = 'public' and tablename = 'fornecedor_classe_evidencia'
     and policyname in ('tenant_isolation_fornecedor_classe_evidencia',
                        'fornecedor_classe_evidencia_leitura',
                        'fornecedor_classe_evidencia_insercao',
                        'fornecedor_classe_evidencia_alteracao',
                        'fornecedor_classe_evidencia_cancelamento');
  if v_qtd <> 5 then
    v_falhas := v_falhas || array['faltam politicas: tem ' || v_qtd || ' das 5 do plano'];
  end if;

  select pg_get_constraintdef(oid) into v_def
    from pg_constraint where conname = 'ck_fornecedor_classe_evidencia_sinal';
  if v_def is null or v_def not like '%fabrica%' or v_def not like '%trading%'
     or v_def not like '%agente_de_carga%' or v_def not like '%neutro%' then
    v_falhas := v_falhas || array['ck_fornecedor_classe_evidencia_sinal nao tem os quatro destinos'];
  end if;

  select pg_get_constraintdef(oid) into v_def
    from pg_constraint where conname = 'ck_fornecedor_classe_evidencia_tipo';
  if v_def is null or (length(v_def) - length(replace(v_def, '''', ''))) / 2 <> 14 then
    v_falhas := v_falhas || array['ck_fornecedor_classe_evidencia_tipo deveria ter os 14 valores do dominio'];
  end if;

  if not has_table_privilege('authenticated', 'public.fornecedor_classe_evidencia', 'insert') then
    v_falhas := v_falhas || array['authenticated precisa de insert em fornecedor_classe_evidencia'];
  end if;
  if has_table_privilege('authenticated', 'public.fornecedor_classe_evidencia', 'delete') then
    v_falhas := v_falhas || array['authenticated nao pode ter delete em fornecedor_classe_evidencia'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E102 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
