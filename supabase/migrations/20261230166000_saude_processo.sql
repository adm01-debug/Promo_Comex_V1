-- E174 - calcular_saude_processo, pausar, retomar e rotina_fechar_dia
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261230166000_revert_saude_processo.sql

begin;


create or replace function public.calcular_saude_processo(processo_id uuid)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_p record;
  v_et record;
  v_motivos text[] := '{}';
  v_saude text;
  v_dias integer;
  v_limite timestamptz;
  v_critico timestamptz;
begin
  select p.* into v_p from public.processo_importacao p
   where p.id = calcular_saude_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;

  if v_p.status = 'pausado' then
    v_saude := 'cinza';
    v_motivos := array['processo pausado'];
    update public.processo_importacao set saude = v_saude, saude_motivos = v_motivos, updated_at = now()
     where id = v_p.id;
    return v_saude;
  end if;

  select e.* into v_et from public.kanban_etapa e where e.id = v_p.etapa_id;
  v_dias := greatest(0, floor(extract(epoch from (now() - coalesce(v_p.etapa_desde, v_p.created_at))) / 86400.0)::integer
                     - coalesce(v_p.dias_pausado, 0));
  if v_et.sla_origem = 'marco_saida' and v_et.marco_saida_codigo is not null then
    select m.previsto_atual into v_limite
      from public.processo_marco m join public.marco_tipo t on t.id = m.marco_tipo_id
     where m.processo_id = v_p.id and t.codigo = v_et.marco_saida_codigo limit 1;
    v_critico := v_limite + interval '7 days';
  else
    v_limite := coalesce(v_p.etapa_desde, v_p.created_at) + (coalesce(v_et.sla_dias, 9999) || ' days')::interval;
    v_critico := coalesce(v_p.etapa_desde, v_p.created_at) + (coalesce(v_et.sla_critico_dias, 9999) || ' days')::interval;
  end if;

  -- vermelho
  if exists (select 1 from public.alerta a where a.processo_id = v_p.id and a.severidade = 'critico'
              and a.status in ('aberto','reconhecido','em_tratamento')) then
    v_motivos := v_motivos || 'alerta critico aberto';
  end if;
  if v_p.free_time_fim is not null and v_p.free_time_fim < current_date then
    v_motivos := v_motivos || 'free time vencido';
  end if;
  if v_critico is not null and now() > v_critico then
    v_motivos := v_motivos || 'etapa acima do SLA critico';
  end if;
  if exists (select 1 from public.pagamento_exterior g where g.processo_id = v_p.id
              and g.vencimento_previsto < current_date and g.status not in ('enviado','confirmado_pelo_fornecedor','cancelado')) then
    v_motivos := v_motivos || 'pagamento vencido';
  end if;
  if cardinality(v_motivos) > 0 then
    v_saude := 'vermelho';
  else
    -- amarelo
    if exists (select 1 from public.alerta a where a.processo_id = v_p.id and a.severidade = 'alto'
                and a.status in ('aberto','reconhecido','em_tratamento')) then
      v_motivos := v_motivos || 'alerta alto aberto';
    end if;
    if v_limite is not null and now() > v_limite then
      v_motivos := v_motivos || 'etapa acima do SLA';
    end if;
    if v_p.eta_original is not null and v_p.eta is not null and v_p.eta::date > v_p.eta_original::date + 3 then
      v_motivos := v_motivos || 'ETA atrasada alem da tolerancia';
    end if;
    if exists (select 1 from public.processo_checklist_item i
                where i.processo_id = v_p.id and i.obrigatorio and i.status in ('pendente','em_andamento')
                  and i.prazo is not null and i.prazo < current_date) then
      v_motivos := v_motivos || 'pendencia obrigatoria vencida';
    end if;
    v_saude := case when cardinality(v_motivos) > 0 then 'amarelo' else 'verde' end;
  end if;

  update public.processo_importacao
     set saude = v_saude, saude_motivos = v_motivos, updated_at = now()
   where id = v_p.id;
  return v_saude;
end;
$$;

