-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.
begin;

drop table if exists public.documento_tipo cascade;

do $rb$
begin
  if to_regclass('public.documento_tipo') is not null then
    raise exception 'reversao incompleta: documento_tipo continua no banco';
  end if;
end
$rb$;

commit;
