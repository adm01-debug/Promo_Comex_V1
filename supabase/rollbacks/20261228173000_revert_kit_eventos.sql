-- Reversao de 20261228173000_kit_eventos.sql (E022).
-- Ordem obrigatoria: gatilho -> views -> funcoes -> tabelas. As views dependem
-- das tabelas e as funcoes tambem; dropar tabela primeiro para no meio do caminho.
-- As assinaturas sao as completas (sem os defaults): com defaults o drop nao casa.

-- O gatilho da inbox depende de evento_inbox_ao_receber(): sai antes das views.
begin;

drop trigger if exists trg_evento_inbox_processar on public.evento_inbox;

drop view if exists public.evento_rota_saude;
drop view if exists public.evento_rota_entrada;
drop view if exists public.evento_fila_motivos;
drop view if exists public.evento_fila_saude;
drop view if exists public.evento_inbox_sem_tratador;

drop function if exists public.eventos_rota_testar(text, text);
drop function if exists public.eventos_destino_ativar(text, boolean);
drop function if exists public.eventos_destino_salvar(text, text, text[], text, boolean, integer);
drop function if exists public.eventos_segredo_destino(text);
drop function if exists public.eventos_cron_valido(text);
drop function if exists public.eventos_republicar_sem_destino(text, integer);
drop function if exists public.eventos_reenviar_janela(text, timestamptz, timestamptz);
drop function if exists public.eventos_reprocessar_sem_tratador(text, timestamptz, integer);
drop function if exists public.eventos_reprocessar_entrada(uuid);
drop function if exists public.eventos_reenfileirar(uuid, text);
drop function if exists public.evento_inbox_ao_receber();
drop function if exists public.evento_inbox_processar(uuid, text);
drop function if exists public.eventos_receber(uuid, text, text, timestamptz, jsonb, jsonb, text);
drop function if exists public.eventos_finalizar(uuid, text, boolean, text);
drop function if exists public.eventos_reservar_lote(integer);
drop function if exists public.eventos_publicar(text, text, jsonb, jsonb, text, integer);

drop table if exists public.contratos_produzidos;
drop table if exists public.evento_inbox_erros;
drop table if exists public.evento_publicacao_falha;
drop table if exists public.evento_inbox;
drop table if exists public.outbox_entregas;
drop table if exists public.outbox;
drop table if exists public.evento_destinos;

commit;
