-- --------------------------------------------------------------------------
-- REVERSAO de E063 - parceiro.
-- Desfaz: supabase/migrations/20261230095100_parceiro.sql
-- A tabela empresa_habilitacao tambem nasce aqui (a E062 traz o dominio e as
-- politicas; ver o cabecalho da migration). Por isso este arquivo, no
-- carimbo da E063, e quem derruba as duas tabelas.
-- Ordem: quem aponta para parceiro primeiro (empresa_habilitacao), as tabelas
-- filhas por cascade, a tabela mae e por fim o dominio.
-- --------------------------------------------------------------------------

begin;

do $rev$
declare
  v_sobra text[] := '{}';
  v_dep   integer;
begin
  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname = 'parceiro'
     and c.conrelid <> 'public.parceiro'::regclass::oid
     and not exists (
       select 1 from pg_class f
        where f.oid = c.conrelid
          and f.relname = 'empresa_habilitacao'
          and f.relnamespace = n.oid
     );

  if v_dep > 0 then
    raise exception 'E063: % chave(s) estrangeira(s) externa(s) dependem de parceiro; reverta-as antes.', v_dep;
  end if;

  drop table if exists public.empresa_habilitacao cascade;
  drop table if exists public.parceiro cascade;

  drop domain if exists public.tipo_parceiro cascade;

  if to_regclass('public.parceiro') is not null then
    v_sobra := v_sobra || array['tabela parceiro'];
  end if;
  if to_regclass('public.empresa_habilitacao') is not null then
    v_sobra := v_sobra || array['tabela empresa_habilitacao'];
  end if;
  if exists (select 1 from pg_type t join pg_namespace n on n.oid = t.typnamespace
              where n.nspname = 'public' and t.typname = 'tipo_parceiro') then
    v_sobra := v_sobra || array['dominio tipo_parceiro'];
  end if;
  if cardinality(v_sobra) > 0 then
    raise exception 'E063 reverter: sobrou %', array_to_string(v_sobra, ', ');
  end if;
end;
$rev$;

commit;