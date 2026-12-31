-- --------------------------------------------------------------------------
-- E077 - verificacao_execucao e verificacao_execucao_item.
-- G09 Compra: todos da empresa leem; comprador, coordenador e administrador escrevem.
-- Uma aplicacao de um modelo a um fornecedor, pedido, embarque ou processo.
-- entidade_tipo diz sobre o que e (fornecedor, processo, embarque...), entidade_id
-- aponta para o registro. Item reprovado em pergunta critico reprova o conjunto.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;


create table if not exists public.verificacao_execucao (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  modelo_id           uuid          not null references public.verificacao_modelo (id) on delete restrict,
  modelo_versao       smallint      not null,
  entidade_tipo       text          not null,
  entidade_id         uuid          not null,
  status              text          not null default 'em_andamento',
  pontuacao           smallint,
  pontuacao_maxima    smallint,
  parecer_md          text,
  responsavel_id      uuid,
  concluida_em        timestamptz,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_verificacao_execucao primary key (id)
);

comment on table public.verificacao_execucao is
  'Aplicacao de um modelo de verificacao a um registro (E077). modelo_versao'
  ' congela a versao usada, para o parecer antigo nao mudar quando o modelo muda.';

alter table public.verificacao_execucao drop constraint if exists ck_verificacao_execucao_status;
alter table public.verificacao_execucao add constraint ck_verificacao_execucao_status
  check (status in ('em_andamento', 'concluida', 'reprovada', 'cancelada'));

alter table public.verificacao_execucao drop constraint if exists ck_verificacao_execucao_pontos;
alter table public.verificacao_execucao add constraint ck_verificacao_execucao_pontos
  check ((pontuacao is null or pontuacao >= 0)
     and (pontuacao_maxima is null or pontuacao_maxima >= 0)
     and (pontuacao is null or pontuacao_maxima is null or pontuacao <= pontuacao_maxima));

alter table public.verificacao_execucao drop constraint if exists ck_verificacao_execucao_conclusao;
alter table public.verificacao_execucao add constraint ck_verificacao_execucao_conclusao
  check (status = 'em_andamento' or concluida_em is not null);

create index if not exists idx_verificacao_execucao_entidade
  on public.verificacao_execucao (entidade_tipo, entidade_id);
create index if not exists idx_verificacao_execucao_modelo
  on public.verificacao_execucao (modelo_id);
create index if not exists idx_verificacao_execucao_tenant_id
  on public.verificacao_execucao (tenant_id);

create table if not exists public.verificacao_execucao_item (
  id                  uuid          not null default gen_random_uuid(),
  tenant_id           uuid          not null references public.tenants (id) on delete restrict,
  execucao_id         uuid          not null references public.verificacao_execucao (id) on delete cascade,
  modelo_item_id      uuid          not null references public.verificacao_modelo_item (id) on delete restrict,
  resposta            public.resposta_checklist not null default 'pendente',
  observacao          text,
  anexo_id            uuid,
  respondido_por      uuid,
  respondido_em       timestamptz,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_verificacao_execucao_item primary key (id)
);

comment on table public.verificacao_execucao_item is
  'Resposta de um item do modelo na execucao (E077).';

alter table public.verificacao_execucao_item drop constraint if exists uq_verificacao_execucao_item;
alter table public.verificacao_execucao_item add constraint uq_verificacao_execucao_item
  unique (execucao_id, modelo_item_id);

alter table public.verificacao_execucao_item drop constraint if exists ck_verificacao_execucao_item_resposta;
alter table public.verificacao_execucao_item add constraint ck_verificacao_execucao_item_resposta
  check (resposta = 'pendente'
         or (respondido_por is not null and respondido_em is not null));

create index if not exists idx_verificacao_execucao_item_execucao
  on public.verificacao_execucao_item (execucao_id);
create index if not exists idx_verificacao_execucao_item_tenant_id
  on public.verificacao_execucao_item (tenant_id);

-- Pontua e decide o conjunto: critico reprovado reprova tudo.
create or replace function public.verificacao_execucao_pontuar()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_exec    uuid := coalesce(new.execucao_id, old.execucao_id);
  v_pontos  integer;
  v_maximo  integer;
  v_critico integer;
