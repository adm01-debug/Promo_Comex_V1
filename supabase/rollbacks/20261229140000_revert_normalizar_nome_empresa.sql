-- Reversão da E097 — remove a função normalizar_nome_empresa.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_index i
    join pg_class c on c.oid = i.indexrelid
    join pg_namespace n on n.oid = c.relnamespace
   where pg_get_indexdef(i.indexrelid) like '%normalizar_nome_empresa%';

  if v_dep is not null then
    raise exception 'normalizar_nome_empresa ainda é usada por índice(s): %', v_dep;
  end if;
end
$guarda$;

drop function if exists public.normalizar_nome_empresa(text);

do $conferencia$
begin
  if to_regproc('public.normalizar_nome_empresa(text)') is not null then
    raise exception 'normalizar_nome_empresa não foi removida';
  end if;

  if not exists (select 1 from pg_proc where proname = 'validar_cnpj') then
    raise exception 'validar_cnpj sumiu junto';
  end if;

  if not exists (select 1 from pg_extension where extname = 'unaccent') then
    raise exception 'unaccent sumiu junto';
  end if;
end
$conferencia$;

commit;