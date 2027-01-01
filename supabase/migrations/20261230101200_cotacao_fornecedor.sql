-- --------------------------------------------------------------------------
-- E084 - cotacao_fornecedor e cotacao_fornecedor_item, e a FK de rfq.cotacao_vencedora_id.
-- G09 Compra: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Proposta de um fornecedor para um RFQ. origem_resposta separa o que o fornecedor
-- digitou no link publico, o que foi lido por IA e o que foi importado.
-- custo_nacionalizado_unit_brl e preenchido pelo simulador, nao a mao.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;


create table if not exists public.cotacao_fornecedor (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  rfq_id              uuid          not null references public.rfq (id) on delete cascade,
  fornecedor_id       uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  recebida_em         timestamptz   not null,
  valida_ate          date,
  moeda_id            uuid          not null references public.moeda (id) on delete restrict,
  incoterm_id         uuid          references public.incoterm (id) on delete set null,
  porto_embarque_id   uuid          references public.local_logistico (id) on delete set null,
  prazo_producao_dias smallint,
  prazo_amostra_dias  smallint,
  condicao_pagamento  text,
  pct_sinal           numeric(5,2),
  custo_molde         numeric(14,2),
  custo_amostra       numeric(14,2),
  amostra_reembolsavel boolean,
  garantia_md         text,
  observacao_md       text,
  anexo_id            uuid,
  origem_resposta     text          not null,
  status              public.status_cotacao not null default 'recebida',
  pontuacao           numeric(5,2),

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_cotacao_fornecedor primary key (id)
);

comment on table public.cotacao_fornecedor is
  'Proposta de um fornecedor para um RFQ (E084). origem_resposta diz se veio do'
  ' link publico, digitada, lida por IA ou importada; pontuacao e do comparador.';

alter table public.cotacao_fornecedor drop constraint if exists ck_cotacao_fornecedor_origem;
alter table public.cotacao_fornecedor add constraint ck_cotacao_fornecedor_origem
  check (origem_resposta in ('link_publico', 'digitada', 'lida_por_ia', 'importada'));

alter table public.cotacao_fornecedor drop constraint if exists ck_cotacao_fornecedor_valores;
alter table public.cotacao_fornecedor add constraint ck_cotacao_fornecedor_valores
  check ((pct_sinal is null or pct_sinal between 0 and 100)
     and (custo_molde is null or custo_molde >= 0)
     and (custo_amostra is null or custo_amostra >= 0)
     and (prazo_producao_dias is null or prazo_producao_dias >= 0)
     and (prazo_amostra_dias is null or prazo_amostra_dias >= 0)
     and (pontuacao is null or pontuacao >= 0));

alter table public.cotacao_fornecedor drop constraint if exists uq_cotacao_fornecedor;
alter table public.cotacao_fornecedor add constraint uq_cotacao_fornecedor
  unique (rfq_id, fornecedor_id, recebida_em);

create index if not exists idx_cotacao_fornecedor_rfq on public.cotacao_fornecedor (rfq_id);
create index if not exists idx_cotacao_fornecedor_fornecedor on public.cotacao_fornecedor (fornecedor_id);
create index if not exists idx_cotacao_fornecedor_tenant_id on public.cotacao_fornecedor (tenant_id);

create table if not exists public.cotacao_fornecedor_item (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  cotacao_id          uuid          not null references public.cotacao_fornecedor (id) on delete cascade,
  rfq_item_id         uuid          not null references public.rfq_item (id) on delete cascade,
  quantidade          integer       not null,
  preco_unitario      numeric(14,4) not null,
  moq                 integer,
  material_ofertado   text,
  unidades_por_caixa  integer,
  caixa_comprimento_cm numeric(8,2),
  caixa_largura_cm    numeric(8,2),
  caixa_altura_cm     numeric(8,2),
  caixa_peso_bruto_kg numeric(8,2),
  desvio_especificacao_md text,
  custo_nacionalizado_unit_brl numeric(14,4),

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_cotacao_fornecedor_item primary key (id)
);

comment on table public.cotacao_fornecedor_item is
  'Preco de um item do RFQ na proposta (E084). desvio_especificacao_md registra o'
  ' que o fornecedor mudou em relacao ao pedido.';

