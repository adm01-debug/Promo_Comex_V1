begin;

-- Reversão da E098. Recusa se alguma tabela apontar para os apelidos.
do $guarda$
declare v_falhas text[] := '{}';
begin
  if exists (
    select 1 from pg_constraint c
      join pg_class alvo on alvo.oid = c.confrelid
      join pg_class origem on origem.oid = c.conrelid
     where alvo.relname in ('importador_alias', 'fornecedor_alias')
       and origem.relname not in ('importador_alias', 'fornecedor_alias')) then
    v_falhas := v_falhas || 'outra tabela depende dos apelidos';
  end if;
  if array_length(v_falhas, 1) > 0 then
    raise exception 'E098: reversao recusada: %', array_to_string(v_falhas, '; ');
  end if;
end
$guarda$;

drop table if exists public.fornecedor_alias;
drop table if exists public.importador_alias;
drop function if exists public.preencher_nome_normalizado();

do $conferencia$
begin
  if to_regclass('public.importador_alias') is not null
     or to_regclass('public.fornecedor_alias') is not null then
    raise exception 'E098: tabela de apelido sobrou';
  end if;
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'preencher_nome_normalizado') then
    raise exception 'E098: funcao preencher_nome_normalizado sobrou';
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'normalizar_nome_empresa') then
    raise exception 'E098: a E097 (normalizar_nome_empresa) sumiu';
  end if;
  if not exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
                  where n.nspname = 'public' and p.proname = 'comex_marcar_atualizacao') then
    raise exception 'E098: comex_marcar_atualizacao sumiu';
  end if;
  raise notice 'E098: reversao conferida';
end
$conferencia$;

commit;
