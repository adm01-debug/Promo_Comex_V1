-- Reversão da E039 — vínculo com outro sistema do ecossistema.
-- Não mexe no domínio sistema_externo: o tipo já pode estar em uso por outra
-- tabela, e valor a mais em enum não quebra nada.

begin;

-- Guarda: se alguma tabela ou função já usa o vínculo, a reversão para.
do $guarda$
declare
  v_dependente text;
begin
  select string_agg(pr.proname, ', ') into v_dependente
    from pg_proc pr
    join pg_namespace n on n.oid = pr.pronamespace
   where n.nspname not in ('pg_catalog', 'information_schema')
     and coalesce(pr.prosrc, '') ~ 'vinculo_externo';

  if v_dependente is not null then
    raise exception 'Reversao recusada: estas funcoes usam vinculo_externo: %. Reverta-as antes.',
      v_dependente;
  end if;

  select string_agg(c.relname, ', ') into v_dependente
    from pg_constraint co
    join pg_class c on c.oid = co.conrelid
   where co.confrelid = to_regclass('public.vinculo_externo')
     and c.relname <> 'vinculo_externo';

  if v_dependente is not null then
    raise exception 'Reversao recusada: estas tabelas apontam para vinculo_externo: %. Reverta-as antes.',
      v_dependente;
  end if;
end
$guarda$;

drop trigger if exists trg_vinculo_externo_updated_at on public.vinculo_externo;
drop trigger if exists a_fill_tenant_id on public.vinculo_externo;

drop table if exists public.vinculo_externo;

-- O domínio nasceu nesta migration; sai junto (só sai quando ninguém mais usa).
drop type if exists public.sistema_externo;

do $conferencia$
begin
  if to_regclass('public.vinculo_externo') is not null then
    raise exception 'Reversao incompleta: sobrou a tabela vinculo_externo';
  end if;

  if to_regprocedure('public.tenant_in_my_group(uuid)') is null then
    raise exception 'Reversao quebrou tenant_in_my_group()';
  end if;

  if to_regprocedure('public.fill_tenant_id_from_profile()') is null then
    raise exception 'Reversao quebrou fill_tenant_id_from_profile()';
  end if;

  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    raise exception 'Reversao quebrou comex_marcar_atualizacao()';
  end if;

  if to_regtype('public.sistema_externo') is not null then
    raise exception 'Reversao incompleta: sobrou o dominio sistema_externo';
  end if;
end
$conferencia$;

commit;