alter table public.cotacao_fornecedor_item drop constraint if exists ck_cotacao_fornecedor_item_valores;
alter table public.cotacao_fornecedor_item add constraint ck_cotacao_fornecedor_item_valores
  check (quantidade > 0 and preco_unitario >= 0
     and (moq is null or moq > 0)
     and (unidades_por_caixa is null or unidades_por_caixa > 0)
     and (caixa_peso_bruto_kg is null or caixa_peso_bruto_kg >= 0)
     and (custo_nacionalizado_unit_brl is null or custo_nacionalizado_unit_brl >= 0));

alter table public.cotacao_fornecedor_item drop constraint if exists uq_cotacao_fornecedor_item;
alter table public.cotacao_fornecedor_item add constraint uq_cotacao_fornecedor_item
  unique (cotacao_id, rfq_item_id, quantidade);

create index if not exists idx_cotacao_fornecedor_item_cotacao on public.cotacao_fornecedor_item (cotacao_id);
create index if not exists idx_cotacao_fornecedor_item_rfq_item on public.cotacao_fornecedor_item (rfq_item_id);
create index if not exists idx_cotacao_fornecedor_item_tenant_id on public.cotacao_fornecedor_item (tenant_id);

-- FK de fks_tardias: rfq.cotacao_vencedora_id -> cotacao_fornecedor.
-- deferrable: a cotacao pode ser marcada vencedora na mesma transacao em que nasce.
alter table public.rfq drop constraint if exists fk_rfq_cotacao_vencedora;
alter table public.rfq add constraint fk_rfq_cotacao_vencedora
  foreign key (cotacao_vencedora_id) references public.cotacao_fornecedor (id)
  on delete set null deferrable initially immediate;
drop trigger if exists trg_cotacao_fornecedor_updated_at on public.cotacao_fornecedor;
create trigger trg_cotacao_fornecedor_updated_at
  before update on public.cotacao_fornecedor
  for each row execute function public.comex_marcar_atualizacao();

alter table public.cotacao_fornecedor enable row level security;

drop policy if exists tenant_isolation_cotacao_fornecedor on public.cotacao_fornecedor;
create policy tenant_isolation_cotacao_fornecedor on public.cotacao_fornecedor
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists cotacao_fornecedor_leitura on public.cotacao_fornecedor;
create policy cotacao_fornecedor_leitura on public.cotacao_fornecedor
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists cotacao_fornecedor_insercao on public.cotacao_fornecedor;
create policy cotacao_fornecedor_insercao on public.cotacao_fornecedor
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists cotacao_fornecedor_alteracao on public.cotacao_fornecedor;
create policy cotacao_fornecedor_alteracao on public.cotacao_fornecedor
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists cotacao_fornecedor_cancelamento on public.cotacao_fornecedor;
create policy cotacao_fornecedor_cancelamento on public.cotacao_fornecedor
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.cotacao_fornecedor from public, anon, authenticated;
grant select, insert, update on public.cotacao_fornecedor to authenticated;
grant all on public.cotacao_fornecedor to service_role;

drop trigger if exists trg_cotacao_fornecedor_item_updated_at on public.cotacao_fornecedor_item;
create trigger trg_cotacao_fornecedor_item_updated_at
  before update on public.cotacao_fornecedor_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.cotacao_fornecedor_item enable row level security;

drop policy if exists tenant_isolation_cotacao_fornecedor_item on public.cotacao_fornecedor_item;
create policy tenant_isolation_cotacao_fornecedor_item on public.cotacao_fornecedor_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists cotacao_fornecedor_item_leitura on public.cotacao_fornecedor_item;
create policy cotacao_fornecedor_item_leitura on public.cotacao_fornecedor_item
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists cotacao_fornecedor_item_insercao on public.cotacao_fornecedor_item;
create policy cotacao_fornecedor_item_insercao on public.cotacao_fornecedor_item
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists cotacao_fornecedor_item_alteracao on public.cotacao_fornecedor_item;
create policy cotacao_fornecedor_item_alteracao on public.cotacao_fornecedor_item
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists cotacao_fornecedor_item_cancelamento on public.cotacao_fornecedor_item;
create policy cotacao_fornecedor_item_cancelamento on public.cotacao_fornecedor_item
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.cotacao_fornecedor_item from public, anon, authenticated;
grant select, insert, update on public.cotacao_fornecedor_item to authenticated;
grant all on public.cotacao_fornecedor_item to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('cotacao_fornecedor', 5), ('cotacao_fornecedor_item', 5)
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

  if not exists (select 1 from pg_constraint where conname = 'fk_rfq_cotacao_vencedora' and condeferrable) then
    v_falhas := v_falhas || array['fk_rfq_cotacao_vencedora ausente ou nao deferrable'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E084: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
