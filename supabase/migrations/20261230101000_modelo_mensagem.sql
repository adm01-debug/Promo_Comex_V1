-- --------------------------------------------------------------------------
-- E082 - modelo_mensagem.
-- G09 Compra: todos da empresa leem; comprador, coordenador, administrador e assistente escrevem; coordenador e administrador cancelam.
-- Textos prontos para falar com fornecedor em ingles e chines, com variaveis
-- {{nome}}. orientacao_md diz quando usar e o que nunca dizer.
-- Contrato: plano/contrato/dados_05_sourcing.md e permissoes.md.
-- --------------------------------------------------------------------------

begin;

do $dom$
begin
  if not exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
                  where n.nspname = 'public' and t.typname = 'finalidade_mensagem') then
    create domain public.finalidade_mensagem as text;
  end if;
end
$dom$;
alter domain public.finalidade_mensagem drop constraint if exists ck_finalidade_mensagem_valor;
alter domain public.finalidade_mensagem add constraint ck_finalidade_mensagem_valor
  check (value in ('primeiro_contato', 'pedido_cotacao', 'cobranca_resposta', 'pedido_amostra', 'negociacao', 'confirmacao_pedido', 'confirmacao_dados_bancarios', 'acompanhamento_producao', 'reclamacao_qualidade', 'cobranca_prazo', 'agendamento_inspecao', 'pedido_documentos'));

create table if not exists public.modelo_mensagem (
  id                 uuid          not null default gen_random_uuid(),
  tenant_id          uuid          not null references public.tenants (id) on delete restrict,
  codigo             text          not null,
  nome               text          not null,
  finalidade         public.finalidade_mensagem not null,
  idioma             text          not null,
  assunto            text,
  corpo              text          not null,
  variaveis          text[]        not null default '{}',
  orientacao_md      text,
  ativo              boolean       not null default true,

  cancelado_em            timestamptz,
  cancelado_por           uuid,
  motivo_cancelamento     text,
  created_at              timestamptz   not null default now(),
  updated_at              timestamptz   not null default now(),
  created_by              uuid          default auth.uid(),
  updated_by              uuid,

  constraint pk_modelo_mensagem primary key (id)
);

comment on table public.modelo_mensagem is
  'Texto pronto para falar com fornecedor (E082), em en/zh/pt/es, com variaveis {{x}}.';

alter table public.modelo_mensagem drop constraint if exists ck_modelo_mensagem_idioma;
alter table public.modelo_mensagem add constraint ck_modelo_mensagem_idioma
  check (idioma in ('en', 'zh', 'pt', 'es'));

alter table public.modelo_mensagem drop constraint if exists ck_modelo_mensagem_corpo;
alter table public.modelo_mensagem add constraint ck_modelo_mensagem_corpo
  check (length(btrim(corpo)) > 0);

alter table public.modelo_mensagem drop constraint if exists uq_modelo_mensagem_codigo;
alter table public.modelo_mensagem add constraint uq_modelo_mensagem_codigo
  unique (tenant_id, codigo);

alter table public.modelo_mensagem drop constraint if exists uq_modelo_mensagem_idioma;
alter table public.modelo_mensagem add constraint uq_modelo_mensagem_idioma
  unique (tenant_id, codigo, idioma);

create index if not exists idx_modelo_mensagem_finalidade
  on public.modelo_mensagem (finalidade) where ativo;
create index if not exists idx_modelo_mensagem_tenant_id
  on public.modelo_mensagem (tenant_id);
drop trigger if exists trg_modelo_mensagem_updated_at on public.modelo_mensagem;
create trigger trg_modelo_mensagem_updated_at
  before update on public.modelo_mensagem
  for each row execute function public.comex_marcar_atualizacao();

alter table public.modelo_mensagem enable row level security;

drop policy if exists tenant_isolation_modelo_mensagem on public.modelo_mensagem;
create policy tenant_isolation_modelo_mensagem on public.modelo_mensagem
  as restrictive for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));

drop policy if exists modelo_mensagem_leitura on public.modelo_mensagem;
create policy modelo_mensagem_leitura on public.modelo_mensagem
  for select to authenticated
  using (tenant_in_my_group(tenant_id));

drop policy if exists modelo_mensagem_insercao on public.modelo_mensagem;
create policy modelo_mensagem_insercao on public.modelo_mensagem
  for insert to authenticated
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists modelo_mensagem_alteracao on public.modelo_mensagem;
create policy modelo_mensagem_alteracao on public.modelo_mensagem
  for update to authenticated
  using ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
         and cancelado_em is null)
  with check ((select public.comex_papel_em(array['buyer', 'coordinator', 'admin', 'assistente']::public.app_role[]))
              and cancelado_em is null);

drop policy if exists modelo_mensagem_cancelamento on public.modelo_mensagem;
create policy modelo_mensagem_cancelamento on public.modelo_mensagem
  for update to authenticated
  using ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[])));

revoke all on public.modelo_mensagem from public, anon, authenticated;
grant select, insert, update on public.modelo_mensagem to authenticated;
grant all on public.modelo_mensagem to service_role;
do $prova$
declare
  r        record;
  t        text;
  v_n      integer;
  v_pol    integer;
  v_falhas text[] := '{}';
begin
  for r in select * from (values
('modelo_mensagem', 5)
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
    raise exception 'E082: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;
