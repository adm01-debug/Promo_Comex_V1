-- ------------------------------------------------------------------
-- Reversao da E102 (fornecedor_classe_evidencia).
-- Desfaz tudo o que a migration 20261229220000_fornecedor_classe_evidencia.sql criou.
-- ------------------------------------------------------------------
begin;

do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.fornecedor_classe_evidencia') is null then
    raise exception 'E102: a tabela fornecedor_classe_evidencia nao existe; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'fornecedor_classe_evidencia'
     and c.conrelid <> 'public.fornecedor_classe_evidencia'::regclass;

  if v_dep > 0 then
    raise exception 'E102: % chave(s) estrangeira(s) externa(s) dependem de fornecedor_classe_evidencia; reverta-as antes.', v_dep;
  end if;

  drop trigger if exists trg_fornecedor_classe_evidencia_protecao on public.fornecedor_classe_evidencia;
  drop trigger if exists trg_fornecedor_classe_evidencia_updated_at on public.fornecedor_classe_evidencia;
  drop trigger if exists trg_fornecedor_classe_evidencia_autor on public.fornecedor_classe_evidencia;
  drop trigger if exists a_fill_tenant_id on public.fornecedor_classe_evidencia;

  drop table public.fornecedor_classe_evidencia;
  drop function if exists public.fornecedor_classe_evidencia_proteger();
  drop function if exists public.fornecedor_classe_evidencia_definir_autor();

  if to_regclass('public.fornecedor_classe_evidencia') is not null then
    v_falhas := v_falhas || array['a tabela fornecedor_classe_evidencia sobreviveu'];
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public'
                and p.proname in ('fornecedor_classe_evidencia_proteger',
                                  'fornecedor_classe_evidencia_definir_autor')) then
    v_falhas := v_falhas || array['uma funcao de gatilho de fornecedor_classe_evidencia sobreviveu'];
  end if;
  -- O que a E102 apenas usa nao pode sair na reversao.
  if to_regclass('public.fornecedor_exterior') is null then
    v_falhas := v_falhas || array['fornecedor_exterior (E071) sumiu'];
  end if;
  if to_regclass('public.anexo') is null then
    v_falhas := v_falhas || array['anexo (E035) sumiu'];
  end if;
  if to_regclass('public.fonte_dados') is null then
    v_falhas := v_falhas || array['fonte_dados sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E102 rollback: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
