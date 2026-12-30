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
     and k.conrelid <> 'public.importador_nacional'::regclass::oid;

  if v_dep is not null then
    raise exception 'importador_nacional ainda é referenciada por: %', v_dep;
  end if;
end
$guarda$;

drop trigger if exists trg_importador_nacional_updated_at on public.importador_nacional;
-- chave_mestra_alvo pode ja ter sido revertida (E020 roda depois da E095 na
-- ordem inversa); a limpeza so acontece se a tabela ainda existir.
do $limpa$
begin
  if to_regclass('public.chave_mestra_alvo') is not null then
    delete from public.chave_mestra_alvo where tabela = 'public.importador_nacional';
  end if;
end;
$limpa$;
drop table if exists public.importador_nacional;

do $conferencia$
declare
  v_orfao bigint := 0;
begin
  if to_regclass('public.importador_nacional') is not null then
    raise exception 'importador_nacional nao foi removida';
  end if;

  -- consulta dinamica: o planejador resolveria a subconsulta mesmo com a
  -- tabela ausente se ela estivesse escrita literalmente aqui.
  if to_regclass('public.chave_mestra_alvo') is not null then
    execute 'select count(*) from public.chave_mestra_alvo where tabela = $1'
      into v_orfao using 'public.importador_nacional';
    if v_orfao > 0 then
      raise exception 'a declaracao de chave mestra ficou orfa';
    end if;
  end if;

  if not exists (select 1 from pg_proc where proname = 'comex_marcar_atualizacao') then
    raise exception 'a funcao comex_marcar_atualizacao sumiu junto';
  end if;
end
$conferencia$;

commit;
