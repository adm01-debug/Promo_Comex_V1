-- --------------------------------------------------------------------------
-- REVERSAO de E066 - Nota do parceiro por processo
-- Desfaz: supabase/migrations/20261230095600_parceiro_avaliacao.sql
-- Ordem: tabelas (com suas dependencias) e depois os dominios criados.
-- --------------------------------------------------------------------------

begin;

do $funcoes$
declare
  r record;
begin
  for r in
    select tg.tgname, c.relname
      from pg_trigger tg
      join pg_class c on c.oid = tg.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
      join pg_proc p on p.oid = tg.tgfoid
     where n.nspname = 'public'
       and not tg.tgisinternal
       and p.proname in ('produto_montar_busca')
  loop
    execute format('drop trigger if exists %I on public.%I', r.tgname, r.relname);
  end loop;
  -- funcoes de gatilho ficam no esquema public, sem nome entre aspas
  for r in select unnest(array['produto_montar_busca']) as nome
  loop
    execute format('drop function if exists public.%I() cascade', r.nome);
  end loop;
end;
$funcoes$;

drop table if exists public.parceiro_avaliacao cascade;



do $rev$
declare
  v_sobra text[] := '{}';
  t        text;
begin
  foreach t in array array['parceiro_avaliacao'] loop
    if to_regclass('public.' || t) is not null then
      v_sobra := v_sobra || array['tabela ' || t];
    end if;
  end loop;
  if cardinality(v_sobra) > 0 then
    raise exception 'E066 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;
