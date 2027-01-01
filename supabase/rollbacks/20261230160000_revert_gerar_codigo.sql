-- Desfaz a E168: os 18 gatilhos z_gerar_codigo, preencher_codigo,
-- gerar_codigo_da_empresa, gerar_codigo e a tabela codigo_sequencia.
-- Idempotente: cada passo confere o que existe.

begin;

do $desfaz$
declare
  r record;
begin
  for r in
    select * from (values
      ('processo_importacao'), ('pedido_exterior'), ('ocorrencia'),
      ('reclamacao_fornecedor'), ('rfq'), ('amostra'), ('inspecao'),
      ('cotacao_frete'), ('numerario'), ('pagamento_exterior'),
      ('contrato_cambio'), ('simulacao_custo'), ('simulacao_comparacao'),
      ('fornecedor_exterior'), ('produto'), ('risco_catalogo'),
      ('decisao_registro'), ('importador_nacional')
    ) as t (tabela)
  loop
    if to_regclass('public.' || r.tabela) is not null then
      execute format('drop trigger if exists z_gerar_codigo on public.%I', r.tabela);
    end if;
  end loop;
end;
$desfaz$;

drop function if exists public.preencher_codigo();
drop function if exists public.gerar_codigo(text);
drop function if exists public.gerar_codigo_da_empresa(text, uuid);
drop table if exists public.codigo_sequencia;

commit;