begin
  select coalesce(sum(mi.peso) filter (where i.resposta = 'ok'), 0),
         coalesce(sum(mi.peso), 0),
         count(*) filter (where mi.critico and i.resposta = 'reprovado')
    into v_pontos, v_maximo, v_critico
    from public.verificacao_execucao_item i
    join public.verificacao_modelo_item mi on mi.id = i.modelo_item_id
   where i.execucao_id = v_exec
     and i.cancelado_em is null;

  update public.verificacao_execucao
     set pontuacao = v_pontos,
         pontuacao_maxima = v_maximo,
         status = case
                    when v_critico > 0 then 'reprovada'
                    else status
                  end,
         updated_by = auth.uid()
   where id = v_exec
     and status = 'em_andamento';

  return coalesce(new, old);
end;
$$;

revoke all on function public.verificacao_execucao_pontuar() from public, anon, authenticated;

drop trigger if exists trg_verificacao_execucao_pontuar on public.verificacao_execucao_item;
create trigger trg_verificacao_execucao_pontuar
  after insert or update or delete on public.verificacao_execucao_item
  for each row execute function public.verificacao_execucao_pontuar();
create or replace function public.verificacao_execucao_fixar_versao()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  select versao into new.modelo_versao from public.verificacao_modelo where id = new.modelo_id;
  if new.modelo_versao is null then
    raise exception 'E077: modelo de verificacao inexistente' using errcode = 'P0002';
  end if;
  return new;
end;
$$;

revoke all on function public.verificacao_execucao_fixar_versao() from public, anon, authenticated;

drop trigger if exists trg_verificacao_execucao_versao on public.verificacao_execucao;
create trigger trg_verificacao_execucao_versao
  before insert on public.verificacao_execucao
  for each row execute function public.verificacao_execucao_fixar_versao();

drop trigger if exists trg_verificacao_execucao_updated_at on public.verificacao_execucao;
create trigger trg_verificacao_execucao_updated_at
  before update on public.verificacao_execucao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.verificacao_execucao enable row level security;

drop policy if exists tenant_isolation_verificacao_execucao on public.verificacao_execucao;
create policy tenant_isolation_verificacao_execucao on public.verificacao_execucao
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_execucao_leitura on public.verificacao_execucao;
create policy verificacao_execucao_leitura on public.verificacao_execucao
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_execucao_insercao on public.verificacao_execucao;
create policy verificacao_execucao_insercao on public.verificacao_execucao
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_execucao_alteracao on public.verificacao_execucao;
create policy verificacao_execucao_alteracao on public.verificacao_execucao
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_execucao_cancelamento on public.verificacao_execucao;
create policy verificacao_execucao_cancelamento on public.verificacao_execucao
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.verificacao_execucao from public, anon, authenticated;
grant select, insert, update on public.verificacao_execucao to authenticated;
grant all on public.verificacao_execucao to service_role;

drop trigger if exists trg_verificacao_execucao_item_updated_at on public.verificacao_execucao_item;
create trigger trg_verificacao_execucao_item_updated_at
  before update on public.verificacao_execucao_item
  for each row execute function public.comex_marcar_atualizacao();

alter table public.verificacao_execucao_item enable row level security;

drop policy if exists tenant_isolation_verificacao_execucao_item on public.verificacao_execucao_item;
create policy tenant_isolation_verificacao_execucao_item on public.verificacao_execucao_item
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_execucao_item_leitura on public.verificacao_execucao_item;
create policy verificacao_execucao_item_leitura on public.verificacao_execucao_item
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists verificacao_execucao_item_insercao on public.verificacao_execucao_item;
create policy verificacao_execucao_item_insercao on public.verificacao_execucao_item
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_execucao_item_alteracao on public.verificacao_execucao_item;
create policy verificacao_execucao_item_alteracao on public.verificacao_execucao_item
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists verificacao_execucao_item_cancelamento on public.verificacao_execucao_item;
create policy verificacao_execucao_item_cancelamento on public.verificacao_execucao_item
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.verificacao_execucao_item from public, anon, authenticated;
grant select, insert, update on public.verificacao_execucao_item to authenticated;
grant all on public.verificacao_execucao_item to service_role;

do $prova$
declare
  v_falhas text[] := '{}';
  t        text;
  v_n      integer;
  v_pol    integer;
begin
  foreach t in array array['verificacao_execucao', 'verificacao_execucao_item'] loop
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
    if v_pol <> 5 then
      v_falhas := v_falhas || array[t || ': politicas ' || v_pol || ', esperado 5'];
    end if;

    if not (select relrowsecurity from pg_class where oid = ('public.' || t)::regclass) then
      v_falhas := v_falhas || array[t || ': RLS desligada'];
    end if;

    if has_table_privilege('anon', 'public.' || t, 'select') then
      v_falhas := v_falhas || array[t || ': anon le'];
    end if;
  end loop;

  if cardinality(v_falhas) > 0 then
    raise exception 'E077: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
