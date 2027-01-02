-- E191 - Motor de alertas (fatia): abrir_alerta, ciclo de vida do alerta,
-- exposicao cambial diaria e limpeza de infraestrutura.
--
-- F12. Depende de E163/E164 (regra_alerta, alerta), E123 (ocorrencia),
-- E151 (exposicao_cambial), E093 (cotacao_moeda), E028/E029/E090
-- (edge_function_calls, webhook_events, integracao_chamada_log,
-- fonte_item_bruto), E036 (atividade) e E025 (funcoes de autorizacao).
--
-- Fora desta fatia (continuam na E191 aberta): avaliar_regra_alerta e as 34
-- regras agendadas, rotina_avaliar_alertas, reavaliar_alertas_processo,
-- testar_regra_alerta, os gatilhos de evento e a fila de notificacoes.
--
-- Decisoes registradas (PROGRESSO, Achados):
--  * reconhecer/resolver/atribuir/adiar sao idempotentes quando o alerta ja
--    esta na situacao pedida; resolver recusa alerta ja encerrado (resolvido,
--    ignorado, expirado) com CX110. Alerta encerrado nao muda mais.
--  * converter_alerta_em_ocorrencia exige alerta com processo, reaproveita
--    ocorrencia_id e passa a em_tratamento quem ainda esta aberto/reconhecido.
--  * alerta de conta alterada (entidade fornecedor_dado_bancario ou regra
--    DADO_BANCARIO_ALTERADO) so resolve com fornecedor_dado_bancario.verificado.
--  * exposicao_cambial: pagamentos do processo (processo_id nao nulo) com
--    status fora de enviado/cancelado; protegido = os com contrato_cambio_id.
--    data = dia de Brasilia.
--  * rotina_limpar_infra grava o batimento em atividade (origem rotina) na
--    empresa padrao de rotina; devolve a contagem por tabela.

begin;

-- 0a. Correcao pre-existente (E182/E191): registrar_alteracao_dado_bancario()
-- gravava o alerta com severidade 'alto' (fora do dominio: 'alta') e sem regra_id
-- (NOT NULL), entao qualquer UPDATE que mudasse a conta falhava. A regra propria
-- DADO_BANCARIO_ALTERADO ja vem da E217; resolvemos pelo codigo e usamos a
-- severidade crítica definida na regra (e critica na E217).
create or replace function public.registrar_alteracao_dado_bancario()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $ftrg$
declare
  v_mudou boolean := false;
  v_regra uuid;
begin
  if tg_op = 'UPDATE' then
    v_mudou := (new.conta is distinct from old.conta)
            or (new.swift is distinct from old.swift)
            or (new.banco is distinct from old.banco)
            or (new.beneficiario is distinct from old.beneficiario);

    if v_mudou and old.verificado then
      new.verificado := false;
      new.verificado_por := null;
      new.verificado_em := null;
      new.metodo_verificacao := null;
    end if;

    if v_mudou then
      select g.id into v_regra
        from public.regra_alerta g
       where g.codigo = 'DADO_BANCARIO_ALTERADO'
       limit 1;

      if v_regra is not null then
        insert into public.alerta (tenant_id, regra_id, entidade_tipo, entidade_id, severidade, titulo, mensagem,
          chave_dedup, status, vence_em)
        values (new.tenant_id, v_regra, 'fornecedor_dado_bancario', new.id, 'critica',
          'Dado bancario alterado',
          'A conta do fornecedor mudou e precisa ser conferida por telefone antes de pagar.',
          'DADO_BANCARIO_ALTERADO:' || new.id::text || ':' || extract(epoch from now())::bigint,
          'aberto', current_date)
        on conflict (chave_dedup) do nothing;
      end if;
    end if;
  end if;

  if not coalesce(new.ativo, false) then
    return new;
  end if;

  if new.fornecedor_id is not null then
    update public.fornecedor_dado_bancario d
       set ativo = false, substitui_id = new.id, updated_at = now()
     where d.fornecedor_id = new.fornecedor_id and d.moeda_id is not distinct from new.moeda_id
       and d.id <> new.id and d.ativo and d.cancelado_em is null;
  end if;

  return new;
