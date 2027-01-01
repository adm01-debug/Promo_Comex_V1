begin;

-- ------------------------------------------------------------------
-- Reversao da E127 (embarque).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.embarque') is null then
    raise exception 'E127: a tabela embarque nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'embarque'
     and c.conrelid <> 'public.embarque'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E127: % chave(s) estrangeira(s) externa(s) dependem de embarque; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_embarque_updated_at on public.embarque;
  drop trigger if exists a_fill_tenant_id on public.embarque;

  drop table public.embarque;

  if to_regclass('public.embarque') is not null then
    v_falhas := v_falhas || array['a tabela embarque sobreviveu'];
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
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if to_regclass('public.parceiro') is null then
    v_falhas := v_falhas || array['parceiro sumiu'];
  end if;
  if to_regclass('public.local_logistico') is null then
    v_falhas := v_falhas || array['local_logistico sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E127 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
