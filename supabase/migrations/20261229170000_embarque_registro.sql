-- E099 — embarque_registro (camada prata), com todos os índices.
-- F06. Depende de E017/E018 (convenções), E025 (comex_marcar_atualizacao), E091 (fonte_dados),
-- E092 (fonte_execucao), E093 (fonte_item_bruto), E095 (importador_nacional),
-- E097 (normalizar_nome_empresa), E071 (fornecedor_exterior) e E206 (pais).
-- porto_origem_id e porto_destino_id entram sem FK até a E045/E167 (D-52).

-- A fórmula do hash mora só aqui: conector e função mandam qualquer texto e o gatilho
-- sobrescreve. Com id_externo, a linha é identificada por (fonte_id, id_externo).
create or replace function public.embarque_registro_preparar()
returns trigger
language plpgsql
set search_path = public, pg_temp
as $$
begin
  if NEW.ncm_codigo is not null then
    NEW.ncm_digitos := length(NEW.ncm_codigo);
  end if;

  if NEW.id_externo is not null then
    NEW.hash_dedup := encode(sha256(convert_to(concat_ws('|',
      NEW.fonte_id::text, 'id', NEW.id_externo), 'UTF8')), 'hex');
  else
    NEW.hash_dedup := encode(sha256(convert_to(concat_ws('|',
      NEW.fonte_id::text,
      to_char(NEW.data_registro, 'YYYY-MM-DD'),
      coalesce(public.normalizar_nome_empresa(NEW.importador_nome_bruto), ''),
      coalesce(public.normalizar_nome_empresa(NEW.exportador_nome_bruto), ''),
      coalesce(NEW.ncm_codigo, regexp_replace(NEW.codigo_hs, '\D', '', 'g'), ''),
      coalesce(trim_scale(coalesce(NEW.peso_bruto_kg, NEW.peso_liquido_kg))::text, ''),
      coalesce(upper(regexp_replace(NEW.bl_numero, '[^A-Za-z0-9]', '', 'g')), '')
    ), 'UTF8')), 'hex');
  end if;

  return NEW;
end;
$$;

comment on function public.embarque_registro_preparar() is
  'Calcula ncm_digitos e hash_dedup de embarque_registro e ignora o hash recebido. Sem id_externo: sha256(fonte|data|importador_norm|exportador_norm|ncm|peso|bl). Com id_externo: sha256(fonte|id|id_externo). Os sete campos entram sempre, vazios quando faltam (E099).';

revoke all on function public.embarque_registro_preparar() from public, anon, authenticated;

create table if not exists public.embarque_registro (
  id                      uuid primary key default gen_random_uuid(),
  tenant_id               uuid not null references public.tenants (id) on delete restrict,
  fonte_id                uuid not null references public.fonte_dados (id) on delete restrict,
  execucao_id             uuid references public.fonte_execucao (id) on delete set null,
  item_bruto_id           uuid references public.fonte_item_bruto (id) on delete set null,
  id_externo              text,
  hash_dedup              text not null,
  pais_reportante_id      uuid references public.pais (id) on delete set null,
  dado_espelho            boolean not null default false,
  data_embarque           date,
  data_chegada            date,
  data_registro           date not null,
  importador_nome_bruto   text not null,
  importador_cnpj         text,
  importador_id           uuid references public.importador_nacional (id) on delete set null,
  exportador_nome_bruto   text,
  exportador_endereco     text,
  fornecedor_id           uuid references public.fornecedor_exterior (id) on delete set null,
  fabricante_nome_bruto   text,
  notify_nome_bruto       text,
  agente_carga_nome_bruto text,
  consignatario_e_agente  boolean not null default false,
  tipo_bl                 text not null default 'desconhecido',
  bl_numero               text,
  bl_pai_numero           text,
  pais_origem_id          uuid references public.pais (id) on delete set null,
  porto_origem_bruto      text,
  porto_origem_id         uuid,
  porto_destino_bruto     text,
  porto_destino_id        uuid,
  modal                   text,
  navio                   text,
  viagem                  text,
  armador_bruto           text,
  codigo_hs               text,
  ncm_codigo              text,
  ncm_digitos             smallint,
  descricao_produto       text,
  quantidade              numeric(18,4),
  unidade_bruta           text,
  volumes                 integer,
  peso_bruto_kg           numeric(14,3),
  peso_liquido_kg         numeric(14,3),
  conteineres             text[] not null default '{}',
  tipo_conteiner          text,
  teus                    numeric(8,2),
  fcl_lcl                 text,
  valor_total             numeric(18,2),
  moeda_codigo            text,
  valor_usd               numeric(18,2),
  origem_valor            text not null default 'ausente',
  preco_por_kg_usd        numeric(14,4) generated always as (
    case when valor_usd is not null
              and coalesce(nullif(peso_liquido_kg, 0), nullif(peso_bruto_kg, 0)) is not null
         then round(valor_usd / coalesce(nullif(peso_liquido_kg, 0), nullif(peso_bruto_kg, 0)), 4)
    end) stored,
  incoterm_codigo         text,
  frete_usd               numeric(14,2),
  campos_ausentes         text[] not null default '{}',
  created_at              timestamptz not null default now(),
  created_by              uuid,
  updated_at              timestamptz not null default now(),
  updated_by              uuid,

  constraint ck_embarque_registro_tipo_bl
    check (tipo_bl in ('master', 'house', 'direto', 'desconhecido')),
  constraint ck_embarque_registro_modal
    check (modal is null or modal in ('maritimo_fcl', 'maritimo_lcl', 'aereo', 'courier', 'rodoviario')),
  constraint ck_embarque_registro_origem_valor
    check (origem_valor in ('declarado', 'estimado_pela_fonte', 'calculado', 'ausente')),
  constraint ck_embarque_registro_fcl_lcl
    check (fcl_lcl is null or fcl_lcl in ('fcl', 'lcl')),
  constraint ck_embarque_registro_ncm
    check (ncm_codigo is null or (ncm_codigo ~ '^[0-9]{2,8}$' and ncm_digitos = length(ncm_codigo))),
  constraint ck_embarque_registro_valor
    check ((origem_valor = 'ausente') = (valor_total is null and valor_usd is null)),
  constraint ck_embarque_registro_cnpj
    check (importador_cnpj is null or importador_cnpj ~ '^[0-9A-Z]{14}$'),
  constraint ck_embarque_registro_numeros
    check ((quantidade is null or quantidade >= 0)
       and (volumes is null or volumes >= 0)
       and (peso_bruto_kg is null or peso_bruto_kg >= 0)
       and (peso_liquido_kg is null or peso_liquido_kg >= 0)
       and (teus is null or teus >= 0)
       and (valor_total is null or valor_total >= 0)
       and (valor_usd is null or valor_usd >= 0)
       and (frete_usd is null or frete_usd >= 0)),
  constraint ck_embarque_registro_hash
    check (hash_dedup ~ '^[0-9a-f]{64}$')
);

