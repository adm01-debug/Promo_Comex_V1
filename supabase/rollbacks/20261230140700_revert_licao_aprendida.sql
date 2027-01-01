begin;

-- ------------------------------------------------------------------
-- Reversao da E165 (licao_aprendida).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.licao_aprendida') is null then
    raise exception 'E165: a tabela licao_aprendida nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'licao_aprendida'
     and c.conrelid <> 'public.licao_aprendida'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E165: % chave(s) estrangeira(s) externa(s) dependem de licao_aprendida; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.licao_aprendida;
  drop trigger if exists trg_licao_aprendida_updated_at on public.licao_aprendida;
  drop trigger if exists trg_licao_aprendida_busca on public.licao_aprendida;
  drop trigger if exists trg_licao_aprendida_codigo on public.licao_aprendida;
  drop trigger if exists trg_licao_aprendida_atividade on public.licao_aprendida;

  drop table public.licao_aprendida;

  if to_regclass('public.licao_aprendida') is not null then
    v_falhas := v_falhas || array['a tabela licao_aprendida sobreviveu'];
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
  if to_regclass('public.ocorrencia') is null then
    v_falhas := v_falhas || array['ocorrencia sumiu'];
  end if;
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior sumiu'];
  end if;
  if to_regclass('public.kanban_etapa_item_modelo') is null then
    v_falhas := v_falhas || array['kanban_etapa_item_modelo sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E165 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
