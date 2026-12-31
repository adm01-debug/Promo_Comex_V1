-- E171 - validar_saida_etapa, o que impede o cartao de sair
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261230163000_revert_validar_saida_etapa.sql

begin;


create or replace function public.validar_saida_etapa(processo_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_impedimentos jsonb := '[]'::jsonb;
  v_itens jsonb;
  v_docs jsonb;
  v_extra jsonb;
begin
  select p.id, p.etapa_id, p.status, p.tenant_id into v_p
    from public.processo_importacao p where p.id = validar_saida_etapa.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_p.status <> 'ativo' then
    return jsonb_build_object('pode_sair', false, 'processo_status', v_p.status,
      'impedimentos', jsonb_build_array(jsonb_build_object(
        'tipo', 'situacao', 'mensagem', 'Processo ' || v_p.status || ' nao muda de etapa.')));
  end if;

  -- itens obrigatorios pendentes desta etapa e das anteriores (pendencia que seguiu)
  select coalesce(jsonb_agg(jsonb_build_object(
           'tipo', 'checklist', 'item_id', i.id, 'codigo', i.codigo, 'titulo', i.titulo,
           'etapa_id', i.etapa_id, 'etapa_codigo', e.codigo, 'responsavel_id', i.responsavel_id,
           'papel', i.papel_responsavel, 'prazo', i.prazo,
           'o_que_fazer', 'Concluir ou dispensar com motivo: ' || i.titulo) order by e.ordem, i.ordem), '[]'::jsonb)
    into v_itens
    from public.processo_checklist_item i
    join public.kanban_etapa e on e.id = i.etapa_id
   where i.processo_id = v_p.id
     and e.ordem <= coalesce((select etapa.ordem from public.kanban_etapa etapa where etapa.id = v_p.etapa_id), 0)
     and i.obrigatorio
     and i.status in ('pendente', 'em_andamento');
  v_impedimentos := v_impedimentos || coalesce(v_itens, '[]'::jsonb);

  -- documentos obrigatorios da etapa atual nao aprovados
  select coalesce(jsonb_agg(jsonb_build_object(
           'tipo', 'documento', 'documento_tipo', t.codigo, 'documento_titulo', t.nome,
           'situacao', coalesce(d.situacao, 'ausente'),
           'o_que_fazer', 'Anexar e aprovar o documento ' || t.nome) order by t.ordem), '[]'::jsonb)
    into v_docs
    from public.documento_tipo t
    left join public.processo_documento d
      on d.processo_id = v_p.id and d.documento_tipo_id = t.id
   where t.ativo and t.etapa_exigida_codigo = (select e.codigo from public.kanban_etapa e where e.id = v_p.etapa_id)
     and coalesce(d.situacao, 'ausente') not in ('aprovado', 'nao_aplicavel');
  v_impedimentos := v_impedimentos || coalesce(v_docs, '[]'::jsonb);

  -- inspecao reprovada sem decisao
  if exists (select 1 from public.inspecao n
              where n.processo_id = v_p.id and n.status = 'reprovada' and n.decidido_em is null
                and n.cancelado_em is null) then
    v_impedimentos := v_impedimentos || jsonb_build_array(jsonb_build_object(
      'tipo', 'inspecao', 'mensagem', 'Inspecao reprovada sem decisao.',
      'o_que_fazer', 'Registrar a decisao da inspecao (liberar, liberar com ressalva ou barrar).'));
  end if;

  -- licenca que bloqueia embarque e nao esta deferida
  if exists (select 1 from public.licenca l
              where l.processo_id = v_p.id and l.bloqueia_embarque
                and l.status not in ('deferida', 'dispensada', 'nao_exigida')) then
    v_impedimentos := v_impedimentos || jsonb_build_array(jsonb_build_object(
      'tipo', 'licenca', 'mensagem', 'Licenca que bloqueia embarque ainda nao deferida.',
      'o_que_fazer', 'Obter a licenca ou registrar a dispensa com base legal.'));
  end if;

  return jsonb_build_object(
    'processo_id', v_p.id,
    'etapa_id', v_p.etapa_id,
    'pode_sair', jsonb_array_length(v_impedimentos) = 0,
    'quantidade', jsonb_array_length(v_impedimentos),
    'impedimentos', v_impedimentos);
end;
$$;

comment on function public.validar_saida_etapa(uuid) is
  'Lista o que impede o processo de sair da etapa atual.';

revoke all on function public.validar_saida_etapa(uuid) from public, anon;
grant execute on function public.validar_saida_etapa(uuid) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}';
begin
  if to_regprocedure('public.validar_saida_etapa(uuid)') is null then
    v_falhas := v_falhas || array['validar_saida_etapa ausente'];
  end if;
  if has_function_privilege('anon', 'public.validar_saida_etapa(uuid)', 'execute') then
    v_falhas := v_falhas || array['anon executa validar_saida_etapa'];
  end if;
  begin
    perform public.validar_saida_etapa('00000000-0000-0000-0000-0000000000ff'::uuid);
    v_falhas := v_falhas || array['processo inexistente aceito'];
  exception when others then null;
  end;
  if cardinality(v_falhas) > 0 then
    raise exception 'E171 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '171');
