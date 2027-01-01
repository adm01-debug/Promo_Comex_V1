-- E178 - registrar_evento_rastreio e calcular_free_time
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261226200000_revert_rastreio_free_time.sql

begin;


create or replace function public.calcular_free_time(embarque_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $fcal$
declare
  v_e record;
  v_inicio date;
  v_fim date;
  v_dias smallint;
  v_prazo date;
  c record;
begin
  select e.* into v_e from public.embarque e where e.id = calcular_free_time.embarque_id;
  if not found then
    raise exception 'Embarque nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  v_dias := greatest(coalesce(v_e.free_time_dias, 0), 0);
  v_inicio := case coalesce(v_e.free_time_contado_de, 'descarga')
                when 'presenca_carga' then coalesce(v_e.data_presenca_carga, v_e.data_descarga, v_e.ata)
                when 'eta' then coalesce(v_e.ata, v_e.eta, v_e.eta_original)
                else coalesce(v_e.data_descarga, v_e.ata, v_e.eta)
              end;
  if v_inicio is null then
    return;
  end if;
  v_fim := case when v_e.free_time_conta_dia_base then v_inicio + v_dias else v_inicio + greatest(v_dias - 1, 0) end;
  v_prazo := v_fim;

  if v_e.free_time_fim is distinct from v_fim then
    update public.embarque set free_time_fim = v_fim, updated_at = now() where id = v_e.id;
  end if;

  for c in select * from public.conteiner k where k.embarque_id = v_e.id
             and k.data_devolucao_vazio is null
  loop
    update public.conteiner k
       set free_time_fim = coalesce(v_fim, k.free_time_fim),
           dias_excedidos = greatest(0, current_date - coalesce(v_fim, current_date)),
           updated_at = now()
     where k.id = c.id;
    if current_date > coalesce(v_prazo, current_date) and current_date - coalesce(v_prazo, current_date) > 0
       and exists (select 1 from information_schema.columns
                    where table_schema = 'public' and table_name = 'alerta') then
      insert into public.alerta (tenant_id, entidade_tipo, entidade_id, processo_id, severidade, titulo, mensagem,
        chave_dedup, status, vence_em)
      values (v_e.tenant_id, 'conteiner', c.id, v_e.processo_id, 'alto', 'Free time estourado',
        'O conteiner ' || coalesce(c.numero, c.id::text) || ' passou do free time em '
          || (current_date - coalesce(v_prazo, current_date))::text || ' dia(s).',
        'FREE_TIME:' || c.id::text, 'aberto', current_date)
      on conflict do nothing;
    end if;
  end loop;

  if v_prazo is not null then
    update public.processo_importacao p
       set free_time_fim = v_prazo, updated_at = now()
     where p.id = v_e.processo_id and p.free_time_fim is distinct from v_prazo;
  end if;
end;
$fcal$;

comment on function public.calcular_free_time(uuid) is
  'Recalcula o fim do free time do embarque e de cada conteiner, abrindo alerta de estouro.';

create or replace function public.registrar_evento_rastreio(
  embarque_id uuid, codigo text, ocorrido_em timestamptz, dados jsonb default '{}'::jsonb)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $fev$
declare
  v_e record;
  v_d jsonb := coalesce(dados, '{}'::jsonb);
  v_hash text;
  v_id uuid;
  v_mudou boolean := false;
  v_marco text;
begin
  select e.* into v_e from public.embarque e where e.id = registrar_evento_rastreio.embarque_id for update;
  if not found then
    raise exception 'Embarque nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if nullif(btrim(codigo), '') is null then
    raise exception 'Informe o codigo do evento.' using errcode = 'P0001', detail = 'CX001';
  end if;

  v_hash := md5(lower(btrim(codigo)) || '|' || coalesce(ocorrido_em::text, '') || '|'
                || coalesce(v_d->>'local', '') || '|' || coalesce(v_d->>'id_externo', ''));

  select r.id into v_id from public.rastreio_evento r
   where r.embarque_id = v_e.id and r.hash_evento = v_hash limit 1;
  if v_id is not null then
    return v_id;
  end if;

  insert into public.rastreio_evento (tenant_id, embarque_id, conteiner_id, codigo, descricao_original,
    local_bruto, navio, viagem, ocorrido_em, e_previsao, fonte_id, id_externo, hash_evento, digitado_por,
    recebido_em)
  values (v_e.tenant_id, v_e.id, nullif(v_d->>'conteiner_id', '')::uuid, upper(btrim(codigo)),
    v_d->>'descricao', v_d->>'local', v_d->>'navio', v_d->>'viagem',
    coalesce(ocorrido_em, now()), coalesce((v_d->>'e_previsao')::boolean, false),
    nullif(v_d->>'fonte_id', '')::uuid, v_d->>'id_externo', v_hash, auth.uid(), now())
  returning id into v_id;

  if v_e.rastreio_ultima_mudanca is null or ocorrido_em > v_e.rastreio_ultima_mudanca then
    v_mudou := true;
    update public.embarque
       set rastreio_ultima_mudanca = ocorrido_em, rastreio_ultima_consulta = now(),
           rastreio_situacao = upper(btrim(codigo)), updated_at = now()
     where id = v_e.id;
  end if;

  -- datas e marcos a partir do codigo do evento
  v_marco := case upper(btrim(codigo))
               when 'ETD' then 'embarque'
               when 'ATD' then 'embarque'
               when 'ETA' then 'chegada'
               when 'ATA' then 'chegada'
               when 'DESCARGA' then 'descarga'
               when 'PRESENCA_CARGA' then 'presenca_carga'
               when 'DEVOLUCAO_VAZIO' then 'vazio_devolvido'
               else null end;

  if not coalesce((v_d->>'e_previsao')::boolean, false) then
    if upper(btrim(codigo)) = 'ATD' then
      update public.embarque set atd = ocorrido_em::date, updated_at = now() where id = v_e.id;
    elsif upper(btrim(codigo)) = 'ETA' then
      update public.embarque set eta = ocorrido_em::date, updated_at = now() where id = v_e.id;
    elsif upper(btrim(codigo)) = 'ATA' then
      update public.embarque set ata = ocorrido_em::date, updated_at = now() where id = v_e.id;
    elsif upper(btrim(codigo)) = 'DESCARGA' then
      update public.embarque set data_descarga = ocorrido_em::date, updated_at = now() where id = v_e.id;
    elsif upper(btrim(codigo)) = 'PRESENCA_CARGA' then
      update public.embarque set data_presenca_carga = ocorrido_em::date, updated_at = now() where id = v_e.id;
    end if;
  end if;

  if v_marco is not null and not coalesce((v_d->>'e_previsao')::boolean, false)
     and v_e.processo_id is not null then
    begin
      perform public.registrar_marco(v_e.processo_id, v_marco, ocorrido_em, 'rastreio');
    exception when others then
      null;
    end;
  end if;

  perform public.calcular_free_time(v_e.id);
  if v_mudou then
    perform public.registrar_atividade('embarque', v_e.id, 'rastreio', 'Rastreio: ' || upper(btrim(codigo)),
      jsonb_build_object('ocorrido_em', ocorrido_em, 'local', v_d->>'local'));
  end if;
  return v_id;
end;
$fev$;

comment on function public.registrar_evento_rastreio(uuid, text, timestamptz, jsonb) is
  'Grava evento de rastreio idempotente (hash), atualiza datas, marcos e free time.';

revoke all on function public.calcular_free_time(uuid) from public, anon;
revoke all on function public.registrar_evento_rastreio(uuid, text, timestamptz, jsonb) from public, anon;
grant execute on function public.calcular_free_time(uuid) to authenticated, service_role;
grant execute on function public.registrar_evento_rastreio(uuid, text, timestamptz, jsonb) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.calcular_free_time(uuid)') is null then
    v_falhas := v_falhas || array['calcular_free_time ausente'];
  end if;
  if to_regprocedure('public.registrar_evento_rastreio(uuid,text,timestamptz,jsonb)') is null then
    v_falhas := v_falhas || array['registrar_evento_rastreio ausente'];
  end if;
  if to_regprocedure('public.registrar_evento_rastreio(uuid,text,timestamptz,jsonb)') is not null then
    v_anon := has_function_privilege('anon', 'public.registrar_evento_rastreio(uuid,text,timestamptz,jsonb)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa registrar_evento_rastreio'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E178 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '178');
