begin;

-- ------------------------------------------------------------------
-- Reversao da E099 (embarque_registro).
-- Desfaz tudo o que a migration 20261229170000_embarque_registro.sql criou.
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.embarque_registro') is null then
    raise exception 'E099: a tabela embarque_registro nao existe; nada a reverter.';
  end if;

  -- Dependencia externa: outra tabela com chave estrangeira apontando para ca.
  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'embarque_registro'
     and c.conrelid <> 'public.embarque_registro'::regclass;

  if v_dep > 0 then
    raise exception 'E099: % chave(s) estrangeira(s) externa(s) dependem de embarque_registro; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_embarque_registro_preparar on public.embarque_registro;
  drop trigger if exists trg_embarque_registro_updated_at on public.embarque_registro;
  drop trigger if exists a_fill_tenant_id on public.embarque_registro;

  drop table public.embarque_registro;

  drop function if exists public.embarque_registro_preparar();

  if to_regclass('public.embarque_registro') is not null then
    v_falhas := v_falhas || array['a tabela embarque_registro sobreviveu'];
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'embarque_registro_preparar') then
    v_falhas := v_falhas || array['a funcao embarque_registro_preparar sobreviveu'];
  end if;
  -- Funcoes compartilhadas que a E099 apenas usa nao podem sair na reversao.
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'normalizar_nome_empresa') then
    v_falhas := v_falhas || array['normalizar_nome_empresa sumiu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'fill_tenant_id_from_profile') then
    v_falhas := v_falhas || array['fill_tenant_id_from_profile sumiu'];
  end if;
  if to_regclass('public.fonte_item_bruto') is null then
    v_falhas := v_falhas || array['fonte_item_bruto sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E099 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
