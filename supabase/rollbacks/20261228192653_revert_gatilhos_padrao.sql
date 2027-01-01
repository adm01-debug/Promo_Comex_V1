-- Reversão da E017. Só rodar em banco sem dado de produção; com dado,
-- pedir decisão do dono. Os gatilhos trg_<tabela>_updated_at caem junto com a
-- função (dependência), por isso a ordem: função primeiro não funciona.
-- Desligue os gatilhos das tabelas antes, se houver tabela usando a função.
begin;

drop function if exists public.comex_marcar_atualizacao();

commit;
