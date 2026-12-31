begin;

-- ------------------------------------------------------------------
-- Reversao da E155 (simulacao_comparacao).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.simulacao_comparacao') is null then
    raise exception 'E155: a tabela simulacao_comparacao nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'simulacao_comparacao'
     and c.conrelid <> 'public.simulacao_comparacao'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E155: % chave(s) estrangeira(s) externa(s) dependem de simulacao_comparacao; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_simulacao_comparacao_updated_at on public.simulacao_comparacao;
  drop trigger if exists a_fill_tenant_id on public.simulacao_comparacao;

  drop table public.simulacao_comparacao;

  if to_regclass('public.simulacao_comparacao') is not null then
    v_falhas := v_falhas || array['a tabela simulacao_comparacao sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E155 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
