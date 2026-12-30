-- E182 - dado bancario protegido, liberar e registrar envio de pagamento
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md, permissoes.md e codigos_de_erro.md.
-- Idempotente. Reversao em supabase/rollbacks/20261226240000_revert_pagamento_liberacao.sql

begin;


create or replace function public.registrar_alteracao_dado_bancario()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $ftrg$
declare
  v_antes record;
  v_mudou boolean := false;
begin
  if tg_op = 'UPDATE' then
    -- conta, banco ou beneficiario mudou em registro que ja estava ativo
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
      -- dado alterado sobe como pendente de confirmacao a duas pessoas
      insert into public.alerta (tenant_id, entidade_tipo, entidade_id, severidade, titulo, mensagem,
        chave_dedup, status, vence_em)
      values (new.tenant_id, 'fornecedor_dado_bancario', new.id, 'alto', 'Dado bancario alterado',
        'A conta do fornecedor mudou e precisa ser conferida por telefone antes de pagar.',
        'DADO_BANCARIO_ALTERADO:' || new.id::text || ':' || extract(epoch from now())::bigint,
        'aberto', current_date)
      on conflict do nothing;
    end if;
  end if;

  if not coalesce(new.ativo, false) then
    return new;
  end if;

  -- so um dado ativo por fornecedor/parceiro e moeda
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

drop trigger if exists trg_fornecedor_dado_bancario_alteracao on public.fornecedor_dado_bancario;
create trigger trg_fornecedor_dado_bancario_alteracao
  before insert or update on public.fornecedor_dado_bancario
  for each row execute function public.registrar_alteracao_dado_bancario();

create or replace function public.liberar_pagamento(pagamento_id uuid, justificativa text default null)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $flib$
declare
  v_g record;
  v_dado record;
  v_ja boolean;
begin
  if not public.comex_papel_em(array['finance','diretor','admin']::app_role[]) then
    raise exception 'Seu papel nao permite liberar pagamento.' using errcode = '42501', detail = 'CX000';
  end if;
  select g.* into v_g from public.pagamento_exterior g
   where g.id = liberar_pagamento.pagamento_id for update;
  if not found then
    raise exception 'Pagamento nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_g.status in ('enviado','confirmado_pelo_fornecedor') then
    raise exception 'Pagamento ja enviado.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if v_g.status = 'cancelado' then
    raise exception 'Pagamento cancelado.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if v_g.status = 'liberado' then
    return;
  end if;
  if not coalesce(v_g.condicao_cumprida, false) then
    raise exception 'Cumpra a condicao do pagamento antes de liberar.' using errcode = 'P0001', detail = 'CX024';
  end if;

  if v_g.dado_bancario_id is null then
    raise exception 'Pagamento sem conta bancaria do fornecedor.' using errcode = 'P0001', detail = 'CX001';
  end if;
  select d.* into v_dado from public.fornecedor_dado_bancario d where d.id = v_g.dado_bancario_id;
  if v_dado.id is null or not v_dado.ativo or v_dado.cancelado_em is not null then
    raise exception 'A conta bancaria do pagamento esta inativa.' using errcode = 'P0001', detail = 'CX024';
  end if;
  if not v_dado.verificado and v_dado.excecao_titular_por is null then
    raise exception 'A conta bancaria ainda nao foi verificada.' using errcode = 'P0001', detail = 'CX024';
  end if;

  -- primeira liberacao
  if v_g.liberado_por is null then
    update public.pagamento_exterior
       set status = 'liberado', liberado_por = auth.uid(), liberado_em = now(), updated_at = now()
     where id = v_g.id;
    perform public.registrar_atividade('pagamento_exterior', v_g.id, 'pagamento',
      'Pagamento liberado (1a aprovacao)', jsonb_build_object('valor', v_g.valor));
    return;
  end if;

  -- segunda aprovacao: quem liberou nao aprova de novo
  if v_g.liberado_por = auth.uid()
     and not public.comex_papel_em(array['diretor','admin']::app_role[]) then
    raise exception 'Segunda aprovacao precisa de outra pessoa.' using errcode = 'P0001', detail = 'CX026';
  end if;

  update public.pagamento_exterior
     set segundo_aprovador_id = auth.uid(), segundo_aprovado_em = now(),
         conta_conferida_no_envio_em = now(), updated_at = now()
   where id = v_g.id;

  perform public.registrar_atividade('pagamento_exterior', v_g.id, 'pagamento',
    'Pagamento liberado (2a aprovacao)', jsonb_build_object('justificativa', justificativa));