end;
$ftrg$;

comment on function public.registrar_alteracao_dado_bancario() is
  'Gatilho: troca de conta desverifica o dado, abre alerta e desativa o anterior.';

-- 0a. Correcao pre-existente: comex_marcar_atualizacao() grava new.updated_at
-- sem checar a coluna, mas 13 tabelas com o trigger nao tem updated_at
-- (exposicao_cambial, pagamento_exterior, contrato_cambio...), o que faz
-- qualquer UPDATE/INSERT falhar. Segue o padrao das linhas seguintes.
create or replace function public.comex_marcar_atualizacao()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if to_jsonb(new) ? 'updated_at' then
    new.updated_at := now();
  end if;

  if to_jsonb(new) ? 'updated_by' then
    new.updated_by := coalesce(auth.uid(), new.updated_by);
  end if;

  if to_jsonb(new) ? 'created_by' then
    new.created_at := old.created_at;
    new.created_by := old.created_by;
  end if;

  return new;
end;
$$;

-- 0. Tipo de ocorrencia de um alerta (uso interno das funcoes abaixo) -------
create or replace function public.comex_tipo_ocorrencia_do_alerta(p_codigo text, p_canal text)
returns public.tipo_ocorrencia
language sql
immutable
set search_path = public, pg_temp
as $$
  select (case p_codigo
    when 'PRODUCAO_ATRASADA' then 'atraso_producao'
    when 'INSPECAO_REPROVADA' then 'reprovacao_qualidade'
    when 'DIVERGENCIA_DOCUMENTAL' then 'divergencia_documental'
    when 'CARGA_ROLADA' then 'rolagem_de_embarque'
    when 'FREE_TIME_VENCIDO' then 'demurrage'
    when 'DADO_BANCARIO_ALTERADO' then 'alteracao_dados_bancarios'
    when 'CANAL_NAO_VERDE' then
      case lower(coalesce(p_canal, ''))
        when 'vermelho' then 'canal_vermelho'
        when 'cinza' then 'canal_cinza'
        else 'canal_amarelo'
      end
    else 'outro'
  end)::public.tipo_ocorrencia;
$$;

comment on function public.comex_tipo_ocorrencia_do_alerta(text, text) is
  'Tipo de ocorrencia equivalente ao codigo da regra de alerta (E191); alerta sem tipo proprio vira outro.';

revoke all on function public.comex_tipo_ocorrencia_do_alerta(text, text) from public, anon, authenticated;
grant execute on function public.comex_tipo_ocorrencia_do_alerta(text, text) to service_role;

-- 1. abrir_alerta ------------------------------------------------------------
create or replace function public.abrir_alerta(
  p_codigo text,
  p_entidade_tipo text,
  p_entidade_id uuid,
  p_processo_id uuid,
  p_limiar text,
  p_titulo text,
  p_mensagem text,
  p_dados jsonb,
  p_vence_em timestamptz,
  p_severidade text
) returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_regra public.regra_alerta%rowtype;
  v_tenant uuid;
  v_chave text;
  v_id uuid;
  v_resp uuid;
  v_ocorrencia uuid;
  v_tipo public.tipo_ocorrencia;
