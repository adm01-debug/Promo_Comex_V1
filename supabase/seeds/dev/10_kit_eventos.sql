-- E022: destino de laco do ambiente local.
--
-- O Comex publica eventos para si mesmo e a edge `eventos-inbox` recebe. O endereco
-- muda por ambiente e por isso NAO entra em migracao: here so existe o destino do
-- banco local. Em producao os destinos sao cadastrados na E294.
--
-- `segredo_env` guarda so o NOME da variavel que tem o segredo (padrao do contrato:
-- PROMO_EVENTOS_<DESTINO>), nunca o segredo.

select public.eventos_destino_salvar(
  'comex',
  'http://127.0.0.1:54321/functions/v1/eventos-inbox',
  array['kit.rota.teste'],
  'PROMO_EVENTOS_COMEX'
);