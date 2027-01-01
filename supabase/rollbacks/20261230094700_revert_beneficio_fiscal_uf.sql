-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.
begin;

drop table if exists public.beneficio_fiscal_uf cascade;

do $rb$
begin
  if to_regclass('public.beneficio_fiscal_uf') is not null then
    raise exception 'reversao incompleta: beneficio_fiscal_uf continua no banco';
  end if;
end
$rb$;

commit;