comment on table public.embarque_registro is
  'Camada prata: um registro por embarque observado em uma fonte. O mesmo embarque visto por duas fontes fica em duas linhas, uma por fonte; as contagens nunca somam fontes diferentes (E099).';
comment on column public.embarque_registro.hash_dedup is
  'Calculado pelo gatilho embarque_registro_preparar e o valor recebido é ignorado. Sem id_externo: sha256(fonte|data|importador_norm|exportador_norm|ncm|peso|bl). Com id_externo: sha256(fonte|id|id_externo).';
comment on column public.embarque_registro.ncm_codigo is
  'Só dígitos, de 2 a 8. O conhecimento marítimo pode trazer NCM de 4 dígitos; ncm_digitos diz quantos vieram. codigo_hs guarda o código como a fonte escreveu.';
comment on column public.embarque_registro.porto_origem_id is
  'Sem chave estrangeira até a E045/E167 (D-52).';
comment on column public.embarque_registro.preco_por_kg_usd is
  'Coluna gerada: valor_usd dividido pelo peso líquido e, na falta dele, pelo bruto. Quem grava não a envia.';
comment on column public.embarque_registro.campos_ausentes is
  'Qualidade do registro. Importador ou exportador que a fonte dá como provável entra aqui como provavel_importador ou provavel_exportador.';

do $guarda$
begin
  if not exists (select 1 from pg_constraint where conname = 'uq_embarque_registro_hash_dedup' and conrelid = 'public.embarque_registro'::regclass) then
    alter table public.embarque_registro
      add constraint uq_embarque_registro_hash_dedup unique (hash_dedup);
  end if;
end $guarda$;

create unique index if not exists uq_embarque_registro_fonte_id_id_externo
  on public.embarque_registro (fonte_id, id_externo)
  where id_externo is not null;

create index if not exists idx_embarque_registro_importador_id_data_registro
  on public.embarque_registro (importador_id, data_registro desc);
create index if not exists idx_embarque_registro_fornecedor_id_data_registro
  on public.embarque_registro (fornecedor_id, data_registro desc);
create index if not exists idx_embarque_registro_ncm_codigo
  on public.embarque_registro (ncm_codigo);
create index if not exists idx_embarque_registro_data_registro
  on public.embarque_registro (data_registro);
create index if not exists idx_embarque_registro_descricao_produto_busca
  on public.embarque_registro
  using gin (to_tsvector('portuguese'::regconfig, coalesce(descricao_produto, '')));

