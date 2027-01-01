-- --------------------------------------------------------------------------
-- REVERSAO de E062 - Habilitacao da empresa por tipo (parte de dominio).
-- Desfaz: supabase/migrations/20261230095000_habilitacao_empresa.sql
-- A tabela empresa_habilitacao nasce na E063 (20261230095100_parceiro.sql),
-- porque a chave para parceiro entra junto com o destino; por isso este
-- arquivo, no carimbo da E062, nao derruba a tabela e sim o dominio e a chave.
-- Ordem: chave para parceiro, depois o dominio.
-- --------------------------------------------------------------------------

begin;

alter table if exists public.empresa_habilitacao
  drop constraint if exists fk_empresa_habilitacao_parceiro;

drop domain if exists public.tipo_habilitacao cascade;

do $rev$
declare
  v_sobra text[] := '{}';
begin
  if exists (select 1 from pg_constraint
              where conname = 'fk_empresa_habilitacao_parceiro'
                and conrelid = 'public.empresa_habilitacao'::regclass) then
    v_sobra := v_sobra || array['chave empresa_habilitacao -> parceiro'];
  end if;
  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname = 'tipo_habilitacao') then
    v_sobra := v_sobra || array['dominio tipo_habilitacao'];
  end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E062 reverter (dominio): sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;