begin
  if nullif(btrim(p_codigo), '') is null or p_entidade_id is null
     or nullif(btrim(p_entidade_tipo), '') is null then
    return null;
  end if;

  -- empresa da entidade: processo do parametro, empresa do proprio registro
  -- ou a empresa do usuario quando a entidade nao tem tenant_id.
  v_tenant := null;
  if p_processo_id is not null then
    select p.tenant_id into v_tenant from public.processo_importacao p where p.id = p_processo_id;
  end if;
  if v_tenant is null then
    v_tenant := (select t.id from public.tenants t where t.id = p_entidade_id);
  end if;
  if v_tenant is null then
    v_tenant := public.current_tenant_id();
  end if;

  -- regra ativa pelo codigo na empresa (ou global na falta de empresa).
  select * into v_regra
    from public.regra_alerta g
   where g.codigo = p_codigo
     and g.ativo
     and (g.tenant_id = v_tenant or v_tenant is null)
   order by (g.tenant_id = v_tenant) desc nulls last
   limit 1;
  if not found then
    return null;
  end if;

  v_tenant := v_regra.tenant_id;
  v_chave := p_codigo || '|' || p_entidade_tipo || ':' || p_entidade_id::text || '|'
             || coalesce(p_limiar, '');

  select a.id into v_id from public.alerta a where a.chave_dedup = v_chave;
  if v_id is null then
    v_resp := null;
    if p_processo_id is not null then
      select p.responsavel_id into v_resp from public.processo_importacao p where p.id = p_processo_id;
    end if;

    insert into public.alerta (
      tenant_id, regra_id, entidade_tipo, entidade_id, processo_id, severidade,
      titulo, mensagem, dados, chave_dedup, status, responsavel_id, vence_em
    ) values (
      v_tenant, v_regra.id, p_entidade_tipo, p_entidade_id, p_processo_id,
      coalesce(nullif(btrim(p_severidade), '')::public.severidade, v_regra.severidade),
      left(coalesce(nullif(btrim(p_titulo), ''), v_regra.nome), 200),
      coalesce(p_mensagem, ''),
      coalesce(p_dados, '{}'::jsonb),
      v_chave, 'aberto', v_resp, p_vence_em
    )
    on conflict (chave_dedup) do nothing
    returning id into v_id;

    if v_id is null then
      select a.id into v_id from public.alerta a where a.chave_dedup = v_chave;
    end if;
  end if;

  if v_id is not null and v_regra.cria_ocorrencia and p_processo_id is not null then
    select a.ocorrencia_id, a.responsavel_id into v_ocorrencia, v_resp
      from public.alerta a where a.id = v_id;
    if v_ocorrencia is null then
      v_tipo := public.comex_tipo_ocorrencia_do_alerta(p_codigo, p_dados ->> 'canal');

      insert into public.ocorrencia (
        tenant_id, processo_id, tipo, severidade, titulo, descricao_md,
        detectada_por, responsavel_id, status
      )
      select v_tenant, p_processo_id, v_tipo, a.severidade,
             left(coalesce(nullif(btrim(p_titulo), ''), p_codigo), 200),
             coalesce(p_mensagem, ''), 'regra', v_resp, 'aberta'
        from public.alerta a where a.id = v_id
      returning id into v_ocorrencia;

      update public.alerta set ocorrencia_id = v_ocorrencia where id = v_id and ocorrencia_id is null;
    end if;
  end if;

  return v_id;
end;
$$;

comment on function public.abrir_alerta(text, text, uuid, uuid, text, text, text, jsonb, timestamptz, text) is
  'Abre (ou reencontra pela chave de deduplicacao) o alerta de uma regra ativa; sem regra devolve nulo. Abre a ocorrencia quando a regra manda. Nao envia notificacao.';

revoke all on function public.abrir_alerta(text, text, uuid, uuid, text, text, text, jsonb, timestamptz, text) from public, anon, authenticated;
grant execute on function public.abrir_alerta(text, text, uuid, uuid, text, text, text, jsonb, timestamptz, text) to service_role;

