-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.
begin;

drop table if exists public.parametro_fiscal cascade;

do $rb$
begin
  if to_regclass('public.parametro_fiscal') is not null then
    raise exception 'reversao incompleta: parametro_fiscal continua no banco';
  end if;
end
$rb$;

commit;