comment on index public.idx_embarque_registro_descricao_produto_busca is
  'Busca de texto de descricao_produto. Configuração portuguese sem unaccent porque expressão de índice tem de ser imutável; quem busca usa to_tsvector(''portuguese'', coalesce(descricao_produto, '''')).';

create index if not exists idx_embarque_registro_fonte_id_data_registro
  on public.embarque_registro (fonte_id, data_registro);
create index if not exists idx_embarque_registro_item_bruto_id
  on public.embarque_registro (item_bruto_id)
  where item_bruto_id is not null;
create index if not exists idx_embarque_registro_importador_norm_pendente
  on public.embarque_registro (public.normalizar_nome_empresa(importador_nome_bruto))
  where importador_id is null;
create index if not exists idx_embarque_registro_exportador_norm_pendente
  on public.embarque_registro (public.normalizar_nome_empresa(exportador_nome_bruto))
  where fornecedor_id is null and exportador_nome_bruto is not null;

drop trigger if exists a_fill_tenant_id on public.embarque_registro;
create trigger a_fill_tenant_id
  before insert on public.embarque_registro
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_embarque_registro_updated_at on public.embarque_registro;
create trigger trg_embarque_registro_updated_at
  before update on public.embarque_registro
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_embarque_registro_preparar on public.embarque_registro;
create trigger trg_embarque_registro_preparar
  before insert or update of hash_dedup, fonte_id, id_externo, data_registro, importador_nome_bruto,
    exportador_nome_bruto, ncm_codigo, ncm_digitos, codigo_hs, peso_bruto_kg, peso_liquido_kg, bl_numero
  on public.embarque_registro
  for each row execute function public.embarque_registro_preparar();

alter table public.embarque_registro enable row level security;

drop policy if exists tenant_isolation_embarque_registro on public.embarque_registro;
create policy tenant_isolation_embarque_registro on public.embarque_registro
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists embarque_registro_leitura on public.embarque_registro;
create policy embarque_registro_leitura on public.embarque_registro
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

-- O `revoke all` é inócuo aqui: o Supabase já deu `all` a `anon` e `authenticated`
-- em toda tabela nova de `public` por privilégio padrão. O que trava a gravação é o
-- revoke explícito de insert/update/delete e o grant apenas de select.
revoke all on public.embarque_registro from anon;
revoke insert, update, delete on public.embarque_registro from authenticated;
grant select on public.embarque_registro to authenticated;
grant all on public.embarque_registro to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  v_cols int;
  v_idx int;
begin
  select count(*) into v_cols from information_schema.columns
   where table_schema = 'public' and table_name = 'embarque_registro';
  if v_cols <> 59 then
    v_falhas := v_falhas || format('colunas: %s, esperado 59', v_cols);
  end if;

  if (select attgenerated from pg_attribute
       where attrelid = 'public.embarque_registro'::regclass and attname = 'preco_por_kg_usd') is distinct from 's' then
    v_falhas := v_falhas || array['preco_por_kg_usd nao e coluna gerada'];
  end if;

  select count(*) into v_idx from pg_indexes
   where schemaname = 'public' and tablename = 'embarque_registro';
  if v_idx <> 12 then
    v_falhas := v_falhas || format('indices: %s, esperado 12', v_idx);
  end if;

  if not exists (select 1 from pg_trigger where tgname = 'trg_embarque_registro_preparar') then
    v_falhas := v_falhas || array['gatilho trg_embarque_registro_preparar ausente'];
  end if;

  if has_table_privilege('authenticated', 'public.embarque_registro', 'insert')
     or has_table_privilege('authenticated', 'public.embarque_registro', 'update')
     or has_table_privilege('authenticated', 'public.embarque_registro', 'delete')
     or not has_table_privilege('authenticated', 'public.embarque_registro', 'select')
     or has_table_privilege('anon', 'public.embarque_registro', 'select') then
    v_falhas := v_falhas || array['privilegios errados (authenticated so le)'];
  end if;

  if (select count(*) from pg_policies where schemaname = 'public' and tablename = 'embarque_registro') <> 2 then
    v_falhas := v_falhas || array['embarque_registro sem as duas politicas'];
  end if;

  if exists (select 1 from pg_constraint c join pg_attribute a on a.attrelid = c.conrelid and a.attnum = any(c.conkey)
              where c.conrelid = 'public.embarque_registro'::regclass and c.contype = 'f'
                and a.attname in ('porto_origem_id', 'porto_destino_id')) then
    v_falhas := v_falhas || array['portas nascem sem FK ate a E167 (D-52)'];
  end if;

  if array_length(v_falhas, 1) > 0 then
    raise exception 'E099: %', array_to_string(v_falhas, '; ');
  end if;
  raise notice 'E099: tabela, coluna gerada, indices, gatilhos, politicas e privilegios conferidos';
end
$prova$;