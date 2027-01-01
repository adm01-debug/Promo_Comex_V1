-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.

-- Reversao idempotente da funcao de busca da NCM (E050).
begin;

drop trigger if exists trg_ncm_busca on public.ncm;
drop function if exists public.comex_ncm_busca() cascade;

do $rb$
begin
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'comex_ncm_busca') then
    raise exception 'reversao incompleta: comex_ncm_busca continua no banco';
  end if;
end
$rb$;

commit;
