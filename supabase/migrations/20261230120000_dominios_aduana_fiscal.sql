-- E137a - dominios de aduana e fiscal (F09)
-- F09, depende de E003 (nada): so dominios de texto com check. Idempotente.

do $dom$
begin
  begin
    create domain public.tipo_licenca as text check (value in ('li','lpco','anuencia_previa','homologacao','registro'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_licenca as text check (value in ('nao_requerida','a_solicitar','solicitada','em_analise','em_exigencia','deferida','indeferida','vencida','cancelada'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_declaracao as text check (value in ('di','duimp','dsi','remessa_expressa'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.canal_parametrizacao as text check (value in ('verde','amarelo','vermelho','cinza'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_declaracao as text check (value in ('em_elaboracao','aguardando_numerario','pronta_para_registro','registrada','em_conferencia','em_exigencia','desembaracada','entregue','retificada','cancelada'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_exigencia as text check (value in ('aberta','em_atendimento','atendida','prorrogada','convertida_em_multa'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_nota_fiscal as text check (value in ('entrada_importacao','complementar','filhote','trading_remessa','trading_venda','trading_servico','cte','nota_servico'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_numerario as text check (value in ('solicitado','em_analise','aprovado','pago','prestado_contas','encerrado','recusado'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_despesa as text check (value in ('lancada','em_aprovacao','aprovada','glosada','paga'));
  exception when duplicate_object then null;
  end;
end $dom$;

comment on domain public.tipo_licenca is 'Tipo de licenca ou anuencia de importacao.';
comment on domain public.status_licenca is 'Situacao da licenca.';
comment on domain public.tipo_declaracao is 'Tipo de declaracao aduaneira. A DUIMP e o padrao desde 11/12/2026.';
comment on domain public.canal_parametrizacao is 'Canal de parametrizacao da declaracao.';
comment on domain public.status_declaracao is 'Situacao da declaracao de importacao.';
comment on domain public.status_exigencia is 'Situacao da exigencia fiscal.';
comment on domain public.tipo_nota_fiscal is 'Tipo de nota fiscal do processo.';
comment on domain public.status_numerario is 'Situacao do numerario.';
comment on domain public.status_despesa is 'Situacao da despesa do parceiro.';

do $prova$
declare
  v_n integer;
begin
  select count(*) into v_n from pg_type t join pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname in ('tipo_licenca','status_licenca','tipo_declaracao','canal_parametrizacao','status_declaracao','status_exigencia','tipo_nota_fiscal','status_numerario','status_despesa');
  if v_n <> 9 then
    raise exception 'dominios F09: % esperado 9', v_n;
  end if;
end;
$prova$;
