-- Reverte 20270101100000_completa_checklist_inspecao.sql (E170/E181).
-- Restaura as funcoes na versao de 20270101080000 e remove as criadas aqui.
drop function if exists public.adicionar_item_checklist(uuid, uuid, jsonb);
drop function if exists public.atribuir_item_checklist(uuid, uuid, date);
drop function if exists public.licao_virar_item(uuid, uuid, jsonb);
drop function if exists public.contar_pendencias_processo(uuid);
drop function if exists public.recalcular_pendencias_processo(uuid);
drop function if exists public.avaliar_condicao_item(uuid, public.condicao_item_checklist);
drop function if exists public.decidir_inspecao(uuid, text, text);
drop index if exists public.uq_processo_checklist_item_modelo;
