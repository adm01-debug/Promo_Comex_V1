begin;

-- Reversão da E026: tira a trilha de auditoria, o registro de segurança e a âncora.
-- Ordem inversa da criação: gatilhos antes das funções, tabelas depois.
-- `comex_marcar_atualizacao` (E017) e `has_role` (E019) ficam.

drop trigger if exists z_audit_logs_no_truncate on public.audit_logs;
drop trigger if exists z_audit_logs_append_only on public.audit_logs;
drop trigger if exists z_audit_logs_hash on public.audit_logs;

drop function if exists public.audit_logs_bloquear_truncate();
drop function if exists public.audit_logs_bloquear_alteracao();
drop function if exists public.audit_logs_encadear_hash();
drop function if exists public.verificar_integridade_audit_logs();
drop function if exists public.audit_log_conteudo_canonico(public.audit_logs);

drop table if exists public.audit_logs_ancora;
drop table if exists public.audit_logs;
drop table if exists public.security_logs;

drop sequence if exists public.audit_logs_sequencia_seq;

drop type if exists public.audit_entity_type;
drop type if exists public.audit_action_type;

do $prova$
declare
  v_sobra integer;
begin
  select count(*) into v_sobra
    from pg_class c
    join pg_namespace n on n.oid = c.relnamespace
   where n.nspname = 'public'
     and c.relname in ('audit_logs', 'security_logs', 'audit_logs_ancora',
                       'audit_logs_sequencia_seq');

  if v_sobra > 0 then
    raise exception 'revert auditoria: sobraram % objetos', v_sobra;
  end if;

  select count(*) into v_sobra
    from pg_proc p
   where p.pronamespace = 'public'::regnamespace
     and p.proname in ('audit_logs_bloquear_truncate', 'audit_logs_bloquear_alteracao',
                       'audit_logs_encadear_hash', 'verificar_integridade_audit_logs',
                       'audit_log_conteudo_canonico');

  if v_sobra > 0 then
    raise exception 'revert auditoria: sobraram % funções', v_sobra;
  end if;

  if not exists (select 1 from pg_proc p
                  where p.pronamespace = 'public'::regnamespace
                    and p.proname = 'comex_marcar_atualizacao') then
    raise exception 'revert auditoria: comex_marcar_atualizacao (E017) sumiu';
  end if;

  if not exists (select 1 from pg_proc p
                  where p.pronamespace = 'public'::regnamespace
                    and p.proname = 'has_role') then
    raise exception 'revert auditoria: has_role (E019) sumiu';
  end if;
end
$prova$;

commit;
