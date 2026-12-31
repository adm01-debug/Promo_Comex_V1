begin;

-- ------------------------------------------------------------------
-- Reversao da E129 (rastreio_evento).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.rastreio_evento') is null then
    raise exception 'E129: a tabela rastreio_evento nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'rastreio_evento'
     and c.conrelid <> 'public.rastreio_evento'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E129: % chave(s) estrangeira(s) externa(s) dependem de rastreio_evento; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_rastreio_evento_updated_at on public.rastreio_evento;
  drop trigger if exists a_fill_tenant_id on public.rastreio_evento;

  drop table public.rastreio_evento;

  if to_regclass('public.rastreio_evento') is not null then
    v_falhas := v_falhas || array['a tabela rastreio_evento sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.embarque') is null then
    v_falhas := v_falhas || array['embarque sumiu'];
  end if;
  if to_regclass('public.conteiner') is null then
    v_falhas := v_falhas || array['conteiner sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;
  if to_regclass('public.fonte_item_bruto') is null then
    v_falhas := v_falhas || array['fonte_item_bruto sumiu'];
  end if;
  if to_regclass('public.local_logistico') is null then
    v_falhas := v_falhas || array['local_logistico sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E129 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
