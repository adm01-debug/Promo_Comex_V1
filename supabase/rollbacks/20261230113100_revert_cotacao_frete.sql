begin;

-- ------------------------------------------------------------------
-- Reversao da E131 (cotacao_frete).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.cotacao_frete') is null then
    raise exception 'E131: a tabela cotacao_frete nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'cotacao_frete'
     and c.conrelid <> 'public.cotacao_frete'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E131: % chave(s) estrangeira(s) externa(s) dependem de cotacao_frete; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_cotacao_frete_updated_at on public.cotacao_frete;
  drop trigger if exists a_fill_tenant_id on public.cotacao_frete;

  drop table public.cotacao_frete;

  if to_regclass('public.cotacao_frete') is not null then
    v_falhas := v_falhas || array['a tabela cotacao_frete sobreviveu'];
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
  if to_regclass('public.local_logistico') is null then
    v_falhas := v_falhas || array['local_logistico sumiu'];
  end if;
  if to_regclass('public.incoterm') is null then
    v_falhas := v_falhas || array['incoterm sumiu'];
  end if;
  if to_regclass('public.moeda') is null then
    v_falhas := v_falhas || array['moeda sumiu'];
  end if;
  if to_regclass('public.tipo_conteiner') is null then
    v_falhas := v_falhas || array['tipo_conteiner sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E131 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
