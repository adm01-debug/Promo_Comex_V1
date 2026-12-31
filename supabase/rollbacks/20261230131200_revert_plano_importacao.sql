begin;

-- ------------------------------------------------------------------
-- Reversao da E158 (plano_importacao).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.plano_importacao') is null then
    raise exception 'E158: a tabela plano_importacao nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'plano_importacao'
     and c.conrelid <> 'public.plano_importacao'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E158: % chave(s) estrangeira(s) externa(s) dependem de plano_importacao; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_plano_importacao_updated_at on public.plano_importacao;
  drop trigger if exists a_fill_tenant_id on public.plano_importacao;

  drop table public.plano_importacao;

  if to_regclass('public.plano_importacao') is not null then
    v_falhas := v_falhas || array['a tabela plano_importacao sobreviveu'];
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
  if cardinality(v_falhas) > 0 then
    raise exception 'E158 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
