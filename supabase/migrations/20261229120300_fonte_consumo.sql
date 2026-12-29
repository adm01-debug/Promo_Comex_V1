-- E094 — fonte_consumo: gasto por consulta em fonte paga, para o painel de orçamento.
--
-- Grupo G12: leem coordenador e administrador; inserem e alteram so administradores.
-- Quem grava no dia a dia e o executor de fonte (E226), pela chave de servico e com
-- tenant_id informado (em rotina, a empresa de empresa_padrao_rotinas).

-- 1. Dominios idempotentes -----------------------------------------------------

do $dominios$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'status_execucao') then
    create type public.status_execucao as enum
      ('agendada', 'em_andamento', 'concluida', 'concluida_com_erros', 'falhou', 'cancelada');
  end if;
end
$dominios$;

-- 2. Tabela --------------------------------------------------------------------

create table if not exists public.fonte_consumo (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants(id),
  fonte_id     uuid not null references public.fonte_dados(id) on delete restrict,
  execucao_id  uuid references public.fonte_execucao(id) on delete set null,
  operacao     text not null,
  descricao    text,
  creditos     numeric(14,2),
  custo_usd    numeric(12,6),
  resultados   integer,
  usuario_id   uuid,
  ocorrido_em  timestamptz not null default now(),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  created_by   uuid,
  updated_by   uuid
);

comment on table public.fonte_consumo is
  'Uma linha por consulta cobrada. A soma de custo_usd do mes de uma fonte e comparada com fonte_dados.orcamento_mensal_usd: quem para a fonte no teto e a E226 e quem mostra e a vw_fonte_saude (E196).';
comment on column public.fonte_consumo.custo_usd is
  'Seis casas decimais porque ha fonte que cobra fracao de centavo por registro (a Won.dev cobra US$ 0,008 por embarque). Nao arredondar. Consulta que nao devolveu nada entra com resultados = 0 e custo_usd = 0.';
comment on column public.fonte_consumo.creditos is
  'Para as fontes que cobram em credito, nao em dolar; os dois campos podem vir juntos.';
comment on column public.fonte_consumo.usuario_id is
  'Quem pediu a consulta manual; em rotina fica nulo.';

-- 3. Restricoes ----------------------------------------------------------------

alter table public.fonte_consumo drop constraint if exists ck_fonte_consumo_numeros;
alter table public.fonte_consumo
  add constraint ck_fonte_consumo_numeros
  check ((creditos is null or creditos >= 0)
     and (custo_usd is null or custo_usd >= 0)
     and (resultados is null or resultados >= 0));

alter table public.fonte_consumo drop constraint if exists ck_fonte_consumo_operacao;
alter table public.fonte_consumo
  add constraint ck_fonte_consumo_operacao
  check (btrim(operacao) <> '');

-- 4. Indices -------------------------------------------------------------------

create index if not exists idx_fonte_consumo_fonte_id_ocorrido_em
  on public.fonte_consumo (fonte_id, ocorrido_em desc);

create index if not exists idx_fonte_consumo_tenant_id
  on public.fonte_consumo (tenant_id);

-- 5. Gatilhos padrao -----------------------------------------------------------

drop trigger if exists a_fill_tenant_id on public.fonte_consumo;
create trigger a_fill_tenant_id
  before insert on public.fonte_consumo
  for each row execute function public.fill_tenant_id_from_profile();

drop trigger if exists trg_fonte_consumo_updated_at on public.fonte_consumo;
create trigger trg_fonte_consumo_updated_at
  before update on public.fonte_consumo
  for each row execute function public.comex_marcar_atualizacao();

-- 6. RLS e politicas -----------------------------------------------------------

alter table public.fonte_consumo enable row level security;

drop policy if exists tenant_isolation_fonte_consumo on public.fonte_consumo;
create policy tenant_isolation_fonte_consumo on public.fonte_consumo
  as restrictive for all to authenticated
  using (public.tenant_in_my_group(tenant_id))
  with check (public.tenant_in_my_group(tenant_id));

drop policy if exists fonte_consumo_leitura on public.fonte_consumo;
create policy fonte_consumo_leitura on public.fonte_consumo
  for select to authenticated
  using ((select comex_papel_em(array['coordinator', 'admin']::app_role[])));

drop policy if exists fonte_consumo_insercao on public.fonte_consumo;
create policy fonte_consumo_insercao on public.fonte_consumo
  for insert to authenticated
  with check ((select comex_papel_em(array['admin']::app_role[])));

drop policy if exists fonte_consumo_alteracao on public.fonte_consumo;
create policy fonte_consumo_alteracao on public.fonte_consumo
  for update to authenticated
  using ((select comex_papel_em(array['admin']::app_role[])))
  with check ((select comex_papel_em(array['admin']::app_role[])));

-- 7. Privilegios ---------------------------------------------------------------

revoke all on public.fonte_consumo from public, anon, authenticated;
grant select, insert, update on public.fonte_consumo to authenticated;
grant all on public.fonte_consumo to service_role;

-- 8. Prova ---------------------------------------------------------------------

do $prova$
declare
  v_pol int;
  v_prec int;
  v_esc int;
begin
  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'fonte_consumo';
  if v_pol <> 4 then
    raise exception 'E094: fonte_consumo precisa de 4 politicas (tem %)', v_pol;
  end if;

  if not (select relrowsecurity from pg_class where oid = 'public.fonte_consumo'::regclass) then
    raise exception 'E094: RLS desligada em fonte_consumo';
  end if;

  select numeric_precision, numeric_scale into v_prec, v_esc
    from information_schema.columns
   where table_schema = 'public' and table_name = 'fonte_consumo' and column_name = 'custo_usd';
  if v_prec <> 12 or v_esc <> 6 then
    raise exception 'E094: custo_usd precisa ser numeric(12,6), e veio (%,%)', v_prec, v_esc;
  end if;

  if has_table_privilege('anon', 'public.fonte_consumo', 'SELECT') then
    raise exception 'E094: anon nao pode ler o consumo';
  end if;

  if not exists (select 1 from pg_trigger
                  where tgrelid = 'public.fonte_consumo'::regclass
                    and tgname in ('a_fill_tenant_id', 'trg_fonte_consumo_updated_at')
                  group by tgrelid having count(*) = 2) then
    raise exception 'E094: faltam os gatilhos padrao de empresa e de updated_at';
  end if;

  if exists (select 1 from information_schema.columns
              where table_schema = 'public' and table_name = 'fonte_consumo'
                and column_name in ('cancelado_em', 'cancelado_por', 'motivo_cancelamento')) then
    raise exception 'E094: fonte_consumo nao tem cancelamento';
  end if;
end
$prova$;