-- Reversão da E267 — catálogo de leitura das plataformas chinesas.
-- Não mexe no domínio plataforma_fornecedor: o tipo já pode estar em uso por
-- outra tabela, e valor a mais em enum não quebra nada.

begin;

-- Guarda: se alguma tabela já usa o catálogo para leitura, a reversão para.
do $guarda$
declare
  v_dependente text;
begin
  select string_agg(p.proname, ', ') into v_dependente
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
   where n.nspname not in ('pg_catalog', 'information_schema')
     and p.proname not in ('comex_normalizar_termo_busca', 'busca_plataforma_antes_gravar')
     and coalesce(p.prosrc, '') ~ '(marketplace_catalogo|busca_plataforma)';

  if v_dependente is not null then
    raise exception 'Reversao recusada: estas funcoes usam o catalogo ou as buscas: %. Reverta-as antes.',
      v_dependente;
  end if;
end;
$guarda$;

drop trigger if exists busca_plataforma_passo_marcar_atualizacao on public.busca_plataforma_passo;
drop trigger if exists busca_plataforma_marcar_atualizacao on public.busca_plataforma;
drop trigger if exists busca_plataforma_antes_gravar on public.busca_plataforma;
drop trigger if exists marketplace_catalogo_marcar_atualizacao on public.marketplace_catalogo;

drop table if exists public.busca_plataforma_passo;
drop table if exists public.busca_plataforma;
drop table if exists public.marketplace_catalogo;

drop function if exists public.busca_plataforma_antes_gravar();
drop function if exists public.comex_normalizar_termo_busca(text);

-- O domínio nasceu nesta migration; sai junto (só sai quando ninguém mais usa).
drop type if exists public.plataforma_fornecedor;

do $conferencia$
begin
  if to_regclass('public.marketplace_catalogo') is not null
     or to_regclass('public.busca_plataforma') is not null
     or to_regclass('public.busca_plataforma_passo') is not null then
    raise exception 'Reversao incompleta: sobrou tabela do catalogo';
  end if;

  if to_regprocedure('public.comex_normalizar_termo_busca(text)') is not null then
    raise exception 'Reversao incompleta: sobrou a funcao de normalizacao';
  end if;

  if to_regtype('public.plataforma_fornecedor') is not null then
    raise exception 'Reversao incompleta: sobrou o dominio plataforma_fornecedor';
  end if;

  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    raise exception 'Reversao quebrou a funcao padrao de atualizacao';
  end if;
end
$conferencia$;

commit;