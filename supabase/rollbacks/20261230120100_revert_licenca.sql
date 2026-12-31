begin;

-- ------------------------------------------------------------------
-- Reversao da E137 (licenca).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.licenca') is null then
    raise exception 'E137: a tabela licenca nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'licenca'
     and c.conrelid <> 'public.licenca'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E137: % chave(s) estrangeira(s) externa(s) dependem de licenca; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_licenca_updated_at on public.licenca;
  drop trigger if exists a_fill_tenant_id on public.licenca;

  drop table public.licenca;

  if to_regclass('public.licenca') is not null then
    v_falhas := v_falhas || array['a tabela licenca sobreviveu'];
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
  if to_regclass('public.processo_item') is null then
    v_falhas := v_falhas || array['processo_item sumiu'];
  end if;
  if to_regclass('public.ncm_exigencia') is null then
    v_falhas := v_falhas || array['ncm_exigencia sumiu'];
  end if;
  if to_regclass('public.orgao_anuente') is null then
    v_falhas := v_falhas || array['orgao_anuente sumiu'];
  end if;
  if to_regclass('public.parceiro') is null then
    v_falhas := v_falhas || array['parceiro sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E137 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
