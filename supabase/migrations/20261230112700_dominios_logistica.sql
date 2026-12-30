-- E127a - dominios de logistica, embarque e rastreio (F08)
-- F08, depende de E003 (nada): so dominios de texto com check. Idempotente.

do $dom$
begin
  begin
    create domain public.tipo_conhecimento as text check (value in ('bl_original','telex_release','sea_waybill','awb','courier'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_embarque as text check (value in ('a_reservar','reservado','carga_entregue_origem','embarcado','em_transito','em_transbordo','chegou','descarregado','presenca_de_carga','liberado_armador','retirado','entregue','cancelado'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.evento_rastreio as text check (value in ('reserva_confirmada','vazio_retirado','entrada_no_terminal_origem','embarcado','partida','chegada_transbordo','descarga_transbordo','embarque_transbordo','partida_transbordo','chegada_destino','atracado','descarregado','presenca_de_carga','bloqueio','desbloqueio','liberado_pelo_armador','saida_do_terminal','entregue','vazio_devolvido','eta_alterada','navio_alterado','rolagem','outro'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_conteiner as text check (value in ('previsto','vazio_retirado','no_terminal_origem','a_bordo','em_transbordo','descarregado','bloqueado','liberado','fora_do_terminal','entregue','vazio_devolvido'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_frete_pagamento as text check (value in ('prepaid','collect'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.cobertura_seguro as text check (value in ('icc_a','icc_b','icc_c','all_risks','outra'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_transporte as text check (value in ('a_contratar','contratado','coleta_agendada','em_coleta','em_transito','entregue','com_ocorrencia','cancelado'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_recebimento as text check (value in ('aguardando','em_conferencia','conferido','conferido_com_divergencia'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_cobranca_sobreestadia as text check (value in ('demurrage','detention','armazenagem'));
  exception when duplicate_object then null;
  end;
end $dom$;

comment on domain public.tipo_conhecimento is 'Tipo de conhecimento de embarque.';
comment on domain public.status_embarque is 'Situacao do embarque.';
comment on domain public.evento_rastreio is 'Evento de rastreio normalizado.';
comment on domain public.status_conteiner is 'Situacao do conteiner.';
comment on domain public.tipo_frete_pagamento is 'Quem paga o frete.';
comment on domain public.cobertura_seguro is 'Cobertura do seguro de carga.';
comment on domain public.status_transporte is 'Situacao do transporte interno.';
comment on domain public.status_recebimento is 'Situacao da conferencia de chegada.';
comment on domain public.tipo_cobranca_sobreestadia is 'Tipo de cobranca por exceder o prazo.';

do $prova$
declare
  v_n integer;
begin
  select count(*) into v_n from pg_type t join pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname in ('tipo_conhecimento','status_embarque','evento_rastreio','status_conteiner','tipo_frete_pagamento','cobertura_seguro','status_transporte','status_recebimento','tipo_cobranca_sobreestadia');
  if v_n <> 9 then
    raise exception 'E127a: dominios: % esperado 9', v_n;
  end if;
end;
$prova$;
