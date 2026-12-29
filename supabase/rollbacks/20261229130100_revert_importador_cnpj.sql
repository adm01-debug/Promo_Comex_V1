-- Reversão da E096 — remove a tabela importador_cnpj.
begin;

drop trigger if exists trg_importador_cnpj_updated_at on public.importador_cnpj;
drop table if exists public.importador_cnpj;

do $conferencia$
begin
  if to_regclass('public.importador_cnpj') is not null then
    raise exception 'importador_cnpj não foi removida';
  end if;

  if to_regclass('public.importador_nacional') is null then
    raise exception 'importador_nacional sumiu junto (ordem de reversão errada)';
  end if;

  if not exists (select 1 from pg_proc where proname = 'validar_cnpj') then
    raise exception 'validar_cnpj sumiu junto';
  end if;
end
$conferencia$;

commit;