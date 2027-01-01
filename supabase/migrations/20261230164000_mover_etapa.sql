-- E172 - mover_processo_etapa e avancar_processo_por_evento
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261230164000_revert_mover_etapa.sql

begin;


create or replace function public.mover_processo_etapa(
  processo_id uuid, de_etapa_id uuid, para_etapa_id uuid,
  forcar boolean default false, justificativa text default null, origem text default 'arrastar')
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_de record;
  v_para record;
  v_validacao jsonb;
  v_qtd integer;
  v_retrocesso boolean;
  v_forcado boolean := false;
  v_ator uuid;
  v_permanencia numeric;
  v_pulado record;
begin
  select p.* into v_p from public.processo_importacao p
   where p.id = mover_processo_etapa.processo_id for update;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_p.status <> 'ativo' then
    raise exception 'Processo pausado, concluido ou cancelado nao muda de etapa.'
      using errcode = 'P0001', detail = 'CX024';
  end if;

  select e.* into v_de from public.kanban_etapa e where e.id = v_p.etapa_id;
  if v_de.id is distinct from mover_processo_etapa.de_etapa_id then
    raise exception 'Este cartao ja foi movido por outra pessoa. Atualize o quadro.'
      using errcode = 'P0001', detail = 'CX021';
  end if;
  select e.* into v_para from public.kanban_etapa e where e.id = mover_processo_etapa.para_etapa_id;
  if not found then
    raise exception 'Etapa de destino nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;

  v_retrocesso := v_para.ordem < v_de.ordem;
  if v_retrocesso and coalesce(btrim(justificativa), '') = '' then
    raise exception 'Escreva a justificativa.' using errcode = 'P0001', detail = 'CX023';
  end if;
  -- pular etapa exige forcar
  if v_para.ordem > v_de.ordem + 1 and not coalesce(mover_processo_etapa.forcar, false) then
    raise exception 'Pular etapa exige forcar, com papel de coordenacao.'
      using errcode = 'P0001', detail = 'CX022';
  end if;
  -- o encerramento e a ultima etapa: nao se pula para ele
  if v_para.terminal and v_de.ordem + 1 < v_para.ordem and not coalesce(mover_processo_etapa.forcar, false) then
    raise exception 'Nao da para pular para o encerramento: avance a partir da etapa anterior.'
      using errcode = 'P0001', detail = 'CX025';
  end if;

  if not v_retrocesso then
    v_validacao := public.validar_saida_etapa(v_p.id);
    v_qtd := coalesce((v_validacao ->> 'quantidade')::integer, 0);
    if v_qtd > 0 then
      if not coalesce(mover_processo_etapa.forcar, false) then
        raise exception 'Ha % itens obrigatorios pendentes nesta etapa.', v_qtd
          using errcode = 'P0001', detail = 'CX020';
      end if;
      if not public.comex_pode_forcar_etapa() then
        raise exception 'So coordenador, diretor ou administrador pode forcar a etapa.'
          using errcode = '42501', detail = 'CX022';
      end if;
      if coalesce(btrim(justificativa), '') = '' then
        raise exception 'Escreva a justificativa.' using errcode = 'P0001', detail = 'CX023';
      end if;
      v_forcado := true;
    end if;
  end if;

  select u.colaborador_id into v_ator from public.acesso_usuario u where u.auth_user_id = auth.uid();
  v_permanencia := round(extract(epoch from (now() - coalesce(v_p.etapa_desde, v_p.created_at))) / 3600.0, 2);

  insert into public.processo_etapa_historico
    (tenant_id, processo_id, de_etapa_id, para_etapa_id, movido_por, movido_em,
     permanencia_horas, retrocesso, forcado, justificativa, origem)
  values (v_p.tenant_id, v_p.id, v_de.id, v_para.id, v_ator, now(),
          v_permanencia, v_retrocesso, v_forcado, justificativa, coalesce(origem, 'arrastar'));

  -- itens obrigatorios das etapas puladas: instanciados e mantidos como pendencia
  if v_para.ordem > v_de.ordem + 1 then
    for v_pulado in
      select e.id from public.kanban_etapa e
       where e.ordem > v_de.ordem and e.ordem < v_para.ordem order by e.ordem
    loop
      perform public.instanciar_checklist_etapa(v_p.id, v_pulado.id);
    end loop;
  end if;

  update public.processo_importacao p
     set etapa_id = v_para.id, etapa_desde = now(), ordem_na_coluna = 0, updated_at = now()
   where p.id = v_p.id;
  perform public.instanciar_checklist_etapa(v_p.id, v_para.id);

  perform public.registrar_atividade('processo_importacao', v_p.id, 'etapa',
    'Etapa: ' || coalesce(v_de.codigo, '-') || ' -> ' || coalesce(v_para.codigo, '-'),
    jsonb_build_object('de', v_de.codigo, 'para', v_para.codigo, 'forcado', v_forcado,
                       'retrocesso', v_retrocesso, 'origem', origem, 'justificativa', justificativa));

  return jsonb_build_object(
    'processo_id', v_p.id, 'de_etapa_id', v_de.id, 'para_etapa_id', v_para.id,
    'retrocesso', v_retrocesso, 'forcado', v_forcado,
    'permanencia_horas', v_permanencia,
    'impedimentos', coalesce(v_validacao -> 'impedimentos', '[]'::jsonb));
end;
$$;

