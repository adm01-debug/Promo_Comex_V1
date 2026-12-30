-- E107a - dominios do processo de importacao (F07)
-- F07, depende de E003 (nada): so dominios de texto com check. Idempotente.

do $dom$
begin
  create domain public.modal as text check (value in ('maritimo_fcl','maritimo_lcl','aereo','courier','rodoviario'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.modal is 'Modal de transporte da carga.';

do $dom$
begin
  create domain public.modalidade_importacao as text check (value in ('direta','conta_e_ordem','encomenda'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.modalidade_importacao is 'Modalidade de importacao.';

do $dom$
begin
  create domain public.macrofase as text check (value in ('planejar','comprar','produzir','embarcar','transitar','nacionalizar','entregar','encerrar'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.macrofase is 'Macrofase do Kanban.';

do $dom$
begin
  create domain public.status_processo as text check (value in ('rascunho','ativo','pausado','concluido','cancelado'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.status_processo is 'Situacao do processo de importacao.';

do $dom$
begin
  create domain public.saude_processo as text check (value in ('verde','amarelo','vermelho','cinza'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.saude_processo is 'Saude calculada do cartao.';

do $dom$
begin
  create domain public.prioridade as text check (value in ('baixa','normal','alta','urgente'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.prioridade is 'Prioridade do processo.';

do $dom$
begin
  create domain public.tipo_item_checklist as text check (value in ('manual','documento','pagamento','campo_preenchido','aprovacao','automatico','verificacao'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.tipo_item_checklist is 'Tipo de item da lista de verificacao.';

do $dom$
begin
  create domain public.status_checklist as text check (value in ('pendente','feito','dispensado','bloqueado','nao_se_aplica'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.status_checklist is 'Situacao do item da lista de verificacao.';

do $dom$
begin
  create domain public.condicao_item_checklist as text check (value in ('primeira_compra','recompra','primeira_compra_ou_personalizado','tem_sinal','tem_sinal_com_cambio','saldo_contra_bl','saldo_antes_do_embarque','exige_inspecao','inspecao_reprovada','exige_licenca_antes_do_embarque','tem_bateria'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.condicao_item_checklist is 'Condicao que faz o item padrao entrar na lista do processo.';

do $dom$
begin
  create domain public.papel_no_processo as text check (value in ('responsavel','comprador','financeiro','fiscal','observador','despachante','agente_carga','trading','fornecedor','transportadora'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.papel_no_processo is 'Papel de quem participa do processo.';

do $dom$
begin
  create domain public.status_pedido as text check (value in ('rascunho','enviado','confirmado','sinal_pago','em_producao','pronto','parcialmente_embarcado','embarcado','concluido','cancelado'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.status_pedido is 'Situacao do pedido ao exterior.';

do $dom$
begin
  create domain public.gatilho_pagamento as text check (value in ('na_confirmacao','antes_da_producao','antes_do_embarque','contra_copia_do_bl','dias_apos_bl','na_chegada','apos_inspecao'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.gatilho_pagamento is 'Quando o pagamento vence.';

do $dom$
begin
  create domain public.marco_producao as text check (value in ('materia_prima_comprada','producao_iniciada','amostra_pre_producao_aprovada','metade_produzida','producao_concluida','embalagem_concluida','pronto_para_inspecao','pronto_para_embarque'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.marco_producao is 'Marco de producao informado pelo fornecedor.';

do $dom$
begin
  create domain public.tipo_ocorrencia as text check (value in ('atraso_producao','reprovacao_qualidade','divergencia_documental','rolagem_de_embarque','atraso_de_navio','omissao_de_porto','transbordo_demorado','avaria','falta','extravio','exigencia_fiscal','canal_amarelo','canal_vermelho','canal_cinza','licenca_pendente','demurrage','detention','armazenagem_extra','custo_extra','variacao_cambial','fornecedor_sem_resposta','alteracao_dados_bancarios','bloqueio_do_armador','greve','outro'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.tipo_ocorrencia is 'Tipo de ocorrencia do processo.';

do $dom$
begin
  create domain public.severidade as text check (value in ('informativa','baixa','media','alta','critica'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.severidade is 'Gravidade.';

do $dom$
begin
  create domain public.status_ocorrencia as text check (value in ('aberta','em_tratamento','aguardando_terceiro','resolvida','encerrada_sem_solucao'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.status_ocorrencia is 'Situacao da ocorrencia.';

do $dom$
begin
  create domain public.status_risco as text check (value in ('identificado','em_mitigacao','mitigado','materializado','aceito','nao_se_aplica'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.status_risco is 'Situacao do risco.';

do $dom$
begin
  create domain public.origem_marco as text check (value in ('manual','rastreio','sistema','parceiro','estimativa'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.origem_marco is 'De onde veio a data do marco.';

do $dom$
begin
  create domain public.status_importacao_arquivo as text check (value in ('enviado','processando','concluido','com_erro','desfeito'));
exception when duplicate_object then null;
end $dom$;

comment on domain public.status_importacao_arquivo is 'Situacao do arquivo de importacao.';

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
begin
  select count(*) into v_n from pg_type t join pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname in ('modal','modalidade_importacao','macrofase','status_processo',
     'saude_processo','prioridade','tipo_item_checklist','status_checklist','condicao_item_checklist',
     'papel_no_processo','status_pedido','gatilho_pagamento','marco_producao','tipo_ocorrencia','severidade',
     'status_ocorrencia','status_risco','origem_marco','status_importacao_arquivo');
  if v_n <> 19 then
    v_falhas := v_falhas || array['E107a: dominios: ' || v_n || ', esperado 19'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
