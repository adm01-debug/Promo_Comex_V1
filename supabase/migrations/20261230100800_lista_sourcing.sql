-- --------------------------------------------------------------------------
-- E080 - lista_sourcing e lista_sourcing_item.
-- G07 Fornecedores: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Coleta de candidatos feita numa plataforma ou em outra fonte (a lista de 100
-- fabricas auditadas de mochila). total_na_fonte e total_coletado existem para
-- deixar claro o que ficou de fora; limites_md diz o que o dado NAO garante.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;


create table if not exists public.lista_sourcing (
  id                 uuid          not null default gen_random_uuid(),
  tenant_id          uuid          not null references public.tenants (id) on delete restrict,
  nome               text          not null,
  produto_buscado    text          not null,
  produto_id         uuid          references public.produto (id) on delete set null,
  plataforma         public.plataforma_fornecedor not null,
  criterios_md       text,
  url_busca          text,
  coletada_em        date          not null,
  total_na_fonte     integer,
  total_coletado     integer,
  limites_md         text,
  anexo_id           uuid,
  responsavel_id     uuid,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_lista_sourcing primary key (id)
);

comment on table public.lista_sourcing is
  'Coleta de candidatos de fornecedor numa plataforma (E080). total_na_fonte x'
  ' total_coletado mostra o que ficou de fora; limites_md diz o que o dado nao garante.';

alter table public.lista_sourcing drop constraint if exists ck_lista_sourcing_totais;
alter table public.lista_sourcing add constraint ck_lista_sourcing_totais
  check ((total_na_fonte is null or total_na_fonte >= 0)
     and (total_coletado is null or total_coletado >= 0)
     and (total_na_fonte is null or total_coletado is null or total_coletado <= total_na_fonte));

create index if not exists idx_lista_sourcing_plataforma
  on public.lista_sourcing (plataforma, coletada_em desc);
create index if not exists idx_lista_sourcing_tenant_id
  on public.lista_sourcing (tenant_id);

create table if not exists public.lista_sourcing_item (
  id                 uuid          not null default gen_random_uuid(),
  tenant_id          uuid          not null references public.tenants (id) on delete restrict,
  lista_id           uuid          not null references public.lista_sourcing (id) on delete cascade,
  posicao            integer,
  nome_bruto         text          not null,
  fornecedor_id      uuid          references public.fornecedor_exterior (id) on delete set null,
  url_perfil         text,
  funcionarios       integer,
  area_m2            integer,
  anos_plataforma    smallint,
  auditora           text,
  selos              text[]        not null default '{}',
  tempo_resposta_h   numeric(5,1),
  menor_preco_usd    numeric(14,4),
  menor_moq          integer,
  exemplos           jsonb         not null default '[]',
  tem_trading_no_nome boolean      not null default false,
  status             text          not null default 'novo',
  motivo             text,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_lista_sourcing_item primary key (id)
);

comment on table public.lista_sourcing_item is
  'Candidato bruto de uma lista de sourcing (E080). exemplos traz'
  ' [{produto, tipo, preco_min, preco_max, moq}] copiado do perfil na plataforma.';

alter table public.lista_sourcing_item drop constraint if exists ck_lista_sourcing_item_status;
alter table public.lista_sourcing_item add constraint ck_lista_sourcing_item_status
  check (status in ('novo', 'em_analise', 'promovido', 'descartado'));

alter table public.lista_sourcing_item drop constraint if exists ck_lista_sourcing_item_numeros;
alter table public.lista_sourcing_item add constraint ck_lista_sourcing_item_numeros
  check ((funcionarios is null or funcionarios >= 0)
     and (area_m2 is null or area_m2 >= 0)
     and (anos_plataforma is null or anos_plataforma >= 0)
     and (menor_preco_usd is null or menor_preco_usd >= 0)
     and (menor_moq is null or menor_moq > 0)
     and (tempo_resposta_h is null or tempo_resposta_h >= 0));

alter table public.lista_sourcing_item drop constraint if exists ck_lista_sourcing_item_exemplos;
alter table public.lista_sourcing_item add constraint ck_lista_sourcing_item_exemplos
  check (jsonb_typeof(exemplos) = 'array');

create index if not exists idx_lista_sourcing_item_lista
  on public.lista_sourcing_item (lista_id, posicao);
