begin;

-- ------------------------------------------------------------------
-- Reversao da E037 (etiqueta, visao_salva e preferencia_usuario).
-- Desfaz tudo o que a migration 20261230092000_etiqueta_visao_preferencia.sql criou.
-- ------------------------------------------------------------------
do $funcoes$
declare
  r record;
begin
  for r in
    select tg.tgname, c.relname
      from pg_trigger tg
      join pg_class c on c.oid = tg.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
      join pg_proc p on p.oid = tg.tgfoid
     where n.nspname = 'public'
       and not tg.tgisinternal
       and p.proname in ('etiqueta_vinculo_conferir_empresa', 'visao_salva_unica_padrao')
  loop
    execute format('drop trigger if exists %I on public.%I', r.tgname, r.relname);
  end loop;
  for r in select unnest(array['etiqueta_vinculo_conferir_empresa', 'visao_salva_unica_padrao']) as nome
  loop
    execute format('drop function if exists public.%I() cascade', r.nome);
  end loop;
end;
$funcoes$;

do $rb$
declare
  v_falhas text[] := '{}';
  v_dep    integer;
begin
  if to_regclass('public.etiqueta') is null
     and to_regclass('public.visao_salva') is null
     and to_regclass('public.preferencia_usuario') is null then
    raise exception 'E037: as tabelas da E037 nao existem; nada a reverter.';
  end if;

  select count(*) into v_dep
    from pg_constraint c
    join pg_class r on r.oid = c.confrelid
    join pg_namespace n on n.oid = r.relnamespace
   where c.contype = 'f'
     and n.nspname = 'public'
     and r.relname in ('etiqueta', 'etiqueta_vinculo', 'visao_salva', 'preferencia_usuario')
     and r.relname not in ('etiqueta', 'etiqueta_vinculo', 'visao_salva', 'preferencia_usuario');

  if v_dep > 0 then
    raise exception 'E037: % chave(s) estrangeira(s) externa(s) dependem das tabelas da E037; reverta-as antes.', v_dep;
  end if;

  drop function if exists public.preferencia_do_usuario(text, jsonb);
  drop table if exists public.etiqueta_vinculo;
  drop table if exists public.etiqueta;
  drop table if exists public.visao_salva;
  drop table if exists public.preferencia_usuario;

  if to_regclass('public.etiqueta') is not null then
    v_falhas := v_falhas || array['a tabela etiqueta sobreviveu'];
  end if;
  if to_regclass('public.etiqueta_vinculo') is not null then
    v_falhas := v_falhas || array['a tabela etiqueta_vinculo sobreviveu'];
  end if;
  if to_regclass('public.visao_salva') is not null then
    v_falhas := v_falhas || array['a tabela visao_salva sobreviveu'];
  end if;
  if to_regclass('public.preferencia_usuario') is not null then
    v_falhas := v_falhas || array['a tabela preferencia_usuario sobreviveu'];
  end if;
  if to_regclass('public.tenants') is null then
    v_falhas := v_falhas || array['tenants sumiu'];
  end if;
  if to_regclass('public.configuracao_sistema') is null then
    v_falhas := v_falhas || array['configuracao_sistema (E033) sumiu'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E037 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
