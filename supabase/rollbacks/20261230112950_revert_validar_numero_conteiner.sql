begin;

-- Reversao da E128b (validar_numero_conteiner).
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regprocedure('public.validar_numero_conteiner(text)') is null then
    raise exception 'E128b: a funcao validar_numero_conteiner nao existe; nada a reverter.';
  end if;

  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'validar_numero_conteiner'
                and pg_get_functiondef(p.oid) ~* 'public\.conteiner\(id\)') then
    v_falhas := v_falhas || array['a funcao voltou a depender de conteiner; reverta a E128 antes'];
  end if;

  drop function public.validar_numero_conteiner(text);

  if to_regprocedure('public.validar_numero_conteiner(text)') is not null then
    v_falhas := v_falhas || array['a funcao sobreviveu'];
  end if;
  if to_regclass('public.conteiner') is null then
    v_falhas := v_falhas || array['conteiner sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E128b rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