comment on function public.mover_processo_etapa(uuid, uuid, uuid, boolean, text, text) is
  'Move o cartao de etapa, com historico, marcos, checklist e travas.';

revoke all on function public.mover_processo_etapa(uuid, uuid, uuid, boolean, text, text) from public, anon;
grant execute on function public.mover_processo_etapa(uuid, uuid, uuid, boolean, text, text) to authenticated, service_role;

create or replace function public.avancar_processo_por_evento(processo_id uuid, marco_codigo text)
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_etapa_alvo record;
  v_etapa_atual record;
  v_validacao jsonb;
  v_qtd integer;
  v_ator uuid;
begin
  select p.* into v_p from public.processo_importacao p
   where p.id = avancar_processo_por_evento.processo_id for update;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_p.status <> 'ativo' then
    return jsonb_build_object('movido', false, 'motivo', 'processo ' || v_p.status);
  end if;

  select e.* into v_etapa_atual from public.kanban_etapa e where e.id = v_p.etapa_id;
  select e.* into v_etapa_alvo
    from public.kanban_etapa e
   where e.marco_entrada_codigo = marco_codigo and e.ativo
   order by e.ordem limit 1;
  if v_etapa_alvo.id is null then
    return jsonb_build_object('movido', false, 'motivo', 'marco sem etapa');
  end if;
  -- nunca move para tras e nunca passa de despacho em diante sem pessoa
  if v_etapa_alvo.ordem <= coalesce(v_etapa_atual.ordem, 0) then
    return jsonb_build_object('movido', false, 'motivo', 'etapa atual ja a frente');
  end if;
  if v_etapa_alvo.macrofase in ('despacho', 'retirada', 'fechamento') then
    return jsonb_build_object('movido', false, 'motivo', 'etapa confirmada por pessoa');
  end if;

  v_validacao := public.validar_saida_etapa(v_p.id);
  v_qtd := coalesce((v_validacao ->> 'quantidade')::integer, 0);
  select u.colaborador_id into v_ator from public.acesso_usuario u where u.auth_user_id = auth.uid();

  insert into public.processo_etapa_historico
    (tenant_id, processo_id, de_etapa_id, para_etapa_id, movido_por, movido_em,
     permanencia_horas, retrocesso, forcado, justificativa, origem)
  values (v_p.tenant_id, v_p.id, v_etapa_atual.id, v_etapa_alvo.id, v_ator, now(),
          round(extract(epoch from (now() - coalesce(v_p.etapa_desde, v_p.created_at))) / 3600.0, 2),
          false, v_qtd > 0, 'movido por rastreio: ' || marco_codigo, 'rastreio');

  update public.processo_importacao p
     set etapa_id = v_etapa_alvo.id, etapa_desde = now(), ordem_na_coluna = 0, updated_at = now()
   where p.id = v_p.id;
  perform public.instanciar_checklist_etapa(v_p.id, v_etapa_alvo.id);

  -- pendencia de seguro, inspecao, licenca ou saldo abre alerta
  if v_qtd > 0 then
    insert into public.alerta
      (tenant_id, entidade_tipo, entidade_id, processo_id, severidade, titulo, mensagem, dados, chave_dedup, status)
    select v_p.tenant_id, 'processo_importacao', v_p.id, v_p.id, 'alto',
           'Embarcou com pendencia',
           'O cartao avancou por rastreio com ' || v_qtd || ' pendencia(s) obrigatoria(s).',
           v_validacao, 'EMBARCOU_COM_PENDENCIA:' || v_p.id::text, 'aberto'
     where not exists (select 1 from public.alerta a
                        where a.chave_dedup = 'EMBARCOU_COM_PENDENCIA:' || v_p.id::text
                          and a.status in ('aberto','reconhecido','em_tratamento'));
  end if;

  return jsonb_build_object('movido', true, 'de_etapa_id', v_etapa_atual.id,
    'para_etapa_id', v_etapa_alvo.id, 'pendencia', v_qtd > 0,
    'impedimentos', coalesce(v_validacao -> 'impedimentos', '[]'::jsonb));
end;
$$;

comment on function public.avancar_processo_por_evento(uuid, text) is
  'Move o cartao ate a etapa do marco que chegou pelo rastreio; nunca para tras, nunca ao despacho.';

revoke all on function public.avancar_processo_por_evento(uuid, text) from public, anon;
grant execute on function public.avancar_processo_por_evento(uuid, text) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}';
begin
  if to_regprocedure('public.mover_processo_etapa(uuid,uuid,uuid,boolean,text,text)') is null then
    v_falhas := v_falhas || array['mover_processo_etapa ausente'];
  end if;
  if to_regprocedure('public.avancar_processo_por_evento(uuid,text)') is null then
    v_falhas := v_falhas || array['avancar_processo_por_evento ausente'];
  end if;
  if has_function_privilege('anon', 'public.mover_processo_etapa(uuid,uuid,uuid,boolean,text,text)', 'execute')
     or has_function_privilege('anon', 'public.avancar_processo_por_evento(uuid,text)', 'execute') then
    v_falhas := v_falhas || array['anon executa funcao de etapa'];
  end if;
  begin
    perform public.mover_processo_etapa('00000000-0000-0000-0000-0000000000ff'::uuid, null, null, false, null, 'teste');
    v_falhas := v_falhas || array['processo inexistente aceito'];
  exception when others then null;
  end;
  if cardinality(v_falhas) > 0 then
    raise exception 'E172 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '172');
