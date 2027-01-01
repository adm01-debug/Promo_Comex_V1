begin;

-- Reversão da E027: remove as notificações, as preferências e tudo o que a
-- migração 20261228210000_notificacoes.sql criou. Recusa-se a rodar se houver
-- linha nas duas tabelas -- apagar aviso de usuário não é reversão, é perda de dado.
--
-- Ordem: políticas, gatilhos, índices e tabelas; depois a função de gatilho.
-- `notification_preferences_notificacao` não existe de propósito: nada é apagado em
-- cascata daqui.

do $guarda$
declare
  v_total bigint;
begin
  select (select count(*) from public.notifications)
       + (select count(*) from public.notification_preferences)
    into v_total;

  if v_total > 0 then
    raise exception
      'E027: % linha(s) em notifications/notification_preferences; a reversão só roda com as duas vazias',
      v_total;
  end if;
end
$guarda$;

-- 1. Políticas.
drop policy if exists notifications_proprio_usuario on public.notifications;
drop policy if exists notifications_proprio_usuario_marcar_lida on public.notifications;
drop policy if exists notifications_proprio_usuario_apagar on public.notifications;
drop policy if exists notifications_proprio_usuario_criar on public.notifications;
drop policy if exists notificacoes_isolar_empresa on public.notifications;
drop policy if exists preferencias_proprio_usuario on public.notification_preferences;
drop policy if exists preferencias_isolar_empresa on public.notification_preferences;

-- 2. Gatilhos (caem junto com a tabela; explícitos para a prova conferir).
drop trigger if exists zz_notificacoes_user_empresa on public.notifications;
drop trigger if exists zz_notificacoes_preferencias_empresa on public.notification_preferences;
drop trigger if exists notification_preferences_marcar_atualizacao on public.notification_preferences;

-- 3. Tabelas (os índices e as constraints caem com elas).
drop table if exists public.notifications;
drop table if exists public.notification_preferences;

-- 4. Função de gatilho, só depois das tabelas que a usavam.
drop function if exists public.zz_notificacoes_preenchem_empresa();

-- 5. Prova: zero sobra, e o que é de outras etapas continua intacto.

do $prova$
declare
  v_sobra text;
begin
  select string_agg(nome, ', ') into v_sobra
    from (select c.relname as nome
            from pg_class c join pg_namespace n on n.oid = c.relnamespace
           where n.nspname = 'public'
             and c.relname in ('notifications', 'notification_preferences')
          union all
          select p.proname
            from pg_proc p join pg_namespace n on n.oid = p.pronamespace
           where n.nspname = 'public' and p.proname = 'zz_notificacoes_preenchem_empresa'
          union all
          select t.tgname
            from pg_trigger t
           where t.tgname in ('zz_notificacoes_user_empresa',
                              'zz_notificacoes_preferencias_empresa',
                              'notification_preferences_marcar_atualizacao')
         ) s;

  if v_sobra is not null then
    raise exception 'E027 reversão: sobrou %', v_sobra;
  end if;

  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    raise exception 'E027 reversão: comex_marcar_atualizacao() desapareceu';
  end if;

  if to_regprocedure('public.tenant_in_my_group(uuid)') is null then
    raise exception 'E027 reversão: tenant_in_my_group() desapareceu';
  end if;
end
$prova$;

commit;
