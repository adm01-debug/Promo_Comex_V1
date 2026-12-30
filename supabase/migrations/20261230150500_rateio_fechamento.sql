-- E184 - rateio de custos e fechamento do processo
-- Contrato: plano/contrato/motor_de_custo.md, dados_11_visoes_e_funcoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261227010000_revert_rateio_fechamento.sql

begin;


create or replace function public.ratear_custos_processo(processo_id uuid, tipo text)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $frc$
declare
  v_p record;
  v_base_padrao text;
  v_lanc record;
  v_base text;
  v_soma numeric;
  v_total numeric;
  v_resto numeric;
  v_maior_id uuid;
  r record;
  v_parte numeric;
  v_somado numeric := 0;
  v_n integer := 0;
begin
  if not public.comex_papel_em(array['finance','diretor','admin','coordinator']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if tipo not in ('previsto', 'realizado') then
    raise exception 'Tipo deve ser previsto ou realizado.' using errcode = 'P0001', detail = 'CX001';
  end if;
  select p.* into v_p from public.processo_importacao p where p.id = ratear_custos_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not exists (select 1 from public.processo_item i where i.processo_id = v_p.id) then
    raise exception 'Processo sem itens para ratear.' using errcode = 'P0001', detail = 'CX024';
  end if;

  delete from public.custo_rateio where custo_rateio.processo_id = v_p.id and custo_rateio.tipo = ratear_custos_processo.tipo;

  for v_lanc in
    select l.*, c.base_rateio_padrao, c.recuperavel as cat_recuperavel
      from public.custo_lancamento l
      left join public.custo_categoria c on c.id = l.categoria_id
     where l.processo_id = v_p.id and l.tipo = ratear_custos_processo.tipo
     order by l.data_competencia, l.id
  loop
    v_total := coalesce(v_lanc.valor_brl, v_lanc.valor);

    -- base manual: o lancamento e de um item so
    if v_lanc.processo_item_id is not null then
      insert into public.custo_rateio (tenant_id, processo_id, processo_item_id, categoria_id, tipo, base_usada, valor_brl)
      values (v_p.tenant_id, v_p.id, v_lanc.processo_item_id, v_lanc.categoria_id, tipo, 'manual', v_total);
      v_n := v_n + 1;
      continue;
    end if;

    v_base := coalesce(nullif(v_lanc.base_rateio, ''), nullif(v_lanc.base_rateio_padrao, ''), 'valor');

    -- ordem de reserva: base indicada, valor, quantidade
    loop
      if v_base = 'peso' then
        select coalesce(sum(i.peso_bruto_kg), 0) into v_soma from public.processo_item i
         where i.processo_id = v_p.id and coalesce(i.peso_bruto_kg, 0) > 0;
      elsif v_base = 'volume' then
        select coalesce(sum(i.cbm), 0) into v_soma from public.processo_item i
         where i.processo_id = v_p.id and coalesce(i.cbm, 0) > 0;
      elsif v_base = 'quantidade' then
        select coalesce(sum(i.quantidade), 0) into v_soma from public.processo_item i
         where i.processo_id = v_p.id and coalesce(i.quantidade, 0) > 0;
      elsif v_base = 'igualitario' then
        select count(*)::numeric into v_soma from public.processo_item i where i.processo_id = v_p.id;
      else
        select coalesce(sum(i.valor_total), 0) into v_soma from public.processo_item i
         where i.processo_id = v_p.id and coalesce(i.valor_total, 0) > 0;
      end if;

      exit when coalesce(v_soma, 0) > 0;
      if v_base in ('peso', 'volume') then
        v_base := 'valor';
      elsif v_base = 'valor' then
        v_base := 'quantidade';
      else
        v_base := 'igualitario';
        select count(*)::numeric into v_soma from public.processo_item i where i.processo_id = v_p.id;
        exit;
      end if;
    end loop;

    -- partes arredondadas a centavo; sobra vai para o item de maior valor
    v_somado := 0;
    select i.id into v_maior_id from public.processo_item i
     where i.processo_id = v_p.id order by coalesce(i.valor_total, 0) desc, i.ordem nulls last, i.id limit 1;

    for r in select i.* from public.processo_item i where i.processo_id = v_p.id order by i.id
    loop
      v_parte := case v_base
        when 'peso' then round(v_total * coalesce(r.peso_bruto_kg, 0) / v_soma, 2)
        when 'volume' then round(v_total * coalesce(r.cbm, 0) / v_soma, 2)
        when 'quantidade' then round(v_total * coalesce(r.quantidade, 0) / v_soma, 2)
        when 'igualitario' then round(v_total / v_soma, 2)
        else round(v_total * coalesce(r.valor_total, 0) / v_soma, 2) end;
      if r.id = v_maior_id then
        continue;
      end if;
      v_somado := v_somado + v_parte;
      insert into public.custo_rateio (tenant_id, processo_id, processo_item_id, categoria_id, tipo, base_usada, valor_brl)
      values (v_p.tenant_id, v_p.id, r.id, v_lanc.categoria_id, tipo, v_base, v_parte);
      v_n := v_n + 1;
    end loop;
    v_resto := round(v_total - v_somado, 2);
    insert into public.custo_rateio (tenant_id, processo_id, processo_item_id, categoria_id, tipo, base_usada, valor_brl)
    values (v_p.tenant_id, v_p.id, v_maior_id, v_lanc.categoria_id, tipo, v_base, v_resto);
    v_n := v_n + 1;
  end loop;

  -- custo por unidade no item: total e liquido (sem recuperavel)
  update public.processo_item i
     set custo_unit_previsto_brl = case when tipo = 'previsto' then
           case when coalesce(i.quantidade, 0) > 0 then round(coalesce(x.tot, 0) / i.quantidade, 4) else null end
         else i.custo_unit_previsto_brl end,
         custo_unit_liquido_previsto_brl = case when tipo = 'previsto' then
           case when coalesce(i.quantidade, 0) > 0 then round(coalesce(x.liquido, 0) / i.quantidade, 4) else null end
         else i.custo_unit_liquido_previsto_brl end,
         custo_unit_realizado_brl = case when tipo = 'realizado' then
           case when coalesce(i.quantidade, 0) > 0 then round(coalesce(x.tot, 0) / i.quantidade, 4) else null end
         else i.custo_unit_realizado_brl end,
         custo_unit_liquido_realizado_brl = case when tipo = 'realizado' then
           case when coalesce(i.quantidade, 0) > 0 then round(coalesce(x.liquido, 0) / i.quantidade, 4) else null end
         else i.custo_unit_liquido_realizado_brl end
    from (
      select cr.processo_item_id,
             sum(cr.valor_brl) as tot,
             sum(cr.valor_brl) filter (where not coalesce(c.recuperavel, false)) as liquido
        from public.custo_rateio cr
        left join public.custo_categoria c on c.id = cr.categoria_id
       where cr.processo_id = v_p.id and cr.tipo = ratear_custos_processo.tipo
       group by cr.processo_item_id
    ) x
   where i.id = x.processo_item_id;

  perform public.registrar_atividade('processo_importacao', v_p.id, 'custo',
    'Custos rateados (' || tipo || ')', jsonb_build_object('linhas', v_n));
end;
$frc$;

comment on function public.ratear_custos_processo(uuid, text) is
  'Rateia lancamentos por valor, peso, volume, quantidade ou igualitario, com residuo no item de maior valor.';

create or replace function public.fechar_processo(processo_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $ffp$
declare
  v_p record;
  v_et record;
  v_fechamento record;
  v_prev numeric;
  v_real numeric;
  v_trib_rec numeric;
  v_log numeric;
  v_extra numeric;
  v_nacional numeric;
  v_pend integer;
  v_lead integer;
  v_etapas jsonb;
  v_id uuid;
  v_chave text;
begin
  if not public.comex_papel_em(array['admin','coordinator','diretor']::app_role[]) then
    raise exception 'Seu papel nao permite fechar o processo.' using errcode = '42501', detail = 'CX000';
  end if;
  select p.* into v_p from public.processo_importacao p where p.id = fechar_processo.processo_id for update;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  select f.* into v_fechamento from public.fechamento_processo f where f.processo_id = v_p.id;
  if v_p.status = 'concluido' or v_fechamento.id is not null then
    return coalesce(v_fechamento.id, v_p.id);
  end if;
  select e.* into v_et from public.kanban_etapa e where e.id = v_p.etapa_id;
  if v_et.codigo is distinct from 'encerramento' and not coalesce(v_et.terminal, false) then
    raise exception 'O processo precisa estar em encerramento.' using errcode = 'P0001', detail = 'CX024';
  end if;

  select count(*) into v_pend from public.processo_checklist_item ci
   where ci.processo_id = v_p.id and ci.obrigatorio and ci.status not in ('feito', 'dispensado');
  if v_pend > 0 then
    raise exception 'A lista da etapa tem % item(ns) obrigatorio(s) em aberto.', v_pend using errcode = 'P0001', detail = 'CX024';
  end if;

  -- custo previsto sem realizado nao fecha
  if exists (select 1 from public.custo_lancamento l
              where l.processo_id = v_p.id and l.tipo = 'previsto'
                and not exists (select 1 from public.custo_lancamento r
                                 where r.processo_id = l.processo_id and r.tipo = 'realizado'
                                   and r.categoria_id is not distinct from l.categoria_id
                                   and coalesce(r.descricao, '') = coalesce(l.descricao, ''))) then
    raise exception 'Ha custo previsto sem o realizado correspondente.' using errcode = 'P0001', detail = 'CX024';
  end if;

  perform public.ratear_custos_processo(v_p.id, 'previsto');
  perform public.ratear_custos_processo(v_p.id, 'realizado');

  select coalesce(sum(l.valor_brl), 0) into v_prev from public.custo_lancamento l
   where l.processo_id = v_p.id and l.tipo = 'previsto';
  select coalesce(sum(l.valor_brl), 0),
         coalesce(sum(l.valor_brl) filter (where c.recuperavel), 0)
    into v_real, v_trib_rec
    from public.custo_lancamento l left join public.custo_categoria c on c.id = l.categoria_id
   where l.processo_id = v_p.id and l.tipo = 'realizado';

  select coalesce(sum(l.valor_brl), 0) into v_log from public.custo_lancamento l
    join public.custo_categoria c on c.id = l.categoria_id
   where l.processo_id = v_p.id and l.tipo = 'realizado' and c.grupo in ('frete', 'seguro', 'logistica');
  v_extra := coalesce(v_real, 0) - coalesce(v_log, 0);

  select coalesce(sum(i.valor_total), 0) into v_nacional from public.processo_item i where i.processo_id = v_p.id;

  select extract(day from (now() - v_p.created_at))::integer into v_lead;
  select coalesce(jsonb_object_agg(t.codigo, t.dias), '{}'::jsonb) into v_etapas from (
    select coalesce(e.codigo, 'inicio') as codigo,
           greatest(0, extract(day from (coalesce(min(h.saiu_em), now()) - min(h.entrou_em)))::integer) as dias
      from public.processo_historico h
      left join public.kanban_etapa e on e.id = h.etapa_id
     where h.processo_id = v_p.id
     group by coalesce(e.codigo, 'inicio')
  ) t;

  insert into public.fechamento_processo (tenant_id, processo_id, fechado_por, custo_previsto_brl, custo_realizado_brl,
    variacao_pct, tributos_brl, tributos_recuperaveis_brl, custo_logistico_brl, custos_extras_brl,
    economia_vs_nacional_brl, economia_vs_nacional_pct, lead_time_total_dias, lead_time_por_etapa, memoria)
  values (v_p.tenant_id, v_p.id, auth.uid(), v_prev, v_real,
    case when coalesce(v_prev, 0) > 0 then round((v_real - v_prev) / v_prev * 100, 2) else null end,
    coalesce(v_real, 0) - coalesce(v_trib_rec, 0), v_trib_rec, v_log, v_extra,
    round((v_nacional - v_real) / greatest(v_real, 1) * v_nacional, 2),
    case when coalesce(v_nacional, 0) > 0 then round((v_nacional - v_real) / v_nacional * 100, 2) else null end,
    greatest(0, v_lead), v_etapas,
    jsonb_build_object('itens', (select count(*) from public.processo_item i where i.processo_id = v_p.id),
                       'lancamentos_previstos', (select count(*) from public.custo_lancamento l where l.processo_id = v_p.id and l.tipo = 'previsto'),
                       'lancamentos_realizados', (select count(*) from public.custo_lancamento l where l.processo_id = v_p.id and l.tipo = 'realizado'),
                       'custo_por_unidade', (select coalesce(jsonb_agg(jsonb_build_object('item', i.id, 'unidade', i.custo_unit_liquido_realizado_brl)), '[]'::jsonb)
                                              from public.processo_item i where i.processo_id = v_p.id)))
  returning id into v_id;

  -- preco historico por produto
  insert into public.produto_preco_historico (tenant_id, produto_id, fonte, preco, preco_brl, quantidade, referencia_em, observacao)
  select v_p.tenant_id, i.produto_id, 'processo_importacao', i.preco_unitario,
         coalesce(i.custo_unit_liquido_realizado_brl, i.custo_unit_realizado_brl), i.quantidade::integer,
         current_date, 'Fechamento do processo ' || coalesce(v_p.codigo, v_p.id::text)
    from public.processo_item i
   where i.processo_id = v_p.id and i.produto_id is not null;

  update public.processo_importacao
     set status = 'concluido', updated_at = now()
   where id = v_p.id;

  v_chave := 'processo.' || v_p.id::text || '.fechamento';
  begin
    perform public.registrar_atividade('processo_importacao', v_p.id, 'fechamento', 'Processo fechado',
      jsonb_build_object('fechamento_id', v_id, 'custo_realizado', v_real, 'variacao_pct',
        case when coalesce(v_prev, 0) > 0 then round((v_real - v_prev) / v_prev * 100, 2) else null end));
  exception when others then null;
  end;

  return v_id;
end;
$ffp$;

comment on function public.fechar_processo(uuid) is
  'Unica funcao que conclui o processo: rateia realizado, grava fechamento e preco historico.';

revoke all on function public.ratear_custos_processo(uuid, text) from public, anon;
revoke all on function public.fechar_processo(uuid) from public, anon;
grant execute on function public.ratear_custos_processo(uuid, text) to authenticated, service_role;
grant execute on function public.fechar_processo(uuid) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.ratear_custos_processo(uuid,text)') is null then
    v_falhas := v_falhas || array['ratear_custos_processo ausente'];
  end if;
  if to_regprocedure('public.fechar_processo(uuid)') is null then
    v_falhas := v_falhas || array['fechar_processo ausente'];
  end if;
  if to_regprocedure('public.fechar_processo(uuid)') is not null then
    v_anon := has_function_privilege('anon', 'public.fechar_processo(uuid)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa fechar_processo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E184 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '184');
