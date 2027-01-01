begin;

-- ------------------------------------------------------------------
-- Reversao da E146 (classificacao_fiscal_parecer).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.classificacao_fiscal_parecer') is null then
    raise exception 'E146: a tabela classificacao_fiscal_parecer nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'classificacao_fiscal_parecer'
     and c.conrelid <> 'public.classificacao_fiscal_parecer'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E146: % chave(s) estrangeira(s) externa(s) dependem de classificacao_fiscal_parecer; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_classificacao_fiscal_parecer_updated_at on public.classificacao_fiscal_parecer;
  drop trigger if exists a_fill_tenant_id on public.classificacao_fiscal_parecer;

  drop table public.classificacao_fiscal_parecer;

  if to_regclass('public.classificacao_fiscal_parecer') is not null then
    v_falhas := v_falhas || array['a tabela classificacao_fiscal_parecer sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.produto') is null then
    v_falhas := v_falhas || array['produto sumiu'];
  end if;
  if to_regclass('public.ncm') is null then
    v_falhas := v_falhas || array['ncm sumiu'];
  end if;
  if to_regclass('public.parceiro') is null then
    v_falhas := v_falhas || array['parceiro sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E146 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
