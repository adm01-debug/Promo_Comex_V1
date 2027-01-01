# Serviços externos — quem é cada um, para que serve e qual variável configura

Ler antes de mexer em edge que fale com fora ou em configuração de ambiente. **Só nome de variável, nunca
valor**; valor vive em `supabase secrets` (edge) ou secret do GitHub; `VITE_*` é público e vai no bundle.
A fonte de nomes é `.env.example`; a classificação de cada variável em `supabase/functions/_shared` e
`docs/operacao/cofre_de_segredos.md`.

**Regra comum:** serviço cuja variável não está configurada aparece como "não configurada" na tela e o
resto do sistema funciona. Nenhum segredo no repositório, em log ou em resposta.

## Tabela de serviços

| Serviço | Para que serve | Variáveis |
| --- | --- | --- |
| Supabase (front) | URL e chave pública do projeto para o navegador | `VITE_SUPABASE_URL`, `VITE_SUPABASE_PUBLISHABLE_KEY` |
| Supabase (edge/funções) | Chave de serviço, conexão direta e chamadas entre funções | `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_URL` |
| Aplicação (geral) | Nome, ambiente, CORS, endereço público, cron e modo de debug | `VITE_APP_NAME`, `VITE_APP_ENV`, `VITE_ENABLE_DEBUG`, `ALLOWED_ORIGINS`, `APP_URL`, `CRON_SECRET` |
| Sentry | Monitoramento de erros do front e da borda | `VITE_SENTRY_DSN`, `SENTRY_DSN_EDGE` |
| Mapa | Estilo do mapa (front) | `VITE_MAPA_ESTILO_URL` |
| Resend | Envio de e-mail de alerta | `RESEND_API_KEY`, `ALERT_EMAIL_FROM` |
| Zapp | Mensagem para pessoa ou grupo no WhatsApp (inclusive grupo do Comex) | `ZAPP_MENSAGENS_URL`, `ZAPP_MENSAGENS_SECRET`, `ZAPP_GRUPO_COMEX` |
| DeepSeek | Leitura assistida de documento e sugestão de classificação (IA; teto de gasto) | `DEEPSEEK_API_KEY`, `IA_MODELO_TEXTO` (padrão `deepseek-flash`), `IA_TETO_USD_MES` |
| Logcomex (Logmanager) | Coleta de embarques e webhook de andamento | `LOGCOMEX_LOGMANAGER_BASE_URL`, `LOGCOMEX_LOGMANAGER_CLIENT_SECRET`, `LOGCOMEX_WEBHOOK_SECRET` |
| Logcomex (BI) | Consulta de produto, assinatura e NCM | `LOGCOMEX_BI_API_KEY`, `LOGCOMEX_BI_PRODUCT_SIGNATURE`, `LOGCOMEX_NCM_API_KEY` |
| Logcomex (agente) | Coleta pelo agente de extração | `LOGCOMEX_AGENTE_API_KEY`, `LOGCOMEX_AGENTE_ID` |
| Won.dev | Fonte de embarque | `WONDEV_API_KEY` |
| Trademo | Fonte de embarque | `TRADEMO_API_KEY` |
| Agregador de rastreio | Posição e status do contêiner/embarque | `RASTREIO_BASE_URL`, `RASTREIO_API_KEY`, `RASTREIO_WEBHOOK_SECRET` |
| Portal Único (Siscomex) | Situação e dados de declaração de importação | `PORTAL_UNICO_AMBIENTE`, `PORTAL_UNICO_CLIENT_ID`, `PORTAL_UNICO_CLIENT_SECRET`, `PORTAL_UNICO_ROLE_TYPE` |
| Comtrade (ONU) | Estatística de comércio e série de preço de referência por NCM | `COMTRADE_API_KEY` |
| Apify | Coleta de anúncio em marketplace para preço de referência | `APIFY_TOKEN` |
| Gifts (Gestão de Produtos) | Leitura do catálogo e proposta de revisão de NCM (credencial própria) | `GIFTS_LEITURA_URL`, `GIFTS_LEITURA_KEY` |
| Kit promo-tarefas (eventos) | Publicação e webhook de eventos internos do kit | `PROMO_EVENTOS_CRON_SECRET`, `PROMO_EVENTOS_WEBHOOK_SECRETS`, `PROMO_EVENTOS_<DESTINO>`, `PROMO_EVENTOS_CONTRATO`, `PROMO_EVENTOS_ENVELOPE` |
| Kit promo-tarefas (tarefas) | Webhook de criação/atualização de tarefa | `PROMO_TAREFAS_WEBHOOK_SECRETS` |

## Segredos guardados no banco (Vault)

| Nome | Para que serve |
| --- | --- |
| `DADOS_BANCARIOS_CHAVE` | Cifra a conta bancária do fornecedor (`cifrar_conta`/`decifrar_conta`); ver `docs/agentes/regras-dominio.md` |
| `LINK_PUBLICO_PEPPER` | Sifra/deriva o link público (nele, nenhum dado sensível aparece) |
| `edge_invoke_service_key` | Chave usada por gatilho de banco para chamar a função de borda |

## Configuração no banco, não em variável

- Teto de gasto com IA por mês: `configuracao_sistema.teto_ia_usd_mes` (DEC-13); a variável
  `IA_TETO_USD_MES` é o valor inicial.
- `alcada_pagamento_usd` e `recebimento_modo` são linhas de `configuracao_sistema` (ver
  `plano/contrato/regras_complementares.md`).
- Regra de domínio: nenhuma fonte externa nova entra sem variável documentada aqui e sem a regra "não
  configurada → o resto funciona". Não existe endereço de painel com chave em documentação nem em código.
