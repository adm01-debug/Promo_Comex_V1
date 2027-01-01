-- E147a - dominios de financeiro, cambio, custo e simulacao (F10)
-- F10, depende de E003 (nada): so dominios de texto com check. Idempotente.

do $dom$
begin
  begin
    create domain public.base_rateio as text check (value in ('valor','quantidade','peso','volume','conteiner','igualitario'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_pagamento_exterior as text check (value in ('sinal','saldo','parcela','amostra','molde','inspecao','frete','seguro','outro'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_pagamento as text check (value in ('previsto','a_liberar','aguardando_segunda_aprovacao','liberado','cambio_fechado','enviado','confirmado_pelo_fornecedor','cancelado'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.modalidade_pagamento_cambio as text check (value in ('antecipado','a_vista','a_prazo','carta_de_credito','cobranca'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_contrato_cambio as text check (value in ('pronto','futuro','trava','ndf'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_contrato_cambio as text check (value in ('cotado','contratado','liquidado','cancelado'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_lancamento as text check (value in ('previsto','realizado'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.origem_lancamento as text check (value in ('manual','simulacao','cotacao_frete','declaracao','prestacao_contas','despesa_parceiro','contrato_cambio','sobreestadia','importacao'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_simulacao as text check (value in ('rascunho','calculada','aprovada','virou_processo','descartada'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_cenario as text check (value in ('porto_e_estado','modalidade','modal','incoterm','fornecedor','quantidade','cambio','regime_tributario'));
  exception when duplicate_object then null;
  end;
end $dom$;

comment on domain public.base_rateio is 'Como o custo se rateia entre os itens.';
comment on domain public.tipo_pagamento_exterior is 'Tipo de remessa ao exterior.';
comment on domain public.status_pagamento is 'Situacao do pagamento ao exterior.';
comment on domain public.modalidade_pagamento_cambio is 'Modalidade de pagamento em cambio.';
comment on domain public.tipo_contrato_cambio is 'Tipo de contrato de cambio.';
comment on domain public.status_contrato_cambio is 'Situacao do contrato de cambio.';
comment on domain public.tipo_lancamento is 'Lancamento previsto ou realizado.';
comment on domain public.origem_lancamento is 'De onde veio o lancamento de custo.';
comment on domain public.status_simulacao is 'Situacao da simulacao de custo.';
comment on domain public.tipo_cenario is 'Tipo de cenario comparado.';

do $prova$
declare
  v_n integer;
begin
  select count(*) into v_n from pg_type t join pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname in ('base_rateio','tipo_pagamento_exterior','status_pagamento','modalidade_pagamento_cambio','tipo_contrato_cambio','status_contrato_cambio','tipo_lancamento','origem_lancamento','status_simulacao','tipo_cenario');
  if v_n <> 10 then
    raise exception 'E147a: dominios: % esperado 10', v_n;
  end if;
end;
$prova$;
