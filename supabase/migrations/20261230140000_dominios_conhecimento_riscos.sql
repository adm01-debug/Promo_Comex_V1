-- F11a - dominios de conhecimento, risco e orientacao
-- F11, depende de E003 (nada): so dominios de texto com check. Idempotente.

do $dom$
begin
  begin
    create domain public.categoria_risco as text check (value in ('fornecedor','contrato','pagamento_cambio','producao','qualidade','embalagem_rotulagem','embarque_frete','documentos','licencas','despacho_aduaneiro','tributos_fiscal','logistica_interna','pos_venda','propriedade_intelectual','reputacao','planejamento'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.categoria_artigo as text check (value in ('manual_da_etapa','guia','tributos','logistica','fornecedores','conformidade','cambio','negociacao','modelo_de_documento','perguntas_frequentes'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.categoria_termo as text check (value in ('documento','logistica','aduana','tributos','cambio','qualidade','negociacao','sistema','orgao'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.tipo_regra_alerta as text check (value in ('prazo','permanencia_em_etapa','documento_faltando','divergencia','mudanca_de_data','limite','vencimento','evento_rastreio','custo','conformidade','inteligencia','seguranca'));
  exception when duplicate_object then null;
  end;
  begin
    create domain public.status_alerta as text check (value in ('aberto','reconhecido','em_tratamento','resolvido','ignorado','expirado'));
  exception when duplicate_object then null;
  end;
end $dom$;

comment on domain public.categoria_risco is 'Categoria do risco de importacao.';
comment on domain public.categoria_artigo is 'Categoria do artigo de conhecimento.';
comment on domain public.categoria_termo is 'Categoria do termo do glossario.';
comment on domain public.tipo_regra_alerta is 'Tipo de regra do motor de alertas.';
comment on domain public.status_alerta is 'Situacao do alerta.';

do $prova$
declare
  v_n integer;
begin
  select count(*) into v_n from pg_type t join pg_namespace n on n.oid = t.typnamespace
   where n.nspname = 'public' and t.typname in ('categoria_risco','categoria_artigo','categoria_termo','tipo_regra_alerta','status_alerta');
  if v_n <> 5 then
    raise exception 'F11 dominios: % esperado 5', v_n;
  end if;
end;
$prova$;