end;
$flib$;

comment on function public.liberar_pagamento(uuid, text) is
  'Libera o pagamento em duas aprovacoes com conta verificada.';

create or replace function public.registrar_envio_pagamento(
  pagamento_id uuid, swift_anexo_id uuid, enviado_em timestamptz default now(), dados jsonb default '{}'::jsonb)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $fenv$
declare
  v_g record;
begin
  if not public.comex_papel_em(array['finance','diretor','admin']::app_role[]) then
    raise exception 'Seu papel nao permite esta acao.' using errcode = '42501', detail = 'CX000';
  end if;
  select g.* into v_g from public.pagamento_exterior g
   where g.id = registrar_envio_pagamento.pagamento_id for update;
  if not found then
    raise exception 'Pagamento nao encontrado.' using errcode = 'P0001', detail = 'CX012';
  end if;
  if v_g.status = 'enviado' or v_g.status = 'confirmado_pelo_fornecedor' then
    return;
  end if;
  if v_g.segundo_aprovado_em is null then
    raise exception 'Pagamento sem a segunda aprovacao nao pode ser enviado.' using errcode = 'P0001', detail = 'CX026';
  end if;
  if swift_anexo_id is null then
    raise exception 'Anexe o comprovante SWIFT.' using errcode = 'P0001', detail = 'CX019';
  end if;

  update public.pagamento_exterior
     set status = 'enviado', pago_em = coalesce(enviado_em, now()), swift_anexo_id = registrar_envio_pagamento.swift_anexo_id,
         observacao = coalesce(dados->>'observacao', observacao), updated_at = now()
   where id = v_g.id;

  perform public.registrar_atividade('pagamento_exterior', v_g.id, 'pagamento', 'Pagamento enviado',
    jsonb_build_object('swift', swift_anexo_id, 'valor', v_g.valor));
end;
$fenv$;

comment on function public.registrar_envio_pagamento(uuid, uuid, timestamptz, jsonb) is
  'Registra o envio com SWIFT anexado, exige as duas aprovacoes.';

revoke all on function public.liberar_pagamento(uuid, text) from public, anon;
revoke all on function public.registrar_envio_pagamento(uuid, uuid, timestamptz, jsonb) from public, anon;
grant execute on function public.liberar_pagamento(uuid, text) to authenticated, service_role;
grant execute on function public.registrar_envio_pagamento(uuid, uuid, timestamptz, jsonb) to authenticated, service_role;

do $prova$
declare v_falhas text[] := '{}'; v_anon boolean := false;
begin
  if to_regprocedure('public.liberar_pagamento(uuid,text)') is null then
    v_falhas := v_falhas || array['liberar_pagamento ausente'];
  end if;
  if to_regprocedure('public.registrar_envio_pagamento(uuid,uuid,timestamptz,jsonb)') is null then
    v_falhas := v_falhas || array['registrar_envio_pagamento ausente'];
  end if;
  if not exists (select 1 from pg_trigger where tgname = 'trg_fornecedor_dado_bancario_alteracao') then
    v_falhas := v_falhas || array['gatilho de alteracao bancaria ausente'];
  end if;
  if to_regprocedure('public.registrar_envio_pagamento(uuid,uuid,timestamptz,jsonb)') is not null then
    v_anon := has_function_privilege('anon', 'public.registrar_envio_pagamento(uuid,uuid,timestamptz,jsonb)', 'execute');
  end if;
  if v_anon then
    v_falhas := v_falhas || array['anon executa registrar_envio_pagamento'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E182 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', '182');
