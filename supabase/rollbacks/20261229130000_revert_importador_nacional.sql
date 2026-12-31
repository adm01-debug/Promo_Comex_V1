-- Reversão da E095 — remove a tabela importador_nacional e sua declaração de chave mestra.
begin;

do $guarda$
declare
  v_dep text;
begin
  select string_agg(format('%s.%s', n.nspname, c.relname), ', ') into v_dep
    from pg_constraint k
    join pg_class c on c.oid = k.conrelid
    join pg_namespace n on n.oid = c.relnamespace
   where k.contype = 'f' and k.confrelid = 'public.importador_nacional'::regclass
     and k.conrelid <> 'public.importador_nacional'::regclass;

  if v_dep is not null then
    raise exception 'importador_nacional ainda é referenciada por: %', v_dep;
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

drop trigger if exists trg_importador_nacional_updated_at on public.importador_nacional;
-- A tabela do modelo de chaves nasce depois (E024); numa volta completa ela
-- ja saiu, e o filtro simplesmente nao encontra nada.
do $alvo$
begin
  if to_regclass('public.chave_mestra_alvo') is not null then
    delete from public.chave_mestra_alvo where tabela = 'public.importador_nacional';
  end if;
end
$alvo$;
drop table if exists public.importador_nacional;

do $conferencia$
begin
  if to_regclass('public.importador_nacional') is not null then
    raise exception 'importador_nacional não foi removida';
  end if;

  if exists (select 1 from public.chave_mestra_alvo where tabela = 'public.importador_nacional') then
    raise exception 'a declaração de chave mestra ficou órfã';
  end if;

  if not exists (select 1 from pg_proc where proname = 'comex_marcar_atualizacao') then
    raise exception 'a função comex_marcar_atualizacao sumiu junto';
  end if;
end
$conferencia$;

commit;