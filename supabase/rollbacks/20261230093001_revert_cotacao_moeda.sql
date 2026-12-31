-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.

-- Reversao idempotente da tabela `cotacao_moeda`.
-- Use com psql -v ON_ERROR_STOP=1. Tabela filha primeiro.
begin;

drop table if exists public.cotacao_moeda cascade;

do $rb$
begin
  if to_regclass('public.cotacao_moeda') is not null then
    raise exception 'reversao incompleta: cotacao_moeda continua no banco';
  end if;
end
$rb$;

commit;
