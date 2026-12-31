-- Reversão da E071 — remove fornecedor_exterior, suas funções de gatilho e os índices.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and k.confrelid = 'public.fornecedor_exterior'::regclass
     and k.conrelid <> 'public.fornecedor_exterior'::regclass;

  if v_dep is not null then
    raise exception 'fornecedor_exterior ainda é referenciada por: %', v_dep;
  end if;
end
$guarda$;

-- As tabelas que apontam para elas nascem em migracao posterior; a volta
-- por fase as remove antes (as proprias reversoes sao guardadas). Aqui so
-- se pergunta se ainda existem chaves externas de verdade -- o que sobra
-- numa volta completa e o que nasceu DEPOIS desta fase, e isso a guarda
-- denuncia em vez de derrubar em silencio.
do $dependentes$
declare
  v_dep text;
begin
  select string_agg(format('%%s.%%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and n.nspname = 'public'
     and k.confrelid in (select oid from pg_class
                         where oid in (to_regclass('public.monitoramento'),
                                       to_regclass('public.monitoramento_achado')))
     and k.conrelid not in (select oid from pg_class
                            where oid in (to_regclass('public.monitoramento'),
                                          to_regclass('public.monitoramento_achado')));
  if v_dep is not null then
    raise exception 'monitoramento ainda e referenciado por: %%', v_dep;
  end if;
end
$dependentes$;

drop trigger if exists trg_fornecedor_exterior_espelho on public.fornecedor_exterior;
drop trigger if exists trg_fornecedor_exterior_busca on public.fornecedor_exterior;
drop trigger if exists trg_fornecedor_exterior_updated_at on public.fornecedor_exterior;
drop trigger if exists a_fill_tenant_id on public.fornecedor_exterior;

drop table if exists public.fornecedor_exterior;

drop function if exists public.fornecedor_exterior_proteger_espelho();
drop function if exists public.fornecedor_exterior_atualizar_busca();

do $conferencia$
begin
  if to_regclass('public.fornecedor_exterior') is not null then
    raise exception 'fornecedor_exterior não foi removida';
  end if;

  if exists (select 1 from pg_proc where proname in
               ('fornecedor_exterior_proteger_espelho', 'fornecedor_exterior_atualizar_busca')) then
    raise exception 'as funções de gatilho ficaram órfãs';
  end if;

  if not exists (select 1 from pg_proc where proname = 'comex_marcar_atualizacao')
     or not exists (select 1 from pg_proc where proname = 'fill_tenant_id_from_profile') then
    raise exception 'uma função padrão sumiu junto';
  end if;
end
$conferencia$;

commit;