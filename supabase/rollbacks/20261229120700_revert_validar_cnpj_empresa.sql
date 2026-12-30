-- Reversão da E061 — remove a tabela empresa e a função validar_cnpj.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and k.confrelid = 'public.empresa'::regclass
     and k.conrelid <> 'public.empresa'::regclass::oid;

  if v_dep is not null then
    raise exception 'empresa ainda é referenciada por: %', v_dep;
  end if;
end
$guarda$;

drop trigger if exists trg_empresa_tenant on public.empresa;
drop trigger if exists trg_empresa_updated_at on public.empresa;
drop table if exists public.empresa;
drop function if exists public.empresa_igualar_tenant();
drop function if exists public.validar_cnpj(text);

do $conferencia$
begin
  if to_regclass('public.empresa') is not null then
    raise exception 'empresa não foi removida';
  end if;

  if to_regproc('public.validar_cnpj(text)') is not null then
    raise exception 'validar_cnpj não foi removida';
  end if;

  if not exists (select 1 from pg_proc where proname = 'comex_marcar_atualizacao') then
    raise exception 'a função comex_marcar_atualizacao sumiu junto';
  end if;

  if not exists (select 1 from pg_proc where proname = 'comex_papel_em') then
    raise exception 'a função comex_papel_em sumiu junto';
  end if;
end
$conferencia$;

commit;