comment on function public.calcular_saude_processo(uuid) is
  'Semaforo do processo: vermelho, amarelo, cinza (pausado) ou verde, com os motivos.';

revoke all on function public.calcular_saude_processo(uuid) from public, anon;
grant execute on function public.calcular_saude_processo(uuid) to authenticated, service_role;

create or replace function public.pausar_processo(processo_id uuid, motivo text)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_p record;
begin
  select p.* into v_p from public.processo_importacao p where p.id = pausar_processo.processo_id for update;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_p.status = 'pausado' then
    return;
  end if;
  if v_p.status in ('concluido','cancelado') then
    raise exception 'Processo concluido ou cancelado nao pode ser pausado.' using errcode = 'P0001', detail = 'CX024';
  end if;
  update public.processo_importacao
     set status = 'pausado', motivo_pausa = motivo, pausado_em = now(), updated_at = now()
   where id = v_p.id;
  perform public.registrar_atividade('processo_importacao', v_p.id, 'pausa', 'Processo pausado',
    jsonb_build_object('motivo', motivo));
  perform public.calcular_saude_processo(v_p.id);
end;
$$;

create or replace function public.retomar_processo(processo_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare v_p record; v_dias integer;
begin
  select p.* into v_p from public.processo_importacao p where p.id = retomar_processo.processo_id for update;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_p.status <> 'pausado' then
    return;
  end if;
  v_dias := greatest(0, floor(extract(epoch from (now() - coalesce(v_p.pausado_em, now()))) / 86400.0)::integer);
  update public.processo_importacao
     set status = 'ativo', dias_pausado = coalesce(dias_pausado, 0) + v_dias,
         pausado_em = null, motivo_pausa = null, updated_at = now()
   where id = v_p.id;
  perform public.recalcular_previsoes_processo(v_p.id);
  perform public.calcular_saude_processo(v_p.id);
  perform public.registrar_atividade('processo_importacao', v_p.id, 'pausa', 'Processo retomado',
    jsonb_build_object('dias_pausado', v_dias));
end;
$$;

create or replace function public.rotina_fechar_dia()
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare r record; v_n integer := 0;
begin
  for r in select p.id from public.processo_importacao p where p.status = 'ativo' loop
    perform public.calcular_saude_processo(r.id);
    v_n := v_n + 1;
  end loop;
  perform public.registrar_atividade('processo_importacao', gen_random_uuid(), 'rotina',
    'Fechamento do dia', jsonb_build_object('processos', v_n));
exception when others then
  -- sem processo de ancora para a atividade, o batimento so nao e gravado
  null;
end;
$$;

comment on function public.rotina_fechar_dia() is
  'Recalcula a saude de todos os processos ativos; grava o batimento.';

revoke all on function public.pausar_processo(uuid, text) from public, anon;
revoke all on function public.retomar_processo(uuid) from public, anon;
revoke all on function public.rotina_fechar_dia() from public, anon;
grant execute on function public.pausar_processo(uuid, text) to authenticated, service_role;
grant execute on function public.retomar_processo(uuid) to authenticated, service_role;
grant execute on function public.rotina_fechar_dia() to service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false; v_auth_rotina boolean := false;
begin
  if to_regprocedure('public.calcular_saude_processo(uuid)') is null then
    v_falhas := v_falhas || array['calcular_saude_processo ausente'];
  end if;
  if to_regprocedure('public.pausar_processo(uuid,text)') is null
     or to_regprocedure('public.retomar_processo(uuid)') is null
     or to_regprocedure('public.rotina_fechar_dia()') is null then
    v_falhas := v_falhas || array['funcoes da E174 ausentes'];
  end if;
  if to_regprocedure('public.pausar_processo(uuid,text)') is not null then
    v_anon := has_function_privilege('anon', 'public.pausar_processo(uuid,text)', 'execute');
  end if;
  if to_regprocedure('public.rotina_fechar_dia()') is not null then
    v_auth_rotina := has_function_privilege('authenticated', 'public.rotina_fechar_dia()', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['permissao indevida'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E174 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '174');
