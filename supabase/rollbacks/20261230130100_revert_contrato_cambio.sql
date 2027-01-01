begin;

-- ------------------------------------------------------------------
-- Reversao da E148 (contrato_cambio).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.contrato_cambio') is null then
    raise exception 'E148: a tabela contrato_cambio nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'contrato_cambio'
     and c.conrelid <> 'public.contrato_cambio'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E148: % chave(s) estrangeira(s) externa(s) dependem de contrato_cambio; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_contrato_cambio_updated_at on public.contrato_cambio;
  drop trigger if exists a_fill_tenant_id on public.contrato_cambio;

  drop table public.contrato_cambio;

  if to_regclass('public.contrato_cambio') is not null then
    v_falhas := v_falhas || array['a tabela contrato_cambio sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.empresa') is null then
    v_falhas := v_falhas || array['empresa sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if to_regclass('public.parceiro') is null then
    v_falhas := v_falhas || array['parceiro sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E148 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
