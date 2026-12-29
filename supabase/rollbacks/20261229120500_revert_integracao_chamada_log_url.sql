-- Reversão da E223 — tira a trava de esquema de url_sem_segredo. A tabela fica.
begin;

alter table public.integracao_chamada_log
  drop constraint if exists ck_integracao_chamada_log_url;

do $conferencia$
begin
  if to_regclass('public.integracao_chamada_log') is null then
    raise exception 'integracao_chamada_log sumiu junto, e não devia';
  end if;

  if exists (select 1 from pg_constraint
              where conrelid = 'public.integracao_chamada_log'::regclass
                and conname = 'ck_integracao_chamada_log_url') then
    raise exception 'a trava de esquema de url_sem_segredo não foi removida';
  end if;
end
$conferencia$;

commit;