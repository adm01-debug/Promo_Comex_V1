begin;

-- ------------------------------------------------------------------
-- Reversao da E166 (assistente_consulta).
-- ------------------------------------------------------------------
do $rb$
declare
  v_falhas text[] := '{}';
  v_dep integer;
begin
  if to_regclass('public.assistente_consulta') is null then
    raise exception 'E166: a tabela assistente_consulta nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'assistente_consulta'
     and c.conrelid <> 'public.assistente_consulta'::regclass::oid;

  if v_dep > 0 then
    raise exception 'E166: % chave(s) estrangeira(s) externa(s) dependem de assistente_consulta; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists a_fill_tenant_id on public.assistente_consulta;
  drop trigger if exists trg_assistente_consulta_updated_at on public.assistente_consulta;
  drop trigger if exists trg_assistente_consulta_busca on public.assistente_consulta;
  drop trigger if exists trg_assistente_consulta_codigo on public.assistente_consulta;
  drop trigger if exists trg_assistente_consulta_atividade on public.assistente_consulta;

  drop table public.assistente_consulta;

  if to_regclass('public.assistente_consulta') is not null then
    v_falhas := v_falhas || array['a tabela assistente_consulta sobreviveu'];
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    v_falhas := v_falhas || array['comex_marcar_atualizacao sumiu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E166 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
