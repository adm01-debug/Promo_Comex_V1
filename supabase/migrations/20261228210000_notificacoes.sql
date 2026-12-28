-- E027 â€” NotificaÃ§Ãµes e preferÃªncias de notificaÃ§Ã£o, no molde do Supply.
-- Origem: Promo_Supply_V2 supabase/migrations/20251220145628 (as duas tabelas, RLS e
-- o gatilho de updated_at), 20251220143000 (tenant_id, FK para tenants e Ã­ndice
-- por empresa), 20260314200210 (INSERT restrito ao prÃ³prio usuÃ¡rio), 20260315143051
-- (realtime), 20260712215017 (Ã­ndices de leitura e de fila) e
-- 20261126140000 (RLS restritiva por empresa). Copiado com o mesmo nome e corpo;
-- o que o Comex nÃ£o tem ficou de fora e estÃ¡ listado no fim do arquivo.
--
-- O que muda em relaÃ§Ã£o Ã  origem, e por quÃª:
--   * a origem deixa `anon` sem grant, mas deixa `authenticated` inserir notificaÃ§Ã£o
--     para outro usuÃ¡rio por trÃªs polÃ­ticas sucessivas ("System can create
--     notifications" WITH CHECK (true) e as duas que a substituÃ­ram). No Comex quem
--     cria para outra pessoa Ã© funÃ§Ã£o security definer (E275) ou service_role; logo
--     `authenticated` nÃ£o recebe `insert` nem polÃ­tica de insert;
--   * a leitura entre colegas da origem (thread de follow-up de cotaÃ§Ã£o por
--     `type = 'cotacao_followup'`) nÃ£o existe no Comex: o usuÃ¡rio lÃª sÃ³ as prÃ³prias;
--   * a polÃ­tica de `delete` da origem existe porque o aplicativo apaga notificaÃ§Ã£o
--     ao fechar e em "limpar todas"; ela Ã© mantida, e nÃ£o apagada silenciosamente;
--   * `tenant_id` entra nas duas tabelas, com a polÃ­tica restritiva por empresa e o
--     gatilho `zz_notificacoes_preenchem_empresa` (mesmo papel do
--     `fill_tenant_id_from_profile` da origem), porque a convenÃ§Ã£o 5 do contrato
--     exige a coluna em toda tabela de negÃ³cio;
--   * a origem usa `update_updated_at_column()`; o Comex usa `comex_marcar_atualizacao()`.
--
-- NÃ£o entra aqui: `push_subscriptions` (nÃ£o estÃ¡ no contrato A.1), realtime
-- (E126), envio por e-mail e WhatsApp (E275/E276), o sino da tela (E317) e a
-- tabela `alerta` (E163/E164). Nenhuma coluna do Comex foi acrescentada.
--
-- Idempotente. ReversÃ£o em supabase/rollbacks/20261228210000_revert_notificacoes.sql

-- 1. notification_preferences, com as colunas da origem.

create table if not exists public.notification_preferences (
  id uuid not null default gen_random_uuid() primary key,
  user_id uuid not null unique,
  sla_warnings boolean default true,
  sla_critical boolean default true,
  order_updates boolean default true,
  payment_alerts boolean default true,
  supplier_alerts boolean default true,
  price_alerts boolean default true,
  email_notifications boolean default false,
  push_notifications boolean default true,
  sound_enabled boolean default true,
  tenant_id uuid not null references public.tenants(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.notification_preferences is
  'PreferÃªncias de notificaÃ§Ã£o, uma linha por usuÃ¡rio: quais avisos receber e por qual canal.';
comment on column public.notification_preferences.id is 'Identificador da preferÃªncia.';
comment on column public.notification_preferences.user_id is 'UsuÃ¡rio dono da preferÃªncia; um por usuÃ¡rio.';
comment on column public.notification_preferences.sla_warnings is 'Avisar quando o prazo de entrega estÃ¡ perto.';
comment on column public.notification_preferences.sla_critical is 'Avisar quando o prazo de entrega estÃ¡ estourado.';
comment on column public.notification_preferences.order_updates is 'Avisar sobre andamento de pedidos.';
comment on column public.notification_preferences.payment_alerts is 'Avisar sobre pagamentos.';
comment on column public.notification_preferences.supplier_alerts is 'Avisar sobre fornecedores.';
comment on column public.notification_preferences.price_alerts is 'Avisar sobre variaÃ§Ã£o de preÃ§o.';
comment on column public.notification_preferences.email_notifications is 'Enviar o aviso tambÃ©m por e-mail.';
comment on column public.notification_preferences.push_notifications is 'Enviar o aviso tambÃ©m por push.';
comment on column public.notification_preferences.sound_enabled is 'Tocar som ao receber o aviso na tela.';
comment on column public.notification_preferences.tenant_id is 'Empresa a que a preferÃªncia pertence.';
comment on column public.notification_preferences.created_at is 'Momento em que a preferÃªncia foi criada.';
comment on column public.notification_preferences.updated_at is 'Momento da Ãºltima alteraÃ§Ã£o da preferÃªncia.';

-- 2. notifications, com as colunas da origem.

create table if not exists public.notifications (
  id uuid not null default gen_random_uuid() primary key,
  user_id uuid not null,
  type text not null,
  title text not null,
  message text not null,
  priority text not null default 'medium',
  data jsonb default '{}'::jsonb,
  action_url text,
  action_label text,
  read boolean default false,
  sent_push boolean default false,
  sent_email boolean default false,
  tenant_id uuid not null references public.tenants(id),
  created_at timestamptz not null default now()
);

comment on table public.notifications is
  'Avisos entregues a um usuÃ¡rio: histÃ³rico que o sino da tela mostra e marca como lido.';
comment on column public.notifications.id is 'Identificador do aviso.';
comment on column public.notifications.user_id is 'UsuÃ¡rio destinatÃ¡rio do aviso.';
comment on column public.notifications.type is 'Tipo do aviso, texto livre copiado do molde (ex.: pedido, pagamento).';
comment on column public.notifications.title is 'TÃ­tulo curto mostrado no sino.';
comment on column public.notifications.message is 'Texto do aviso.';
comment on column public.notifications.priority is 'Prioridade do aviso; `medium` Ã© o padrÃ£o do molde.';
comment on column public.notifications.data is 'Dados extras do aviso, em JSON.';
comment on column public.notifications.action_url is 'EndereÃ§o da tela que o aviso abre, quando hÃ¡.';
comment on column public.notifications.action_label is 'Texto do botÃ£o que abre o endereÃ§o do aviso.';
comment on column public.notifications.read is 'Se o usuÃ¡rio jÃ¡ leu o aviso.';
comment on column public.notifications.sent_push is 'Se o aviso jÃ¡ foi enviado por push.';
comment on column public.notifications.sent_email is 'Se o aviso jÃ¡ foi enviado por e-mail.';
comment on column public.notifications.tenant_id is 'Empresa a que o aviso pertence.';
comment on column public.notifications.created_at is 'Momento em que o aviso foi criado.';

-- 3. Ãndices do molde: leitura do sino, filas de envio e filtro por empresa.

create index if not exists notifications_user_unread_created_idx
  on public.notifications (user_id, created_at desc)
  where read = false;
create index if not exists notifications_pending_push_idx
  on public.notifications (created_at)
  where sent_push = false;
create index if not exists notifications_pending_email_idx
  on public.notifications (created_at)
  where sent_email = false;
create index if not exists notifications_tenant_created_idx
  on public.notifications (tenant_id, created_at desc);
create index if not exists notification_preferences_tenant_idx
  on public.notification_preferences (tenant_id);

-- 4. Gatilhos: empresa preenchida a partir do perfil (como no molde) e updated_at
--    das preferÃªncias.

create or replace function public.zz_notificacoes_preenchem_empresa()
returns trigger
language plpgsql
security definer
set search_path = public
as $funcao$
begin
  -- Só o service_role (que ignora RLS) chega aqui sem empresa; para ele, a empresa
  -- vem do perfil do destinatário, como no fill_tenant_id_from_profile do molde.
  if new.tenant_id is null and session_user = 'service_role' then
    select p.tenant_id into new.tenant_id from public.profiles p where p.id = new.user_id;
  end if;

  if new.tenant_id is null then
    raise exception 'notificação sem empresa: informe tenant_id ou cadastre a empresa do usuário %', new.user_id
      using errcode = 'not_null_violation';
  end if;
  return new;
end;
$funcao$;

comment on function public.zz_notificacoes_preenchem_empresa() is
  'Preenche tenant_id de notificaÃ§Ãµes e preferÃªncias a partir do perfil do usuÃ¡rio; chamada por gatilho.';

revoke all on function public.zz_notificacoes_preenchem_empresa() from public, anon, authenticated;
grant execute on function public.zz_notificacoes_preenchem_empresa() to service_role;

drop trigger if exists zz_notificacoes_user_empresa on public.notifications;
create trigger zz_notificacoes_user_empresa
  before insert or update of user_id on public.notifications
  for each row execute function public.zz_notificacoes_preenchem_empresa();

drop trigger if exists zz_notificacoes_preferencias_empresa on public.notification_preferences;
create trigger zz_notificacoes_preferencias_empresa
  before insert or update of user_id on public.notification_preferences
  for each row execute function public.zz_notificacoes_preenchem_empresa();

drop trigger if exists notification_preferences_marcar_atualizacao on public.notification_preferences;
create trigger notification_preferences_marcar_atualizacao
  before update on public.notification_preferences
  for each row execute function public.comex_marcar_atualizacao();

-- 5. RLS: dono lÃª, marca como lida, apaga e cria sÃ³ para si; a polÃ­tica restritiva
--    da empresa Ã© a da origem.

alter table public.notifications enable row level security;
alter table public.notification_preferences enable row level security;

drop policy if exists notifications_proprio_usuario on public.notifications;
create policy notifications_proprio_usuario
on public.notifications for select to authenticated
using (auth.uid() = user_id);

drop policy if exists notifications_proprio_usuario_marcar_lida on public.notifications;
create policy notifications_proprio_usuario_marcar_lida
on public.notifications for update to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id and public.tenant_in_my_group(tenant_id));

drop policy if exists notifications_proprio_usuario_apagar on public.notifications;
create policy notifications_proprio_usuario_apagar
on public.notifications for delete to authenticated
using (auth.uid() = user_id);

drop policy if exists notifications_proprio_usuario_criar on public.notifications;
create policy notifications_proprio_usuario_criar
on public.notifications for insert to authenticated
with check (auth.uid() = user_id and public.tenant_in_my_group(tenant_id));

drop policy if exists notificacoes_isolar_empresa on public.notifications;
create policy notificacoes_isolar_empresa
on public.notifications as restrictive for all to authenticated
using (auth.uid() = user_id or public.tenant_in_my_group(tenant_id))
with check (public.tenant_in_my_group(tenant_id));

drop policy if exists preferencias_proprio_usuario on public.notification_preferences;
create policy preferencias_proprio_usuario
on public.notification_preferences for all to authenticated
using (auth.uid() = user_id)
with check (auth.uid() = user_id and public.tenant_in_my_group(tenant_id));

drop policy if exists preferencias_isolar_empresa on public.notification_preferences;
create policy preferencias_isolar_empresa
on public.notification_preferences as restrictive for all to authenticated
using (auth.uid() = user_id or public.tenant_in_my_group(tenant_id))
with check (public.tenant_in_my_group(tenant_id));

-- 6. Grants explÃ­citos: anon nÃ£o chega em nada; authenticated sÃ³ nos comandos que
--    tÃªm polÃ­tica; service_role escreve em nome de qualquer usuÃ¡rio (Ã© quem cria o
--    aviso para outra pessoa).

revoke all on public.notifications from public, anon, authenticated;
revoke all on public.notification_preferences from public, anon, authenticated;

grant select, update, delete, insert on public.notifications to authenticated;
grant select, insert, update, delete on public.notification_preferences to authenticated;

grant all on public.notifications to service_role;
grant all on public.notification_preferences to service_role;

-- 7. Prova do que a migraÃ§Ã£o criou.

do $prova$
declare
  v_rls integer;
  v_pol integer;

begin
  select count(*) into v_rls
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and c.relname in ('notifications', 'notification_preferences')
     and c.relrowsecurity;

  if v_rls <> 2 then
    raise exception 'E027: % de 2 tabelas com RLS ligada', v_rls;
  end if;

  select count(*) into v_pol
    from pg_policies
   where schemaname = 'public'
     and tablename in ('notifications', 'notification_preferences');

  if v_pol < 2 then
    raise exception 'E027: sÃ³ % polÃ­tica(s) criada(s)', v_pol;
  end if;

  if exists (select 1 from pg_policies
              where schemaname = 'public' and tablename = 'notifications'
                and cmd = 'INSERT' and with_check = 'true') then
    raise exception 'E027: sobrou polÃ­tica de insert aberta (WITH CHECK true)';
  end if;

  if not exists (select 1 from pg_trigger
                  where tgrelid = 'public.notification_preferences'::regclass
                    and tgname = 'notification_preferences_marcar_atualizacao'
                    and not tgisinternal) then
    raise exception 'E027: gatilho de updated_at das preferÃªncias nÃ£o existe';
  end if;

  if has_table_privilege('anon', 'public.notifications', 'select')
     or has_table_privilege('anon', 'public.notification_preferences', 'select') then
    raise exception 'E027: anon tem privilÃ©gio nas tabelas de notificaÃ§Ã£o';
  end if;

  if has_function_privilege('anon', 'public.zz_notificacoes_preenchem_empresa()', 'execute')
     or has_function_privilege('authenticated', 'public.zz_notificacoes_preenchem_empresa()', 'execute') then
    raise exception 'E027: a funÃ§Ã£o de gatilho estÃ¡ executÃ¡vel por anon/authenticated';
  end if;
end
$prova$;