create index if not exists idx_lista_sourcing_item_fornecedor
  on public.lista_sourcing_item (fornecedor_id) where fornecedor_id is not null;
create index if not exists idx_lista_sourcing_item_status
  on public.lista_sourcing_item (lista_id, status);
create index if not exists idx_lista_sourcing_item_tenant_id
  on public.lista_sourcing_item (tenant_id);
drop trigger if exists trg_lista_sourcing_updated_at on public.lista_sourcing;
create trigger trg_lista_sourcing_updated_at
  before update on public.lista_sourcing
  for each row execute function public.comex_marcar_atualizacao();

alter table public.lista_sourcing enable row level security;

drop policy if exists tenant_isolation_lista_sourcing on public.lista_sourcing;
create policy tenant_isolation_lista_sourcing on public.lista_sourcing
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists lista_sourcing_leitura on public.lista_sourcing;
create policy lista_sourcing_leitura on public.lista_sourcing
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists lista_sourcing_insercao on public.lista_sourcing;
create policy lista_sourcing_insercao on public.lista_sourcing
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists lista_sourcing_alteracao on public.lista_sourcing;
create policy lista_sourcing_alteracao on public.lista_sourcing
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists lista_sourcing_cancelamento on public.lista_sourcing;
create policy lista_sourcing_cancelamento on public.lista_sourcing
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.lista_sourcing from public, anon, authenticated;
grant select, insert, update on public.lista_sourcing to authenticated;
grant all on public.lista_sourcing to service_role;

drop trigger if exists trg_lista_sourcing_item_updated_at on public.lista_sourcing_item;
create trigger trg_lista_sourcing_item_updated_at
  before update on public.lista_sourcing_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.lista_sourcing_item enable row level security;

drop policy if exists tenant_isolation_lista_sourcing_item on public.lista_sourcing_item;
create policy tenant_isolation_lista_sourcing_item on public.lista_sourcing_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists lista_sourcing_item_leitura on public.lista_sourcing_item;
create policy lista_sourcing_item_leitura on public.lista_sourcing_item
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists lista_sourcing_item_insercao on public.lista_sourcing_item;
create policy lista_sourcing_item_insercao on public.lista_sourcing_item
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists lista_sourcing_item_alteracao on public.lista_sourcing_item;
create policy lista_sourcing_item_alteracao on public.lista_sourcing_item
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists lista_sourcing_item_cancelamento on public.lista_sourcing_item;
create policy lista_sourcing_item_cancelamento on public.lista_sourcing_item
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.lista_sourcing_item from public, anon, authenticated;
grant select, insert, update on public.lista_sourcing_item to authenticated;
grant all on public.lista_sourcing_item to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('lista_sourcing', 5), ('lista_sourcing_item', 5)
    ) v(nome, politicas) loop
    t := r.nome;

    if to_regclass('public.' || t) is null then
      v_falhas := v_falhas || array['tabela ' || t || ' ausente'];
      continue;
    end if;

    select count(*) into v_n from information_schema.columns
     where table_schema = 'public' and table_name = t
       and column_name in ('created_at', 'updated_at', 'created_by', 'updated_by',
                           'cancelado_em', 'cancelado_por', 'motivo_cancelamento');
    if v_n <> 7 then
      v_falhas := v_falhas || array[t || ': colunas padrao ' || v_n || ', esperado 7'];
    end if;

    if not exists (select 1 from pg_trigger
                    where tgname = 'trg_' || t || '_updated_at' and not tgisinternal) then
      v_falhas := v_falhas || array[t || ': gatilho de atualizacao ausente'];
    end if;

    select count(*) into v_pol from pg_policies where schemaname = 'public' and tablename = t;
    if v_pol <> r.politicas then
      v_falhas := v_falhas || array[t || ': politicas ' || v_pol || ', esperado ' || r.politicas];
    end if;

    if not (select relrowsecurity from pg_class where oid = ('public.' || t)::regclass) then
      v_falhas := v_falhas || array[t || ': RLS desligada'];
    end if;

    if has_table_privilege('anon', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': anon le'];
    end if;

    if not has_table_privilege('authenticated', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': authenticated nao le'];
    end if;
  end loop;

  if cardinality(v_falhas) > 0 then
    raise exception 'E080: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
