begin;

-- ------------------------------------------------------------------
-- Reversao da E121 (processo_documento).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.processo_documento') is null then
    raise exception 'E121: a tabela processo_documento nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'processo_documento'
     and c.conrelid <> 'public.processo_documento'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E121: % chave(s) estrangeira(s) externa(s) dependem de processo_documento; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_processo_documento_updated_at on public.processo_documento;
  drop trigger if exists a_fill_tenant_id on public.processo_documento;

  drop table public.processo_documento;

  if to_regclass('public.processo_documento') is not null then
    v_falhas := v_falhas || array['a tabela processo_documento sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fill_tenant_id_from_profile') then
    v_falhas := v_falhas || array['fill_tenant_id_from_profile sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.processo_importacao') is null then
    v_falhas := v_falhas || array['processo_importacao sumiu'];
  end if;
  if to_regclass('public.documento_tipo') is null then
    v_falhas := v_falhas || array['documento_tipo sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if to_regclass('public.pedido_exterior') is null then
    v_falhas := v_falhas || array['pedido_exterior sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E121 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
