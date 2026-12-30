-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.

-- Reversao idempotente da tabela `unidade_medida`.
-- Use com psql -v ON_ERROR_STOP=1. Tabela filha primeiro.
begin;

drop table if exists public.unidade_medida cascade;

do $rb$
begin
  if to_regclass('public.unidade_medida') is not null then
    raise exception 'reversao incompleta: unidade_medida continua no banco';
  end if;
end
$rb$;

commit;
