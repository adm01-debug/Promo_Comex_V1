-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.
begin;

drop table if exists public.medida_defesa_comercial cascade;

do $rb$
begin
  if to_regclass('public.medida_defesa_comercial') is not null then
    raise exception 'reversao incompleta: medida_defesa_comercial continua no banco';
  end if;
end
$rb$;

commit;
