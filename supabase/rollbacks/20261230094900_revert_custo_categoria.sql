-- Reversao idempotente da F03. So rodar em banco local ou de teste, nunca em producao.
-- Tabela filha antes da mae; a carga de referencia volta na reaplicacao.
begin;

drop table if exists public.custo_categoria cascade;

do $rb$
begin
  if to_regclass('public.custo_categoria') is not null then
    raise exception 'reversao incompleta: custo_categoria continua no banco';
  end if;
end
$rb$;

commit;
