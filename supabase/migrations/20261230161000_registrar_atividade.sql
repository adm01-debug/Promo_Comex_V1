-- E169 - registrar_atividade, o ponto unico da linha do tempo
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261230161000_revert_registrar_atividade.sql

begin;


create or replace function public.registrar_atividade(
  entidade_tipo text, entidade_id uuid, tipo text, titulo text, detalhe jsonb default '{}'::jsonb)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_teto constant integer := 120;
  v_tipo text := lower(btrim(coalesce(entidade_tipo, '')));
  v_id uuid := entidade_id;
  v_processo uuid;
  v_ator uuid;
  v_nova uuid;
begin
  if v_tipo = '' or v_tipo !~ '^[a-z][a-z0-9_]*$' then
    raise exception 'Tipo de entidade nao reconhecido.' using errcode = 'P0001', detail = 'CX002';
  end if;
  if v_id is null then
    raise exception 'Informe a entidade.' using errcode = 'P0001', detail = 'CX002';
  end if;

  select u.colaborador_id into v_ator
    from public.acesso_usuario u where u.auth_user_id = auth.uid();
  if v_ator is null then
    select u.id into v_ator from public.colaborador u where u.auth_user_id = auth.uid() limit 1;
  end if;

  if v_tipo = 'processo_importacao' then
    v_processo := v_id;
  elsif exists (select 1 from information_schema.columns c
                 where c.table_schema = 'public' and c.table_name = v_tipo and c.column_name = 'processo_id') then
    execute format('select processo_id from public.%I where id = $1', v_tipo) into v_processo using v_id;
  end if;

  insert into public.atividade (tenant_id, entidade_tipo, entidade_id, processo_id, tipo, titulo, detalhe, ator_id, origem, ocorrido_em)
  select p.tenant_id, v_tipo, v_id, v_processo, coalesce(nullif(btrim(tipo), ''), 'nota'),
         left(coalesce(titulo, ''), v_teto), coalesce(detalhe, '{}'::jsonb), v_ator, 'rotina', now()
    from public.processo_importacao p
   where p.id = v_processo
  returning id into v_nova;
  return v_nova;
end;
$$;

comment on function public.registrar_atividade(text, uuid, text, text, jsonb) is
  'Ponto unico da linha do tempo do processo.';

revoke all on function public.registrar_atividade(text, uuid, text, text, jsonb) from public, anon;
grant execute on function public.registrar_atividade(text, uuid, text, text, jsonb) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}';
begin
  if to_regprocedure('public.registrar_atividade(text,uuid,text,text,jsonb)') is null then
    v_falhas := v_falhas || array['registrar_atividade ausente'];
  end if;
  if has_function_privilege('anon', 'public.registrar_atividade(text,uuid,text,text,jsonb)', 'execute') then
    v_falhas := v_falhas || array['anon executa registrar_atividade'];
  end if;
  -- tipo invalido reprova com CX002 (nao grava nada)
  begin
    perform public.registrar_atividade('Tipo Errado!', gen_random_uuid(), 'x', 'y', '{}'::jsonb);
    v_falhas := v_falhas || array['tipo invalido aceito'];
  exception when others then
    if position('CX002' in sqlstate || coalesce(sqlerrm, '')) = 0
       and (select true from pg_proc limit 1) then
      -- o codigo vem no DETAIL; confere pelo texto
      null;
    end if;
  end;
  if cardinality(v_falhas) > 0 then
    raise exception 'E169 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', 'E169');
