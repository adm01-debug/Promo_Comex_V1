-- E181 - sugerir_riscos_processo e decidir_inspecao
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261226230000_revert_riscos_inspecao.sql

begin;


create or replace function public.sugerir_riscos_processo(processo_id uuid)
returns integer
language plpgsql
security definer
set search_path = public, pg_temp
as $fsr$
declare
  v_p record;
  v_et record;
  v_n integer := 0;
  r record;
  v_criado boolean;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select p.* into v_p from public.processo_importacao p where p.id = sugerir_riscos_processo.processo_id;
  if not found then
    raise exception 'Processo nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  select e.* into v_et from public.kanban_etapa e where e.id = v_p.etapa_id;

  for r in
    select c.* from public.risco_catalogo c
     where c.ativo
       and (c.tenant_id is null or c.tenant_id = v_p.tenant_id)
       and (c.etapa_codigo is null or c.etapa_codigo = v_et.codigo)
       and (coalesce(v_p.modalidade, 'maritimo') = any(c.aplica_modalidades) or c.aplica_modalidades is null
            or cardinality(c.aplica_modalidades) = 0)
       and (coalesce(v_p.modal, 'nao_aplicavel') = any(c.aplica_modais) or c.aplica_modais is null
            or cardinality(c.aplica_modais) = 0)
  loop
    v_criado := false;
    -- aplica_quando: campo, operador e valor no jsonb
    if coalesce(r.aplica_quando, '{}'::jsonb) = '{}'::jsonb then
      v_criado := true;
    else
      begin
        execute format('select coalesce((select case when ($1->>%L) %s %L then true else false end), false)',
                       r.aplica_quando->>'campo',
                       case coalesce(r.aplica_quando->>'operacao', 'igual')
                         when 'diferente' then '<>'
                         when 'maior' then '>'
                         when 'menor' then '<'
                         when 'contem' then 'like'
                         else '=' end,
                       case when coalesce(r.aplica_quando->>'operacao', 'igual') = 'contem'
                            then '%' || coalesce(r.aplica_quando->>'valor', '') || '%'
                            else coalesce(r.aplica_quando->>'valor', '') end)
          into v_criado
          using to_jsonb(v_p);
      exception when others then
        v_criado := false;
      end;
    end if;

    if v_criado and not exists (select 1 from public.processo_risco x
                                 where x.processo_id = v_p.id and x.risco_catalogo_id = r.id
                                   and x.status <> 'descartado') then
      insert into public.processo_risco (tenant_id, processo_id, risco_catalogo_id, probabilidade, impacto,
        pontuacao, motivo_md, mitigacao_md, status)
      values (v_p.tenant_id, v_p.id, r.id, coalesce(r.probabilidade_padrao, 3), coalesce(r.impacto_padrao, 3),
        coalesce(r.probabilidade_padrao, 3) * coalesce(r.impacto_padrao, 3), r.sinal_de_alerta_md,
        r.mitigacao_md, 'identificado');
      v_n := v_n + 1;
    end if;
  end loop;

  if v_n > 0 then
    perform public.registrar_atividade('processo_importacao', v_p.id, 'risco',
      'Riscos sugeridos pelo catalogo', jsonb_build_object('novos', v_n, 'etapa', v_et.codigo));
  end if;
  return v_n;
end;
$fsr$;

comment on function public.sugerir_riscos_processo(uuid) is
  'Aplica o catalogo de riscos ao processo, sem duplicar risco ativo.';

create or replace function public.decidir_inspecao(inspecao_id uuid, parecer text, liberar boolean, motivo text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $fdi$
declare
  v_i record;
  v_acao text;
begin
  if not public.comex_papel_em(array['admin','coordinator','buyer']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select i.* into v_i from public.inspecao i where i.id = decidir_inspecao.inspecao_id for update;
  if not found then
    raise exception 'Inspecao nao encontrada.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_i.cancelado_em is not null then
    raise exception 'Inspecao cancelada.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if v_i.decidido_em is not null then
    raise exception 'Inspecao ja decidida.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if not coalesce(liberar, false) and nullif(btrim(coalesce(motivo, parecer)), '') is null then
    raise exception 'Sem liberacao, informe o motivo (acao corretiva).' using errcode = 'P0001', detail = 'CX023';
  end if;

  v_acao := case when liberar then 'reprovada_com_liberacao' else 'reprovada' end;

  update public.inspecao
     set status = case when liberar then 'aprovada' else 'reprovada' end,
         parecer_md = coalesce(nullif(parecer, ''), parecer_md),
         acao_corretiva_md = case when liberar then acao_corretiva_md else coalesce(motivo, parecer) end,
         libera_embarque = coalesce(liberar, false),
         decidido_por = auth.uid(), decidido_em = now(), updated_at = now()
   where id = v_i.id;

  if not liberar then
    insert into public.alerta (tenant_id, entidade_tipo, entidade_id, processo_id, severidade, titulo, mensagem,
      chave_dedup, status, vence_em)
    values (v_i.tenant_id, 'inspecao', v_i.id, v_i.processo_id, 'critico', 'Inspecao reprovada',
      'A inspecao ' || coalesce(v_i.codigo, '') || ' foi reprovada e segura o embarque.',
      'INSPECAO_REPROVADA:' || v_i.id::text, 'aberto', current_date)
    on conflict do nothing;
  end if;

  perform public.registrar_atividade('inspecao', v_i.id, 'inspecao',
    case when liberar then 'Inspecao aprovada' else 'Inspecao reprovada' end,
    jsonb_build_object('decisao', v_acao, 'processo_id', v_i.processo_id));

  if v_i.processo_id is not null then
    perform public.calcular_saude_processo(v_i.processo_id);
  end if;
end;
$fdi$;

comment on function public.decidir_inspecao(uuid, text, boolean, text) is
  'Registra o parecer da inspecao; reprovar abre alerta critico e segura o embarque.';

revoke all on function public.sugerir_riscos_processo(uuid) from public, anon;
revoke all on function public.decidir_inspecao(uuid, text, boolean, text) from public, anon;
grant execute on function public.sugerir_riscos_processo(uuid) to authenticated, service_role;
grant execute on function public.decidir_inspecao(uuid, text, boolean, text) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.sugerir_riscos_processo(uuid)') is null then
    v_falhas := v_falhas || array['sugerir_riscos_processo ausente'];
  end if;
  if to_regprocedure('public.decidir_inspecao(uuid,text,boolean,text)') is null then
    v_falhas := v_falhas || array['decidir_inspecao ausente'];
  end if;
  if to_regprocedure('public.decidir_inspecao(uuid,text,boolean,text)') is not null then
    v_anon := has_function_privilege('anon', 'public.decidir_inspecao(uuid,text,boolean,text)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa decidir_inspecao'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E181 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '181');
