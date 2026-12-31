-- --------------------------------------------------------------------------
-- E081 - interacao_fornecedor.
-- G09 Compra: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Historico de conversa com o fornecedor em qualquer canal: a memoria da
-- negociacao. compromisso_assumido e proxima_acao transformam conversa em
-- compromisso com prazo; proxima_acao_feita_em vazio e vencida alimenta vw_minhas_pendencias.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'canal_contato') then
    create domain public.canal_contato as text;
  end if;
end
$dom$;
alter domain public.canal_contato drop constraint if exists ck_canal_contato_valor;
alter domain public.canal_contato add constraint ck_canal_contato_valor
  check (value in ('email', 'whatsapp', 'wechat', 'alibaba_chat', 'telefone', 'video_chamada', 'presencial', 'plataforma'));

create table if not exists public.interacao_fornecedor (
  id                   uuid          not null default gen_random_uuid(),
  tenant_id            uuid          not null references public.tenants (id) on delete restrict,
  fornecedor_id        uuid          not null references public.fornecedor_exterior (id) on delete cascade,
  contato_id           uuid          references public.fornecedor_contato (id) on delete set null,
  canal                public.canal_contato not null,
  direcao              text          not null,
  assunto              text,
  resumo               text          not null,
  texto                text,
  ocorrida_em          timestamptz   not null default now(),
  entidade_tipo        text,
  entidade_id          uuid,
  compromisso_assumido text,
  proxima_acao         text,
  proxima_acao_em      date,
  usuario_id           uuid,
  proxima_acao_feita_em timestamptz,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_interacao_fornecedor primary key (id)
);

comment on table public.interacao_fornecedor is
  'Historico de conversa com o fornecedor (E081): a memoria da negociacao, com'
  ' o que ele prometeu e qual a proxima acao com prazo.';

alter table public.interacao_fornecedor drop constraint if exists ck_interacao_fornecedor_direcao;
alter table public.interacao_fornecedor add constraint ck_interacao_fornecedor_direcao
  check (direcao in ('enviada', 'recebida', 'interna'));

alter table public.interacao_fornecedor drop constraint if exists ck_interacao_fornecedor_proxima;
alter table public.interacao_fornecedor add constraint ck_interacao_fornecedor_proxima
  check ((proxima_acao is null and proxima_acao_em is null)
      or (proxima_acao is not null and proxima_acao_em is not null));

create index if not exists idx_interacao_fornecedor_fornecedor
  on public.interacao_fornecedor (fornecedor_id, ocorrida_em desc);
create index if not exists idx_interacao_fornecedor_proxima_acao
  on public.interacao_fornecedor (proxima_acao_em)
  where proxima_acao_em is not null and proxima_acao_feita_em is null;
create index if not exists idx_interacao_fornecedor_entidade
  on public.interacao_fornecedor (entidade_tipo, entidade_id)
  where entidade_id is not null;
create index if not exists idx_interacao_fornecedor_tenant_id
  on public.interacao_fornecedor (tenant_id);
drop trigger if exists trg_interacao_fornecedor_updated_at on public.interacao_fornecedor;
create trigger trg_interacao_fornecedor_updated_at
  before update on public.interacao_fornecedor
  for each row execute function public.comex_marcar_atualizacao();

alter table public.interacao_fornecedor enable row level security;

drop policy if exists tenant_isolation_interacao_fornecedor on public.interacao_fornecedor;
create policy tenant_isolation_interacao_fornecedor on public.interacao_fornecedor
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists interacao_fornecedor_leitura on public.interacao_fornecedor;
create policy interacao_fornecedor_leitura on public.interacao_fornecedor
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists interacao_fornecedor_insercao on public.interacao_fornecedor;
create policy interacao_fornecedor_insercao on public.interacao_fornecedor
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists interacao_fornecedor_alteracao on public.interacao_fornecedor;
create policy interacao_fornecedor_alteracao on public.interacao_fornecedor
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists interacao_fornecedor_cancelamento on public.interacao_fornecedor;
create policy interacao_fornecedor_cancelamento on public.interacao_fornecedor
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.interacao_fornecedor from public, anon, authenticated;
grant select, insert, update on public.interacao_fornecedor to authenticated;
grant all on public.interacao_fornecedor to service_role;

-- vw_minhas_pendencias: o que prometi fazer e ainda nao fiz, por data.
create or replace view public.vw_minhas_pendencias
with (security_invoker = true)
as
select i.id                as interacao_id,
       i.tenant_id,
       i.fornecedor_id,
       f.nome_en           as fornecedor_nome,
       i.proxima_acao,
       i.proxima_acao_em,
       (i.proxima_acao_em < current_date) as vencida,
       i.canal,
       i.resumo
  from public.interacao_fornecedor i
  join public.fornecedor_exterior f on f.id = i.fornecedor_id
 where i.proxima_acao_em is not null
   and i.proxima_acao_feita_em is null
   and i.cancelado_em is null;

comment on view public.vw_minhas_pendencias is
  'Seguimentos combinados com fornecedor que ainda nao foram feitos (E081).';
grant select on public.vw_minhas_pendencias to authenticated;

do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('interacao_fornecedor', 5)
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
    raise exception 'E081: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
