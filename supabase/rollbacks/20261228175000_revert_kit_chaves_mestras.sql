-- Reversao de 20261228175000_kit_chaves_mestras.sql (E024).
--
-- Ordem inversa da criacao, medida no catalogo:
--   view -> funcoes -> tabelas.
-- A view depende da funcao `chaves_sem_dono()`, e `chave_mestra_alvo` tem FK
-- para `chave_mestra_registro`: por isso a view e as funcoes saem antes das
-- tabelas, e a tabela que referencia sai antes da referenciada.
--
-- Se alguma tabela do Comex ja tiver sido declarada em `chave_mestra_alvo` e as
-- colunas de chave ja existirem, este arquivo NAO as remove: coluna de chave com
-- dado e assunto de migracao de dado, nao de rollback. Ele para com aviso.

begin;

do $revert$
declare
  v_alvos integer;
begin
  if to_regclass('public.chave_mestra_alvo') is not null then
    execute 'select count(*) from public.chave_mestra_alvo' into v_alvos;
    if v_alvos > 0 then
      raise notice 'E024: % tabela(s) declarada(s) em chave_mestra_alvo; colunas de chave nao sao removidas.', v_alvos;
    end if;
  end if;
end $revert$;

-- 1. View
drop view if exists public.vw_chaves_sem_dono;

-- 2. Funcoes
drop function if exists public.chaves_sem_dono();
drop function if exists public.chaves_mestras_aplicar();

-- 3. Tabelas (alvo referencia registro)
drop table if exists public.chave_mestra_alvo;
drop table if exists public.chave_mestra_registro;

-- 4. Prova: nao sobrou nada
do $prova$
declare
  v_sobra text[] := '{}';
  v_rel   text;
begin
  foreach v_rel in array array['chave_mestra_registro', 'chave_mestra_alvo', 'vw_chaves_sem_dono'] loop
    if to_regclass('public.' || v_rel) is not null then
      v_sobra := v_sobra || v_rel;
    end if;
  end loop;
  if to_regprocedure('public.chaves_mestras_aplicar()') is not null
     or to_regprocedure('public.chaves_sem_dono()') is not null then
    v_sobra := v_sobra || 'funcoes';
  end if;
  if array_length(v_sobra, 1) > 0 then
    raise exception 'reversao E024 incompleta: %', array_to_string(v_sobra, ', ');
  end if;
end $prova$;

commit;
