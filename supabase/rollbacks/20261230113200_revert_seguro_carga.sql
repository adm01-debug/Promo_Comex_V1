begin;

-- ------------------------------------------------------------------
-- Reversao da E132 (seguro_carga).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.seguro_carga') is null then
    raise exception 'E132: a tabela seguro_carga nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'seguro_carga'
     and c.conrelid <> 'public.seguro_carga'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E132: % chave(s) estrangeira(s) externa(s) dependem de seguro_carga; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_seguro_carga_updated_at on public.seguro_carga;
  drop trigger if exists a_fill_tenant_id on public.seguro_carga;

  drop table public.seguro_carga;

  if to_regclass('public.seguro_carga') is not null then
    v_falhas := v_falhas || array['a tabela seguro_carga sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.parceiro') is null then
    v_falhas := v_falhas || array['parceiro sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E132 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