-- 2. reconhecer_alerta -------------------------------------------------------
create or replace function public.reconhecer_alerta(alerta_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_a public.alerta%rowtype;
begin
  select * into v_a from public.alerta a where a.id = reconhecer_alerta.alerta_id for update;
  if not found or not public.tenant_in_my_group(v_a.tenant_id) then
    raise exception 'Alerta nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','finance','diretor','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_a.status <> 'aberto' then
    return;
  end if;
  update public.alerta
     set status = 'reconhecido', reconhecido_por = auth.uid(), reconhecido_em = now(), updated_by = auth.uid()
   where id = v_a.id;
end;
$$;

comment on function public.reconhecer_alerta(uuid) is
  'Marca o alerta aberto como reconhecido pelo usuario da sessao. Todos menos leitor.';

revoke all on function public.reconhecer_alerta(uuid) from public, anon;
grant execute on function public.reconhecer_alerta(uuid) to authenticated, service_role;

-- 3. resolver_alerta ---------------------------------------------------------
create or replace function public.resolver_alerta(alerta_id uuid, resolucao text)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_a public.alerta%rowtype;
  v_regra text;
  v_verificado boolean;
begin
  select * into v_a from public.alerta a where a.id = resolver_alerta.alerta_id for update;
  if not found or not public.tenant_in_my_group(v_a.tenant_id) then
    raise exception 'Alerta nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','finance','diretor','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_a.status = 'resolvido' then
    return;
  end if;
  if v_a.status in ('ignorado','expirado') then
    raise exception 'CX110: Escreva como o alerta foi resolvido.' using errcode = 'P0001', detail = 'CX110';
  end if;
  if nullif(btrim(coalesce(resolver_alerta.resolucao, '')), '') is null then
    raise exception 'CX110: Escreva como o alerta foi resolvido.' using errcode = 'P0001', detail = 'CX110';
  end if;

  select g.codigo into v_regra from public.regra_alerta g where g.id = v_a.regra_id;
  if v_a.entidade_tipo = 'fornecedor_dado_bancario' or v_regra = 'DADO_BANCARIO_ALTERADO' then
    select d.verificado into v_verificado
      from public.fornecedor_dado_bancario d
     where d.id = v_a.entidade_id;
    if coalesce(v_verificado, false) is not true then
      raise exception 'CX111: Este alerta so se resolve com a verificacao da conta.' using errcode = 'P0001', detail = 'CX111';
    end if;
  end if;

  update public.alerta
     set status = 'resolvido', resolvido_em = now(), resolucao = btrim(resolver_alerta.resolucao), updated_by = auth.uid()
   where id = v_a.id;
end;
$$;

comment on function public.resolver_alerta(uuid, text) is
  'Encerra qualquer alerta aberto com o texto de como foi resolvido. Conta bancaria alterada so resolve verificada.';

revoke all on function public.resolver_alerta(uuid, text) from public, anon;
grant execute on function public.resolver_alerta(uuid, text) to authenticated, service_role;

-- 4. atribuir_alerta ---------------------------------------------------------
create or replace function public.atribuir_alerta(alerta_id uuid, responsavel_id uuid)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_a public.alerta%rowtype;
begin
  select * into v_a from public.alerta a where a.id = atribuir_alerta.alerta_id for update;
  if not found or not public.tenant_in_my_group(v_a.tenant_id) then
    raise exception 'Alerta nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','finance','diretor','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if responsavel_id is not null
     and not exists (select 1 from public.user_tenants ut
                      where ut.user_id = atribuir_alerta.responsavel_id
                        and ut.tenant_id = v_a.tenant_id) then
    raise exception 'Responsavel nao pertence a empresa do alerta.' using errcode = 'P0001', detail = 'CX012';
  end if;
  update public.alerta set responsavel_id = atribuir_alerta.responsavel_id, updated_by = auth.uid()
   where id = v_a.id;
end;
$$;

comment on function public.atribuir_alerta(uuid, uuid) is
  'Grava o responsavel do alerta sem mudar o status. Todos menos leitor.';

revoke all on function public.atribuir_alerta(uuid, uuid) from public, anon;
grant execute on function public.atribuir_alerta(uuid, uuid) to authenticated, service_role;

-- 5. adiar_alerta ------------------------------------------------------------
create or replace function public.adiar_alerta(alerta_id uuid, ate date, motivo text)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_a public.alerta%rowtype;
  v_hoje date := (now() at time zone 'America/Sao_Paulo')::date;
begin
  select * into v_a from public.alerta a where a.id = adiar_alerta.alerta_id for update;
  if not found or not public.tenant_in_my_group(v_a.tenant_id) then
    raise exception 'Alerta nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','finance','diretor','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if ate is null or ate <= v_hoje or nullif(btrim(coalesce(motivo, '')), '') is null then
    raise exception 'CX112: Informe a data e o motivo; alerta critico adia no maximo 3 dias.' using errcode = 'P0001', detail = 'CX112';
  end if;
  if v_a.severidade = 'critica' then
    if not public.comex_papel_em(array['admin','coordinator','diretor']::app_role[])
       or ate > v_hoje + 3 then
      raise exception 'CX112: Informe a data e o motivo; alerta critico adia no maximo 3 dias.' using errcode = 'P0001', detail = 'CX112';
    end if;
  end if;
  update public.alerta
     set adiado_ate = adiar_alerta.ate, motivo_adiamento = btrim(motivo), updated_by = auth.uid()
   where id = v_a.id;
end;
$$;

comment on function public.adiar_alerta(uuid, date, text) is
  'Adia o alerta ate a data futura informada; critico so coordenador, diretor ou administrador e ate 3 dias.';

revoke all on function public.adiar_alerta(uuid, date, text) from public, anon;
grant execute on function public.adiar_alerta(uuid, date, text) to authenticated, service_role;

-- 6. converter_alerta_em_ocorrencia -----------------------------------------
create or replace function public.converter_alerta_em_ocorrencia(alerta_id uuid)
returns uuid
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_a public.alerta%rowtype;
  v_regra text;
  v_tipo public.tipo_ocorrencia;
  v_oc uuid;
begin
  select * into v_a from public.alerta a where a.id = converter_alerta_em_ocorrencia.alerta_id for update;
  if not found or not public.tenant_in_my_group(v_a.tenant_id) then
    raise exception 'Alerta nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if not public.comex_papel_em(array['admin','coordinator','buyer','finance','diretor','assistente']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  if v_a.processo_id is null then
    raise exception 'Alerta sem processo nao pode virar ocorrencia.' using errcode = 'P0001', detail = 'CX001';
  end if;

  if v_a.ocorrencia_id is not null then
    v_oc := v_a.ocorrencia_id;
  else
    select g.codigo into v_regra from public.regra_alerta g where g.id = v_a.regra_id;
    v_tipo := public.comex_tipo_ocorrencia_do_alerta(v_regra, v_a.dados ->> 'canal');

    insert into public.ocorrencia (
      tenant_id, processo_id, tipo, severidade, titulo, descricao_md,
      detectada_por, responsavel_id, status
    ) values (
      v_a.tenant_id, v_a.processo_id, v_tipo, v_a.severidade, left(v_a.titulo, 200),
      coalesce(nullif(btrim(v_a.mensagem), ''), v_a.titulo), 'regra',
      v_a.responsavel_id, 'aberta'
    )
    returning id into v_oc;
  end if;

  update public.alerta
     set ocorrencia_id = v_oc,
         status = case when status in ('aberto','reconhecido') then 'em_tratamento'::public.status_alerta else status end,
         updated_by = auth.uid()
   where id = v_a.id;
  return v_oc;
end;
$$;

comment on function public.converter_alerta_em_ocorrencia(uuid) is
  'Abre a ocorrencia com os dados do alerta (ou reaproveita ocorrencia_id) e passa o alerta a em_tratamento. Exige alerta com processo.';

revoke all on function public.converter_alerta_em_ocorrencia(uuid) from public, anon;
grant execute on function public.converter_alerta_em_ocorrencia(uuid) to authenticated, service_role;

-- 7. rotina_atualizar_exposicao_cambial --------------------------------------
create or replace function public.rotina_atualizar_exposicao_cambial()
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_hoje date := (now() at time zone 'America/Sao_Paulo')::date;
begin
  with base as (
    select p.tenant_id, p.empresa_id, pg.moeda_id, pg.valor, pg.contrato_cambio_id, p.taxa_cambio_prevista
      from public.pagamento_exterior pg
      join public.processo_importacao p on p.id = pg.processo_id
     where pg.processo_id is not null
       and pg.status not in ('enviado','cancelado')
  ),
  agg as (
    select tenant_id, empresa_id, moeda_id,
           sum(valor)::numeric(18,2) as valor_em_aberto,
           coalesce(sum(case when contrato_cambio_id is not null then valor else 0 end), 0)::numeric(18,2) as valor_protegido,
           case when sum(case when taxa_cambio_prevista is not null then valor else 0 end) > 0
                then round(sum(case when taxa_cambio_prevista is not null then valor * taxa_cambio_prevista else 0 end)
                           / sum(case when taxa_cambio_prevista is not null then valor else 0 end), 6)::numeric(14,6)
                else null end as taxa_media_orcada
      from base
     group by tenant_id, empresa_id, moeda_id
  ),
  taxa as (
    select c.moeda_id, c.taxa_venda
      from public.cotacao_moeda c
     where c.fonte = 'bcb_ptax' and c.tipo_boletim = 'fechamento'
       and c.data = (select max(c2.data) from public.cotacao_moeda c2
                      where c2.moeda_id = c.moeda_id and c2.fonte = 'bcb_ptax'
                        and c2.tipo_boletim = 'fechamento' and c2.data <= v_hoje)
  )
  insert into public.exposicao_cambial (
    tenant_id, data, empresa_id, moeda_id, valor_em_aberto, valor_protegido, taxa_media_orcada, taxa_do_dia
  )
  select a.tenant_id, v_hoje, a.empresa_id, a.moeda_id, a.valor_em_aberto, a.valor_protegido, a.taxa_media_orcada, t.taxa_venda
    from agg a
    left join taxa t on t.moeda_id = a.moeda_id
  on conflict (data, empresa_id, moeda_id) do update
    set valor_em_aberto = excluded.valor_em_aberto,
        valor_protegido = excluded.valor_protegido,
        taxa_media_orcada = excluded.taxa_media_orcada,
        taxa_do_dia = excluded.taxa_do_dia,
        tenant_id = excluded.tenant_id;
end;
$$;

comment on function public.rotina_atualizar_exposicao_cambial() is
  'Grava a fotografia diaria de exposicao_cambial por empresa e moeda (pagamentos do processo nao enviados nem cancelados).';

revoke all on function public.rotina_atualizar_exposicao_cambial() from public, anon, authenticated;
grant execute on function public.rotina_atualizar_exposicao_cambial() to service_role;

-- 8. rotina_limpar_infra -----------------------------------------------------
create or replace function public.rotina_limpar_infra()
returns jsonb
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_corte timestamptz := now() - interval '180 days';
  v_bruto bigint := 0;
  v_log bigint := 0;
  v_edge bigint := 0;
  v_webhook bigint := 0;
  v_n bigint;
  v_tenant uuid;
begin
  loop
    with numerados as (
      select f.ctid,
             row_number() over (partition by f.fonte_id, f.tipo_item, f.id_externo
                                order by f.recebido_em desc, f.id desc) as posicao
        from public.fonte_item_bruto f
    ), alvo as (
      select n.ctid
        from numerados n
        join public.fonte_item_bruto f on f.ctid = n.ctid
       where n.posicao > 1
         and f.processado_em is not null
         and f.recebido_em < v_corte
       limit 5000
    )
    delete from public.fonte_item_bruto f using alvo
     where f.ctid = alvo.ctid;
    get diagnostics v_n = row_count;
    v_bruto := v_bruto + v_n;
    exit when v_n < 5000;
  end loop;

  loop
    with alvo as (
      select ctid from public.integracao_chamada_log l
       where l.ocorrido_em < v_corte
       limit 5000
    )
    delete from public.integracao_chamada_log l using alvo where l.ctid = alvo.ctid;
    get diagnostics v_n = row_count;
    v_log := v_log + v_n;
    exit when v_n < 5000;
  end loop;

  loop
    with alvo as (
      select ctid from public.edge_function_calls e
       where e.fired_at < v_corte
       limit 5000
    )
    delete from public.edge_function_calls e using alvo where e.ctid = alvo.ctid;
    get diagnostics v_n = row_count;
    v_edge := v_edge + v_n;
    exit when v_n < 5000;
  end loop;

  loop
    with alvo as (
      select ctid from public.webhook_events w
       where w.created_at < v_corte
       limit 5000
    )
    delete from public.webhook_events w using alvo where w.ctid = alvo.ctid;
    get diagnostics v_n = row_count;
    v_webhook := v_webhook + v_n;
    exit when v_n < 5000;
  end loop;

  -- empresa do batimento: a da sessao ou, sem sessao (rotina de servico), a
  -- empresa matriz carregada em configuracao_sistema; por fim a mais antiga.
  v_tenant := public.current_tenant_id();
  if v_tenant is null then
    begin
      select t.id into v_tenant
        from public.configuracao_sistema c
        join public.tenants t on coalesce((c.valor ->> 'matriz')::boolean, false)
       where c.chave = 'empresa_padrao_rotinas'
         and c.valor ? 'matriz'
       order by t.created_at
       limit 1;
    exception when others then v_tenant := null;
    end;
  end if;
  if v_tenant is null then
    select t.id into v_tenant from public.tenants t order by t.created_at limit 1;
  end if;
  if v_tenant is not null then
    insert into public.atividade (tenant_id, entidade_tipo, entidade_id, tipo, titulo, detalhe, origem, ocorrido_em)
    values (v_tenant, 'infraestrutura', gen_random_uuid(), 'rotina', 'Limpeza de infraestrutura',
            jsonb_build_object('fonte_item_bruto', v_bruto, 'integracao_chamada_log', v_log,
                               'edge_function_calls', v_edge, 'webhook_events', v_webhook),
            'rotina', now());
  end if;

  return jsonb_build_object('fonte_item_bruto', v_bruto, 'integracao_chamada_log', v_log,
                            'edge_function_calls', v_edge, 'webhook_events', v_webhook);
end;
$$;

comment on function public.rotina_limpar_infra() is
  'Apaga em lotes de 5.000 o dado de infraestrutura com mais de 180 dias (quatro tabelas), preserva o item mais novo de cada (fonte_id, tipo_item, id_externo) e grava o batimento.';

revoke all on function public.rotina_limpar_infra() from public, anon, authenticated;
grant execute on function public.rotina_limpar_infra() to service_role;

-- 9. Prova ---------------------------------------------------------------------
do $prova$
declare
  v_falhas text[] := '{}';
  v_fn text[] := array['comex_tipo_ocorrencia_do_alerta', 'abrir_alerta', 'reconhecer_alerta', 'resolver_alerta',
                       'atribuir_alerta', 'adiar_alerta', 'converter_alerta_em_ocorrencia',
                       'rotina_atualizar_exposicao_cambial', 'rotina_limpar_infra'];
  v_assinaturas text[] := array[
    'public.comex_tipo_ocorrencia_do_alerta(text,text)',
    'public.abrir_alerta(text,text,uuid,uuid,text,text,text,jsonb,timestamptz,text)',
    'public.reconhecer_alerta(uuid)',
    'public.resolver_alerta(uuid,text)',
    'public.atribuir_alerta(uuid,uuid)',
    'public.adiar_alerta(uuid,date,text)',
    'public.converter_alerta_em_ocorrencia(uuid)',
    'public.rotina_atualizar_exposicao_cambial()',
    'public.rotina_limpar_infra()'];
  v_i integer;
begin
  for v_i in 1..cardinality(v_assinaturas) loop
    if to_regprocedure(v_assinaturas[v_i]) is null then
      v_falhas := v_falhas || array[v_fn[v_i] || ' ausente'];
    elsif v_fn[v_i] in ('abrir_alerta', 'comex_tipo_ocorrencia_do_alerta') then
      if has_function_privilege('authenticated', v_assinaturas[v_i], 'execute') then
        v_falhas := v_falhas || array[v_fn[v_i] || ' executavel por authenticated'];
      end if;
    else
      if has_function_privilege('anon', v_assinaturas[v_i], 'execute') then
        v_falhas := v_falhas || array[v_fn[v_i] || ' executavel por anon'];
      end if;
    end if;
  end loop;
  if has_function_privilege('authenticated', 'public.rotina_atualizar_exposicao_cambial()', 'execute')
     or has_function_privilege('authenticated', 'public.rotina_limpar_infra()', 'execute') then
    v_falhas := v_falhas || array['rotina executavel por authenticated'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E191 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;