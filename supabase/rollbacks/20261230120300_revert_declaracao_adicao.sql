begin;

-- ------------------------------------------------------------------
-- Reversao da E139 (declaracao_adicao).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.declaracao_adicao') is null then
    raise exception 'E139: a tabela declaracao_adicao nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'declaracao_adicao'
     and c.conrelid <> 'public.declaracao_adicao'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E139: % chave(s) estrangeira(s) externa(s) dependem de declaracao_adicao; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_declaracao_adicao_updated_at on public.declaracao_adicao;
  drop trigger if exists a_fill_tenant_id on public.declaracao_adicao;

  drop table public.declaracao_adicao;

  if to_regclass('public.declaracao_adicao') is not null then
    v_falhas := v_falhas || array['a tabela declaracao_adicao sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.declaracao_importacao') is null then
    v_falhas := v_falhas || array['declaracao_importacao sumiu'];
  end if;
  if to_regclass('public.ncm') is null then
    v_falhas := v_falhas || array['ncm sumiu'];
  end if;
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior sumiu'];
  end if;
  if to_regclass('public.pais') is null then
    v_falhas := v_falhas || array['pais sumiu'];
  end if;
  if to_regclass('public.licenca') is null then
    v_falhas := v_falhas || array['licenca sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E139 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
