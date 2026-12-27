# F03 — Banco: tabelas de referência

Esta fase cria as 23 tabelas de `plano/contrato/dados_02_referencia.md` e a função `parametro_fiscal_vigente`. Elas guardam o conhecimento fixo do setor: países, estados, moedas e cotações, incoterms, unidades de medida, portos e terminais, tipos de contêiner, rotas, tarifas de terminal, feriados, NCM, tributos, alíquotas, ICMS por estado, parâmetros fiscais, regimes tributários, órgãos anuentes, exigências por NCM, medidas de defesa comercial, benefícios fiscais estaduais, tipos de documento e categorias de custo. Antes de começar precisam estar concluídas: E010 (testes de banco), E016 (extensões), E017 (modelo de migração e gatilho padrão de `updated_at` e autoria), E019 (papéis e `app_role`) e E025 (funções de autorização `comex_papel_em`, `comex_edita_financeiro` e `comex_pode_configurar`). No fim da fase, as 23 tabelas existem sem `tenant_id`, com RLS ligada, leitura para todo usuário autenticado e escrita conforme o grupo de `plano/contrato/permissoes.md`, e oito cargas pequenas estão feitas: 249 países, 27 unidades da federação, 5 moedas, 11 incoterms, 15 unidades de medida, 5 tipos de contêiner, 12 tributos e 6 órgãos anuentes. As cargas grandes ficam fora: são das etapas E210 a E220 e dos conectores E235 a E245.

Como conferir a fase inteira: `supabase db reset` termina sem erro; `npm run teste:banco` passa em todos os arquivos de teste desta fase; e a consulta abaixo, rodada no banco local (endereço em `supabase status`), devolve 23 linhas, todas com `rls = true` e `politicas = 3`.

```sql
select c.relname as tabela, c.relrowsecurity as rls,
       (select count(*) from pg_policies p
         where p.schemaname = 'public' and p.tablename = c.relname) as politicas
from pg_class c join pg_namespace n on n.oid = c.relnamespace
where n.nspname = 'public' and c.relkind = 'r' and c.relname in (
  'pais','uf','moeda','cotacao_moeda','incoterm','unidade_medida','local_logistico','tipo_conteiner',
  'rota_logistica','tarifa_local','feriado','ncm','tributo','ncm_aliquota','icms_uf','parametro_fiscal',
  'regime_tributario','orgao_anuente','ncm_exigencia','medida_defesa_comercial','beneficio_fiscal_uf',
  'documento_tipo','custo_categoria')
order by 1;
```

Contrato desta fase: `plano/contrato/dados_02_referencia.md` (tabelas e domínios), `plano/contrato/dados_00_convencoes.md` (colunas padrão, nomes, ordem dos blocos da migração), `plano/contrato/permissoes.md` (grupos G01, G02 e G10), `plano/contrato/fks_tardias.md` (colunas que nascem sem chave estrangeira) e `plano/contrato/motor_de_custo.md` (seções 3.7 e 6, para entender como o cálculo lê estas tabelas).

Regras comuns da fase. Valem para todas as etapas abaixo; cada etapa cita só o que é próprio dela.

1. **Migração.** Um arquivo por etapa, criado a partir do modelo de migração da E017 (o caminho do modelo está na linha da E017 em `PROGRESSO.md`), na ordem de blocos de `plano/contrato/dados_00_convencoes.md`, seção 6. A estrutura do molde está descrita em `pesquisa/08_padroes_do_ecossistema.md`, seção 9.8. Tudo idempotente; restrição criada dentro do `CREATE TABLE` ou em bloco `DO` que consulta `pg_constraint` antes (não existe `ADD CONSTRAINT IF NOT EXISTS`).
2. **Colunas.** `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`; as colunas do contrato, na ordem do contrato; as três colunas de cancelamento (regra 3); `created_at`, `updated_at`, `created_by`, `updated_by`. Nenhuma tabela desta fase tem `tenant_id`: são `[PADRAO SEM TENANT]`.
3. **Cancelamento.** `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, como mandam `dados_00_convencoes.md` (seção 3) e a regra geral 2 de `permissoes.md`, com a restrição `ck_<tabela>_cancelamento CHECK (cancelado_em IS NULL OR nullif(btrim(motivo_cancelamento), '') IS NOT NULL)`. Cancelar é um `UPDATE` que grava as três colunas. Não crie política nem `GRANT` de `DELETE`.
4. **Domínios.** Coluna marcada `CK dom(x)` vira `CHECK` com nome `ck_<tabela>_<coluna>` e os valores copiados do bloco `### dominio: x` do contrato. Não redigite a lista de memória.
5. **Chaves estrangeiras.** Nome `fk_<tabela>_<coluna>`, `ON DELETE RESTRICT`. Crie índice `idx_<tabela>_<coluna>` em toda coluna de chave estrangeira que não seja a primeira coluna de outro índice ou restrição única da tabela (evita o apontamento de chave sem índice na E206).
6. **Gatilho.** Só o gatilho padrão de `updated_at` e autoria da E017 (`trg_<tabela>_updated_at`). Não há `a_fill_tenant_id` nesta fase.
7. **Permissões.** Na mesma migração: `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`; `REVOKE ALL ON public.<tabela> FROM PUBLIC, anon, authenticated` (o Supabase concede privilégios por padrão em tabela nova); `GRANT SELECT, INSERT, UPDATE ON public.<tabela> TO authenticated`; `GRANT ALL ON public.<tabela> TO service_role`; e três políticas, sempre com `DROP POLICY IF EXISTS` antes. Modelo:

```sql
-- leitura: todo usuário autenticado (G01, G02 e G10)
create policy <tabela>_leitura_autenticados on public.<tabela>
  for select to authenticated using (true);

-- G01: só administrador cria, altera e cancela
create policy <tabela>_insere_administrador on public.<tabela>
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));
create policy <tabela>_altera_administrador on public.<tabela>
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

-- G02: administrador e financeiro criam e alteram; só administrador cancela
create policy <tabela>_insere_fiscal on public.<tabela>
  for insert to authenticated
  with check ((select public.comex_edita_financeiro())
    and (cancelado_em is null or (select public.comex_papel_em(array['admin']::public.app_role[]))));
create policy <tabela>_altera_fiscal on public.<tabela>
  for update to authenticated
  using ((select public.comex_edita_financeiro())
    and (cancelado_em is null or (select public.comex_papel_em(array['admin']::public.app_role[]))))
  with check ((select public.comex_edita_financeiro())
    and (cancelado_em is null or (select public.comex_papel_em(array['admin']::public.app_role[]))));

-- G10: igual ao G02, trocando comex_edita_financeiro() por comex_pode_configurar()
-- e os nomes para <tabela>_insere_configurador e <tabela>_altera_configurador
```

8. **Cargas.** A carga pequena pedida no título da etapa vai dentro da própria migração, depois das políticas e antes da prova, com `INSERT ... ON CONFLICT (<coluna única>) DO NOTHING`, para repetir sem duplicar e sem desfazer ajuste feito depois pelo administrador. O molde faz o mesmo com a semente do quadro de tarefas (`pesquisa/08_padroes_do_ecossistema.md`, seção 9.2).
9. **Prova.** O bloco `DO $prova$` do fim levanta exceção se faltar tabela, se a RLS estiver desligada, se o número de políticas for diferente de 3, se faltar o gatilho ou se faltar alguma linha da carga (conte pelos códigos carregados, não pelo total da tabela).
10. **Teste pgTAP.** Um arquivo por etapa em `supabase/tests/`, dentro de `BEGIN ... ROLLBACK`. Cobre estrutura, restrições (caso feliz e ao menos duas recusas), carga, recusa do papel `anon` (`42501`) e recusa de `INSERT` por usuário autenticado sem papel (`SET LOCAL ROLE authenticated` com `request.jwt.claims` de um `sub` aleatório, erro `42501`). Use códigos de teste que não existem em carga nenhuma (`ZZ`, `XTS`, `TESTE_...`) e confira a carga pelos códigos carregados, sem contar o total da tabela: etapas posteriores acrescentam linhas (a E235 traz mais uma moeda; a E213 e a E237, mais órgãos). O teste papel a papel é da E198.

### E041 — Criar pais e uf, com carga de países (ISO) e das 27 unidades da federação
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabelas `pais` e `uf` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_pais_uf.sql`, `supabase/rollbacks/<carimbo>_revert_pais_uf.sql`, `supabase/tests/pais_uf.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração a partir do modelo da E017 e, nela, as tabelas `pais` e `uf` com as colunas do contrato, na ordem, mais as colunas das regras comuns 2 e 3 (início deste arquivo).
2. Em `pais`, crie `uq_pais_codigo_iso2`, `uq_pais_codigo_iso3`, `ck_pais_codigo_iso2` (`codigo_iso2 ~ '^[A-Z]{2}$'`) e `ck_pais_codigo_iso3` (`codigo_iso3 ~ '^[A-Z]{3}$'`).
3. Em `uf`, crie `uq_uf_sigla`, `uq_uf_codigo_ibge`, `ck_uf_sigla` (`sigla ~ '^[A-Z]{2}$'`), `ck_uf_codigo_ibge` (`codigo_ibge ~ '^[0-9]{2}$'`) e `ck_uf_regiao` (`regiao IN ('Norte','Nordeste','Centro-Oeste','Sudeste','Sul')`).
4. Comente tabelas e colunas, ligue o gatilho padrão de `updated_at` nas duas, ligue a RLS, aplique `REVOKE` e `GRANT` e crie em cada tabela as três políticas do G01 (regra comum 7).
5. Carregue `pais` com as 249 linhas do "Anexo A — Países" (fim deste arquivo), no formato `codigo_iso2;codigo_iso3;nome_pt;nome_en`, com `ON CONFLICT (codigo_iso2) DO NOTHING`.
6. Carregue `uf` com as 27 linhas da lista abaixo, com `ON CONFLICT (sigla) DO NOTHING`.
7. Feche com o bloco de prova: duas tabelas, RLS ligada, 3 políticas em cada, 249 linhas em `pais` e 27 em `uf`.
8. Escreva a reversão e o teste pgTAP.

**Detalhes que não podem faltar**
- Lista das unidades da federação, no formato `sigla;nome;regiao;codigo_ibge`:

```
AC;Acre;Norte;12
AL;Alagoas;Nordeste;27
AP;Amapá;Norte;16
AM;Amazonas;Norte;13
BA;Bahia;Nordeste;29
CE;Ceará;Nordeste;23
DF;Distrito Federal;Centro-Oeste;53
ES;Espírito Santo;Sudeste;32
GO;Goiás;Centro-Oeste;52
MA;Maranhão;Nordeste;21
MT;Mato Grosso;Centro-Oeste;51
MS;Mato Grosso do Sul;Centro-Oeste;50
MG;Minas Gerais;Sudeste;31
PA;Pará;Norte;15
PB;Paraíba;Nordeste;25
PR;Paraná;Sul;41
PE;Pernambuco;Nordeste;26
PI;Piauí;Nordeste;22
RJ;Rio de Janeiro;Sudeste;33
RN;Rio Grande do Norte;Nordeste;24
RS;Rio Grande do Sul;Sul;43
RO;Rondônia;Norte;11
RR;Roraima;Norte;14
SC;Santa Catarina;Sul;42
SP;São Paulo;Sudeste;35
SE;Sergipe;Nordeste;28
TO;Tocantins;Norte;17
```

- Em `pais`, preencha `nome_local` só na China (`中国`, o exemplo do contrato). Todos entram com `ativo = true`.
- `codigo_bacen` fica nulo na carga. A pesquisa só registra o código que o Comex Stat usa para China (`160`) e Índia (`361`) (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 8) e não confirma que é o código do Banco Central. `acordo_preferencial` fica `false` em todos: a pesquisa não traz a lista de acordos. Registre as duas pendências em `PROGRESSO.md`, seção "Achados", para o administrador preencher pela tela `/cadastros/tabelas` (E445).
- Antes de gravar, confira dez códigos do Anexo A contra a coluna `Country` do espelho do UN/LOCODE citado em `pesquisa/07_fontes_gratuitas_e_apis.md` (item D5). Divergência entra na PR.
- O nome `Côte d'Ivoire` tem apóstrofo: dobre a aspa no SQL (`'Côte d''Ivoire'`).
- Escrita só de administrador; nenhum acesso para `anon`; nenhuma política de `DELETE`.

**Pronto quando**
- [ ] `select count(*) from public.pais` devolve 249 e `select count(*) from public.uf` devolve 27.
- [ ] `pais` tem `BR`/`BRA`, `CN`/`CHN`, `IN`/`IND` e `HK`/`HKG`; `uf` tem `SP` com `codigo_ibge = '35'`.
- [ ] As duas tabelas têm RLS ligada, 3 políticas e nenhuma de `DELETE`.
- [ ] Aplicar a migração duas vezes não duplica linha nem dá erro.
- [ ] O teste recusa `codigo_iso2` repetido (`23505`), `sigla` com três letras (`23514`) e cancelamento sem motivo (`23514`).
- [ ] O teste prova que usuário autenticado sem papel lê as duas tabelas e não insere (`42501`).

**Como verificar**
Rode `supabase db reset` (termina sem erro) e `npm run teste:banco` (o arquivo `pais_uf.test.sql` passa). No banco local:

```sql
select (select count(*) from public.pais) as paises,
       (select count(*) from public.uf) as ufs,
       (select nome_pt from public.pais where codigo_iso2 = 'CN') as china,
       (select count(distinct regiao) from public.uf) as regioes;
-- esperado: 249 | 27 | China | 5
```

**Não fazer**
- Não crie `tenant_id` nem política de empresa: estas tabelas são compartilhadas.
- Não carregue portos, aeroportos ou cidades: é da E210 e da E244.
- Não preencha `codigo_bacen` nem `acordo_preferencial` de memória.

### E042 — Criar moeda e cotacao_moeda, com carga das moedas USD, CNY, INR, EUR e BRL
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabelas `moeda` e `cotacao_moeda` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_moeda_cotacao_moeda.sql`, `supabase/rollbacks/<carimbo>_revert_moeda_cotacao_moeda.sql`, `supabase/tests/moeda_cotacao_moeda.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com as tabelas `moeda` e `cotacao_moeda`, nesta ordem, com as colunas do contrato e as das regras comuns 2 e 3.
2. Em `moeda`, crie `uq_moeda_codigo`, `ck_moeda_codigo` (`codigo ~ '^[A-Z]{3}$'`) e `ck_moeda_casas_decimais` (`casas_decimais BETWEEN 0 AND 4`).
3. Em `cotacao_moeda`, crie `fk_cotacao_moeda_moeda_id`, a restrição única `uq_cotacao_moeda_moeda_data_fonte_boletim` em `(moeda_id, data, fonte, tipo_boletim)`, o índice `idx_cotacao_moeda_data` em `(data DESC)` e `ck_cotacao_moeda_taxas` (`taxa_compra > 0 AND taxa_venda > 0`).
4. Comente tabelas e colunas. No comentário de `cotacao_moeda`, escreva que a taxa é em reais por uma unidade da moeda.
5. Ligue o gatilho padrão, a RLS, `REVOKE`, `GRANT` e as três políticas do G01 em cada tabela.
6. Carregue as 5 moedas da lista abaixo com `ON CONFLICT (codigo) DO NOTHING`.
7. Bloco de prova: duas tabelas, RLS, 3 políticas em cada e as 5 moedas da lista presentes.
8. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Carga de `moeda`, no formato `codigo;nome;simbolo;codigo_bcb;casas_decimais`:

```
USD;Dólar dos Estados Unidos;US$;220;2
CNY;Yuan chinês (renminbi);CN¥;795;2
INR;Rúpia indiana;₹;860;2
EUR;Euro;€;978;2
BRL;Real brasileiro;R$;;2
```

- Os códigos `220`, `795`, `860` e `978` são a segunda coluna do arquivo diário de fechamento do Banco Central, lidos nas linhas reais de 23/12/2026 em `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 7.2. `BRL` fica com `codigo_bcb` nulo: é a moeda de referência e não aparece no arquivo.
- `cotacao_moeda` nasce vazia. Quem grava é o conector da E235, com `service_role`, que não passa pela RLS. O administrador pode corrigir uma linha pela política do G01.
- `tipo_boletim` e `fonte` ficam texto livre com os padrões do contrato (`'fechamento'` e `'bcb_ptax'`). Não crie `CHECK` de lista: o conector grava o câmbio de reserva com fonte própria.
- `BRL` não tem linha em `cotacao_moeda`. Dia sem expediente não tem linha: quem consulta recua até a última data existente (`ORDER BY data DESC LIMIT 1`).
- A restrição única de quatro colunas é a chave de idempotência do conector: gravar a mesma data duas vezes não duplica.

**Pronto quando**
- [ ] `moeda` tem `USD`, `CNY`, `INR`, `EUR` e `BRL`, com `codigo_bcb` igual à lista. O teste confere as cinco pelo código, sem contar o total.
- [ ] `cotacao_moeda` existe, sem linha criada por esta etapa, com a restrição única de quatro colunas e o índice por data.
- [ ] O teste insere a cotação de teste `USD`, `2026-12-23`, compra `5.656200`, venda `5.656800` e lê os valores com seis casas.
- [ ] O teste recusa a mesma `(moeda_id, data, fonte, tipo_boletim)` duas vezes (`23505`), taxa zero (`23514`) e `moeda_id` inexistente (`23503`).
- [ ] RLS ligada e 3 políticas em cada tabela; `anon` recebe `42501`.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `moeda_cotacao_moeda.test.sql` verde). No banco local:

```sql
select string_agg(codigo || '=' || coalesce(codigo_bcb, '-'), ', ' order by codigo)
from public.moeda where codigo in ('USD', 'CNY', 'INR', 'EUR', 'BRL');
-- esperado: BRL=-, CNY=795, EUR=978, INR=860, USD=220
select count(*) from public.cotacao_moeda;
-- esperado: 0 logo depois desta etapa (o conector da E235 passa a gravar)
```

**Não fazer**
- Não carregue cotação nenhuma nem crie rotina de câmbio: é da E235.
- Não acrescente outras moedas (o dólar de Hong Kong entra com a E235).
- Não guarde paridade contra o dólar: o contrato só tem taxa contra o real.

### E043 — Criar incoterm, com carga dos 11 termos de 2020 e a matriz de responsabilidades
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `incoterm` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_incoterm.sql`, `supabase/rollbacks/<carimbo>_revert_incoterm.sql`, `supabase/tests/incoterm.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `incoterm`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `uq_incoterm_codigo`, `ck_incoterm_codigo` (`codigo ~ '^[A-Z]{3}$'`), as três restrições de lista do contrato (`ck_incoterm_frete_por_conta`, `ck_incoterm_seguro_por_conta`, `ck_incoterm_desembaraco_exportacao`) e `ck_incoterm_responsabilidades` (`jsonb_typeof(responsabilidades) = 'object'`).
3. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
4. Carregue os 11 termos da tabela 1 abaixo, com `ON CONFLICT (codigo) DO NOTHING`, `versao = '2020'` e a coluna `orientacao_md` da lista 3.
5. Monte `responsabilidades` de cada termo com as 11 chaves da tabela 2; cada valor é `'vendedor'` ou `'comprador'`.
6. Marque `recomendado = true` só em `FOB` e `FCA`.
7. Bloco de prova: tabela, RLS, 3 políticas, 11 linhas, 2 recomendadas, toda linha com 11 chaves em `responsabilidades`.
8. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Tabela 1, colunas principais (V = `vendedor`, C = `comprador`, N = `nenhum_obrigado`):

| `ordem` | `codigo` | `nome` | `so_aquaviario` | `frete_por_conta` | `seguro_por_conta` | `desembaraco_exportacao` | `transferencia_risco` |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | EXW | Ex Works | false | C | C | C | No estabelecimento do vendedor, com a mercadoria à disposição, sem carregar |
| 2 | FCA | Free Carrier | false | C | C | V | Na entrega ao transportador indicado pelo comprador, no local nomeado |
| 3 | FAS | Free Alongside Ship | true | C | C | V | Ao lado do navio, no porto de embarque |
| 4 | FOB | Free on Board | true | C | C | V | A bordo do navio, no porto de embarque |
| 5 | CFR | Cost and Freight | true | V | C | V | A bordo do navio, no porto de embarque |
| 6 | CIF | Cost, Insurance and Freight | true | V | V | V | A bordo do navio, no porto de embarque |
| 7 | CPT | Carriage Paid To | false | V | C | V | Na entrega ao primeiro transportador, na origem |
| 8 | CIP | Carriage and Insurance Paid To | false | V | V | V | Na entrega ao primeiro transportador, na origem |
| 9 | DAP | Delivered at Place | false | V | N | V | No local de destino nomeado, antes de descarregar |
| 10 | DPU | Delivered at Place Unloaded | false | V | N | V | No local de destino nomeado, depois de descarregada |
| 11 | DDP | Delivered Duty Paid | false | V | N | V | No local de destino nomeado, com a importação desembaraçada, antes de descarregar |

- Tabela 2, chaves de `responsabilidades` e quem paga, na ordem EXW, FCA, FAS, FOB, CFR, CIF, CPT, CIP, DAP, DPU, DDP:

| Chave | EXW | FCA | FAS | FOB | CFR | CIF | CPT | CIP | DAP | DPU | DDP |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `carregamento_na_origem` | C | V | V | V | V | V | V | V | V | V | V |
| `transporte_ate_o_embarque` | C | V | V | V | V | V | V | V | V | V | V |
| `desembaraco_exportacao` | C | V | V | V | V | V | V | V | V | V | V |
| `despesas_terminal_origem` | C | C | V | V | V | V | V | V | V | V | V |
| `embarque_no_transporte_principal` | C | C | C | V | V | V | V | V | V | V | V |
| `frete_internacional` | C | C | C | C | V | V | V | V | V | V | V |
| `seguro_internacional` | C | C | C | C | C | V | C | V | V | V | V |
| `despesas_terminal_destino` | C | C | C | C | C | C | V | V | V | V | V |
| `desembaraco_importacao_e_tributos` | C | C | C | C | C | C | C | C | C | C | V |
| `transporte_ate_o_destino_final` | C | C | C | C | C | C | V | V | V | V | V |
| `descarga_no_destino` | C | C | C | C | C | C | C | C | C | V | C |

- Lista 3, `orientacao_md` (texto de `pesquisa/06_riscos_conformidade_glossario.md`, seções 3 e 9): EXW: "Comprador retira na fábrica e assume tudo, inclusive a exportação na origem. Só com agente de carga forte na origem." · FCA: "Vendedor entrega ao transportador indicado. Termo adequado a contêiner e a aéreo." · FAS: "Vendedor entrega ao lado do navio; embarque, frete e seguro são do comprador." · FOB: "Vendedor entrega a bordo na origem. Com agente de carga próprio é o ponto de partida: frete visível e controle do embarque." · CFR: "Vendedor paga o frete marítimo. Tira do importador o controle do agente e das taxas de destino." · CIF: "CFR mais seguro básico. Tira do importador o controle do agente e das taxas de destino; avaliar seguro complementar." · CPT: "Frete pago até o destino, em qualquer modal." · CIP: "CPT mais seguro amplo." · DAP: "Entrega no destino, sem desembaraço de importação: importação e tributos são do comprador." · DPU: "Entrega no destino já descarregada." · DDP: "Vendedor entrega com tributos pagos. Não serve à importação formal por CNPJ brasileiro."
- `seguro_por_conta`: `vendedor` só onde a regra obriga (CIF e CIP); `comprador` onde o risco do transporte principal é do comprador (EXW, FCA, FAS, FOB, CFR, CPT); `nenhum_obrigado` em DAP, DPU e DDP, em que o risco até o destino é do vendedor.
- Em CPT e CIP, as chaves `despesas_terminal_destino` e `transporte_ate_o_destino_final` valem até o local nomeado no contrato; escreva isso no comentário da coluna `responsabilidades`.
- A pesquisa traz a tabela de cinco termos (EXW, FOB, CFR, CIF, DAP) e o glossário de dez; FAS e as demais células seguem a publicação Incoterms 2020. Confira a tabela 2 com a página da DHL citada na seção 3 da pesquisa 06 antes de gravar; divergência vai na PR.
- O simulador usa `frete_por_conta` e `seguro_por_conta` para saber se frete e seguro já estão no preço; a tela `/ferramentas/incoterms` (E433) lê `responsabilidades` para montar `MatrizResponsabilidades`.

**Pronto quando**
- [ ] `incoterm` tem 11 linhas, uma por código da tabela 1, todas com `versao = '2020'`.
- [ ] Só `FOB` e `FCA` têm `recomendado = true`.
- [ ] `so_aquaviario = true` em `FAS`, `FOB`, `CFR` e `CIF`, e só neles.
- [ ] Toda linha tem as 11 chaves da tabela 2 em `responsabilidades`, só com `vendedor` ou `comprador`.
- [ ] O teste recusa `frete_por_conta = 'ambos'` (`23514`), código repetido (`23505`) e `responsabilidades` que não é objeto (`23514`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `incoterm.test.sql` verde). No banco local:

```sql
select count(*) as total,
       count(*) filter (where recomendado) as recomendados,
       count(*) filter (where so_aquaviario) as aquaviarios,
       count(*) filter (where frete_por_conta = 'vendedor') as frete_vendedor,
       count(*) filter (where (select count(*) from jsonb_object_keys(responsabilidades)) = 11) as com_matriz
from public.incoterm;
-- esperado: 11 | 2 | 4 | 7 | 11
select responsabilidades ->> 'frete_internacional' from public.incoterm where codigo = 'FOB';
-- esperado: comprador
```

**Não fazer**
- Não crie termos fora dos 11 de 2020 (DAT, DAF e outros antigos).
- Não construa a tela de comparação: é da E433.
- Não troque as chaves de `responsabilidades`: a tela e as dicas leem exatamente estes nomes.

### E044 — Criar unidade_medida, com carga
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `unidade_medida` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_unidade_medida.sql`, `supabase/rollbacks/<carimbo>_revert_unidade_medida.sql`, `supabase/tests/unidade_medida.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `unidade_medida`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `uq_unidade_medida_codigo`, `ck_unidade_medida_codigo` (`codigo ~ '^[A-Z0-9]{1,6}$'`), `ck_unidade_medida_tipo` (lista do contrato: `quantidade`, `peso`, `volume`, `comprimento`) e `ck_unidade_medida_fator` (`fator_para_base IS NULL OR fator_para_base > 0`).
3. Comente tabela e colunas. No comentário de `fator_para_base`, escreva a base de cada tipo: `UN` para quantidade, `KG` para peso, `M3` para volume, `M` para comprimento.
4. Ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
5. Carregue as 15 unidades da lista abaixo, com `ON CONFLICT (codigo) DO NOTHING`.
6. Bloco de prova: tabela, RLS, 3 políticas e 15 linhas.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Carga, no formato `codigo;nome;tipo;fator_para_base` (vazio = nulo):

```
UN;Unidade;quantidade;1
PC;Peça;quantidade;1
PAR;Par;quantidade;2
DZ;Dúzia;quantidade;12
CT;Cento;quantidade;100
MIL;Milheiro;quantidade;1000
CX;Caixa;quantidade;
JG;Jogo;quantidade;
KG;Quilograma;peso;1
G;Grama;peso;0.001
T;Tonelada;peso;1000
M3;Metro cúbico;volume;1
L;Litro;volume;0.001
M;Metro;comprimento;1
CM;Centímetro;comprimento;0.01
```

- `fator_para_base` converte para a base do tipo: quantidade na unidade × fator = quantidade na base. `CX` e `JG` ficam com fator nulo, porque dependem do produto (`produto.unidades_por_caixa`, E068).
- `codigo_siscomex` fica nulo em todas as linhas. A pesquisa só mostra o nome da unidade estatística que o Comex Stat devolve (`"NUMERO (UNIDADE)"`, em `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 8), não a tabela de códigos. Registre a pendência em `PROGRESSO.md`, seção "Achados"; o preenchimento é feito depois de conferir a tabela oficial de unidades do Siscomex.
- O domínio de `tipo` não tem área. Não carregue metro quadrado.
- Estas unidades servem a `produto.unidade_id`, a itens de pedido, de processo e de declaração. O peso do produto continua em gramas e o da caixa em quilos, em colunas próprias.

**Pronto quando**
- [ ] `unidade_medida` tem 15 linhas, com os códigos da lista.
- [ ] `UN`, `KG`, `M3` e `M` têm `fator_para_base = 1`: são a base de cada tipo.
- [ ] `CX` e `JG` têm `fator_para_base` nulo; `codigo_siscomex` é nulo em todas.
- [ ] O teste recusa `tipo = 'area'` (`23514`), fator zero (`23514`) e código repetido (`23505`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `unidade_medida.test.sql` verde). No banco local:

```sql
select tipo, count(*) from public.unidade_medida group by tipo order by tipo;
-- esperado: comprimento 2 | peso 3 | quantidade 8 | volume 2
select fator_para_base from public.unidade_medida where codigo = 'DZ';
-- esperado: 12.00000000
```

**Não fazer**
- Não invente código do Siscomex.
- Não crie função de conversão de unidade: nenhuma está no contrato.

### E045 — Criar local_logistico, com índices de busca
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E041
- **Contrato:** tabela `local_logistico` e domínio `tipo_local_logistico` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_local_logistico.sql`, `supabase/rollbacks/<carimbo>_revert_local_logistico.sql`, `supabase/tests/local_logistico.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `local_logistico`, colunas do contrato e das regras comuns 2 e 3.
2. Crie as chaves estrangeiras `fk_local_logistico_uf_id`, `fk_local_logistico_pais_id` e `fk_local_logistico_pai_id` (a última aponta para a própria tabela).
3. Crie `ck_local_logistico_tipo` (domínio `tipo_local_logistico`), `uq_local_logistico_unlocode`, `ck_local_logistico_unlocode` (`unlocode ~ '^[A-Z]{2}[A-Z0-9]{3}$'`), `ck_local_logistico_pai` (`pai_id IS NULL OR pai_id <> id`) e `ck_local_logistico_coordenadas` (`latitude BETWEEN -90 AND 90` e `longitude BETWEEN -180 AND 180`, quando preenchidas).
4. Crie os índices do contrato: `idx_local_logistico_pais_id_tipo` em `(pais_id, tipo)` e `idx_local_logistico_nome_alternativos`, do tipo GIN, em `(nome_alternativos)`.
5. Crie os índices de apoio às chaves estrangeiras: `idx_local_logistico_uf_id` e `idx_local_logistico_pai_id`.
6. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
7. Bloco de prova: tabela, RLS, 3 políticas, os quatro índices. Sem carga.
8. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- `unlocode` é único e pode ser nulo: terminal, armazém e fábrica não têm código próprio. Exemplos válidos do contrato e da pesquisa: `CNNGB`, `BRSSZ`, `BRPNG`, `BRIOA`, `BRNVT`, `CNYTN`, `INNSA` (`pesquisa/07_fontes_gratuitas_e_apis.md`, item D5).
- Um terminal aponta para o porto pai por `pai_id` (exemplo: BTP e Santos Brasil dentro de Santos). A coluna não é obrigatória, porque porto, aeroporto e cidade não têm pai.
- `nome_alternativos` guarda como o local aparece em BL e em bases de embarque. O índice GIN atende a busca por contenção: `nome_alternativos @> ARRAY['SANTOS']`. O conector e a carga gravam os nomes em maiúsculas, sem acento.
- `uf_id` só se preenche para local no Brasil; o banco não confere isso (um `CHECK` não lê outra tabela). A tela `/cadastros/locais` (E444) valida.
- A tabela nasce vazia. A carga de portos, aeroportos e terminais é da E210 e do conector E244, que grava com `service_role`.
- Escrita por usuário só de administrador (G01). A tela `/cadastros/locais` do contrato cita edição por coordenador: a divergência está nas lacunas deste arquivo; vale `permissoes.md`.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato na ordem, com `nome_alternativos text[]` de padrão `'{}'` e `ativo` de padrão `true`.
- [ ] Os índices `idx_local_logistico_pais_id_tipo` e `idx_local_logistico_nome_alternativos` (GIN) existem.
- [ ] O teste insere um porto (`tipo = 'porto'`, `unlocode = 'ZZTST'`, país de teste) e um terminal com `pai_id` do porto, e acha o porto por `nome_alternativos @> ARRAY['PORTO TESTE']`.
- [ ] O teste recusa `tipo = 'navio'` (`23514`), `unlocode = 'brssz'` em minúsculas (`23514`), `unlocode` repetido (`23505`) e `pai_id` igual ao próprio `id` (`23514`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `local_logistico.test.sql` verde). No banco local:

```sql
select indexname from pg_indexes
where schemaname = 'public' and tablename = 'local_logistico' order by 1;
-- esperado: inclui idx_local_logistico_nome_alternativos, idx_local_logistico_pai_id,
--           idx_local_logistico_pais_id_tipo, idx_local_logistico_uf_id e uq_local_logistico_unlocode
select count(*) from public.local_logistico;
-- esperado: 0 logo depois desta etapa (a carga da E210 preenche)
```

**Não fazer**
- Não carregue porto, aeroporto nem terminal: é da E210 e da E244.
- Não crie índice de semelhança (`pg_trgm`) aqui: o contrato pede só os dois índices acima.
- Não crie `rota_logistica` nem `tarifa_local`: são a E047 e a E048.

### E046 — Criar tipo_conteiner, com carga das medidas úteis
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `tipo_conteiner` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_tipo_conteiner.sql`, `supabase/rollbacks/<carimbo>_revert_tipo_conteiner.sql`, `supabase/tests/tipo_conteiner.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `tipo_conteiner`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `uq_tipo_conteiner_codigo` e `ck_tipo_conteiner_medidas` (toda medida preenchida é maior que zero: `volume_util_m3`, `carga_max_kg`, `tara_kg`, `comprimento_int_m`, `largura_int_m`, `altura_int_m`, `teu`).
3. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
4. Abra as três páginas da Hapag-Lloyd citadas em `pesquisa/05_portos_estados_incentivos.md`, seção 6 (20', 40' e 40' high cube), e copie a tara e as medidas internas de comprimento, largura e altura. Se a página não abrir, deixe essas colunas nulas e registre em `PROGRESSO.md`, seção "Achados".
5. Carregue os 5 tipos da lista abaixo, com `ON CONFLICT (codigo) DO NOTHING`.
6. Bloco de prova: tabela, RLS, 3 políticas e 5 linhas.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Carga, no formato `codigo;descricao;volume_util_m3;carga_max_kg;teu` (vazio = nulo):

```
20DV;Contêiner seco de 20 pés. Na prática carrega cerca de 28 m³ de caixas;33.20;28130;1.0
40DV;Contêiner seco de 40 pés. Na prática carrega cerca de 58 m³ de caixas;67.70;28750;2.0
40HC;Contêiner seco de 40 pés high cube;76.30;28600;2.0
40RF;Contêiner refrigerado de 40 pés (medidas a conferir);;;2.0
LCL;Carga fracionada, sem contêiner próprio;;;
```

- Volume e carga máxima de `20DV`, `40DV` e `40HC` e os volumes práticos de 28 m³ e 58 m³ vêm de `pesquisa/05_portos_estados_incentivos.md`, seção 6. A pesquisa não traz dados do `40RF`: fica sem medidas, com "(medidas a conferir)" na `descricao`.
- `LCL` não é contêiner: existe para a carga fracionada ter um tipo nas cotações de frete e nas simulações. Fica sem medidas e sem `teu`.
- `volume_util_m3` e `carga_max_kg` são os limites usados pela calculadora de contêiner (`/ferramentas/cubagem`, E430) e pelo aviso do motor de custo quando a carga ocupa menos de 70% ou mais de 100% do contêiner (`plano/contrato/motor_de_custo.md`, seção 3.10).
- `tara_kg` e as três medidas internas só entram com valor copiado da fonte. Não estime.

**Pronto quando**
- [ ] `tipo_conteiner` tem 5 linhas: `20DV`, `40DV`, `40HC`, `40RF` e `LCL`.
- [ ] `20DV` tem `volume_util_m3 = 33.20` e `carga_max_kg = 28130`; `40HC` tem `76.30` e `28600`.
- [ ] `40RF` e `LCL` têm volume e carga nulos.
- [ ] A PR diz se a tara e as medidas internas foram copiadas da fonte ou ficaram nulas.
- [ ] O teste recusa código repetido (`23505`) e volume negativo (`23514`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `tipo_conteiner.test.sql` verde). No banco local:

```sql
select codigo, volume_util_m3, carga_max_kg, teu from public.tipo_conteiner order by codigo;
-- esperado: 20DV 33.20 28130 1.0 | 40DV 67.70 28750 2.0 | 40HC 76.30 28600 2.0 | 40RF nulo nulo 2.0 | LCL nulo nulo nulo
```

**Não fazer**
- Não acrescente tipos fora da lista (open top, flat rack, 45 pés): entram pela tela quando houver uso.
- Não construa a calculadora de cubagem: é da E430.

### E047 — Criar rota_logistica
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E045
- **Contrato:** tabela `rota_logistica` e domínio `modal` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`); coluna tardia em `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_rota_logistica.sql`, `supabase/rollbacks/<carimbo>_revert_rota_logistica.sql`, `supabase/tests/rota_logistica.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `rota_logistica`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_rota_logistica_origem_id` e `fk_rota_logistica_destino_id`, as duas para `local_logistico`.
3. Crie a coluna `armador_parceiro_id uuid` **sem** chave estrangeira: a tabela `parceiro` só nasce na E063 e a restrição entra na E167. Escreva isso no comentário da coluna.
4. Crie `ck_rota_logistica_modal` (domínio `modal`), `ck_rota_logistica_origem_destino` (`origem_id <> destino_id`) e `ck_rota_logistica_transito` (`transit_tipico_dias > 0`, e, quando preenchidos, `transit_min_dias <= transit_tipico_dias` e `transit_tipico_dias <= transit_max_dias`).
5. Crie a restrição única do contrato como `uq_rota_logistica_rota UNIQUE NULLS NOT DISTINCT (origem_id, destino_id, modal, armador_parceiro_id, servico)`.
6. Crie os índices `idx_rota_logistica_destino_id` e `idx_rota_logistica_armador_parceiro_id`.
7. Comente, ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01; feche com a prova (tabela, RLS, 3 políticas, a restrição única). Sem carga.
8. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- `NULLS NOT DISTINCT` é necessário porque `armador_parceiro_id` e `servico` podem ser nulos. Sem isso, duas rotas genéricas iguais (sem armador e sem serviço) passariam pela restrição única e a carga da E210 duplicaria ao repetir. Exige Postgres 15 ou superior, que o Supabase local atende.
- `transit_tipico_dias` é a base do planejador de prazos (`/ferramentas/prazos`, E431) e das datas previstas dos marcos do processo. `transit_min_dias` e `transit_max_dias` dão a faixa.
- A rota tem sentido: Xangai → Santos e Santos → Xangai são duas linhas.
- `fonte_url` e `conferido_em` guardam de onde veio o tempo e quando foi conferido. A pesquisa avisa que o trânsito de tabela difere do realizado (`pesquisa/05_portos_estados_incentivos.md`, seção 1): a carga da E210 preenche os dois campos em toda linha.
- A tabela nasce vazia.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato; `armador_parceiro_id` não tem chave estrangeira e tem índice.
- [ ] A restrição única `uq_rota_logistica_rota` existe com `NULLS NOT DISTINCT`.
- [ ] O teste cria dois locais de teste e insere uma rota `maritimo_fcl` com mínimo 34, típico 37 e máximo 40 dias (valores de teste).
- [ ] O teste recusa a mesma rota sem armador e sem serviço pela segunda vez (`23505`), `origem_id = destino_id` (`23514`), `modal = 'ferroviario'` (`23514`) e mínimo maior que o típico (`23514`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `rota_logistica.test.sql` verde). No banco local:

```sql
select pg_get_constraintdef(oid) from pg_constraint where conname = 'uq_rota_logistica_rota';
-- esperado: UNIQUE NULLS NOT DISTINCT (origem_id, destino_id, modal, armador_parceiro_id, servico)
select count(*) from pg_constraint
where conrelid = 'public.rota_logistica'::regclass and contype = 'f';
-- esperado: 2 (origem e destino; a do armador entra na E167)
```

**Não fazer**
- Não crie a chave estrangeira de `armador_parceiro_id`: é da E167.
- Não carregue rotas nem tempos de trânsito: é da E210.

### E048 — Criar tarifa_local
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E042, E045, E046
- **Contrato:** tabela `tarifa_local` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_tarifa_local.sql`, `supabase/rollbacks/<carimbo>_revert_tarifa_local.sql`, `supabase/tests/tarifa_local.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `tarifa_local`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_tarifa_local_local_id`, `fk_tarifa_local_moeda_id` e `fk_tarifa_local_tipo_conteiner_id`.
3. Crie `ck_tarifa_local_base` (lista do contrato: `pct_cif`, `por_conteiner`, `por_tonelada`, `por_m3`, `fixo`), `ck_tarifa_local_valor` (`valor >= 0`, e `minimo >= 0` quando preenchido), `ck_tarifa_local_periodo` (`periodo_dias > 0` e `ordem_periodo >= 1`, quando preenchidos) e `ck_tarifa_local_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
4. Crie o índice do contrato `idx_tarifa_local_local_id_servico_vigencia_inicio` em `(local_id, servico, vigencia_inicio DESC)` e os de apoio `idx_tarifa_local_moeda_id` e `idx_tarifa_local_tipo_conteiner_id`.
5. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
6. Bloco de prova: tabela, RLS, 3 políticas, índice do contrato. Sem carga.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Com `base = 'pct_cif'`, `valor` é percentual sobre o valor CIF (0,656 quer dizer 0,656%). Nas outras bases, `valor` é dinheiro na moeda de `moeda_id`. Escreva isso no comentário de `valor`.
- Armazenagem por período usa uma linha por período: `periodo_dias` é o tamanho do período, `ordem_periodo` é a posição (1º, 2º, 3º) e `minimo` é o piso por contêiner. Exemplo de leitura da pesquisa, para usar como dado de teste: Itapoá, 0,656% nos 5 primeiros dias com mínimo de R$ 1.197 (`pesquisa/05_portos_estados_incentivos.md`, seção 2).
- `servico` é texto livre. Use os nomes sugeridos no contrato: `armazenagem`, `capatazia`, `escaneamento`, `posicionamento`, `pesagem`, `liberacao`. Não crie `CHECK` de lista.
- `tipo_conteiner_id` nulo quer dizer que a tarifa vale para qualquer contêiner.
- Tarifa nunca é sobrescrita: quando a tabela do terminal muda, feche `vigencia_fim` da linha antiga e insira linha nova. A tarifa vigente em uma data é a de maior `vigencia_inicio` não posterior à data, com `vigencia_fim` nula ou não anterior.
- O simulador pré-preenche as despesas de destino a partir desta tabela (`plano/contrato/motor_de_custo.md`, seção 3.6). A tabela nasce vazia; a carga é da E210.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato e as três chaves estrangeiras.
- [ ] O índice `idx_tarifa_local_local_id_servico_vigencia_inicio` existe com `vigencia_inicio` em ordem decrescente.
- [ ] O teste insere a armazenagem de teste (`pct_cif`, `0.6560`, `periodo_dias = 5`, `ordem_periodo = 1`, `minimo = 1197.00`, moeda `BRL`) e lê os valores.
- [ ] O teste recusa `base = 'por_dia'` (`23514`), `valor` negativo (`23514`), `vigencia_fim` anterior a `vigencia_inicio` (`23514`) e `local_id` inexistente (`23503`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `tarifa_local.test.sql` verde). No banco local:

```sql
select indexdef from pg_indexes
where schemaname = 'public' and indexname = 'idx_tarifa_local_local_id_servico_vigencia_inicio';
-- esperado: ... USING btree (local_id, servico, vigencia_inicio DESC)
```

**Não fazer**
- Não carregue tarifas de terminal: é da E210.
- Não crie função de cálculo de armazenagem: o cálculo é do motor de custo (F14).

### E049 — Criar feriado
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E041
- **Contrato:** tabela `feriado` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_feriado.sql`, `supabase/rollbacks/<carimbo>_revert_feriado.sql`, `supabase/tests/feriado.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `feriado`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_feriado_pais_id` e `fk_feriado_uf_id`.
3. Crie `ck_feriado_tipo` (lista do contrato: `feriado`, `parada_fabrica`, `alta_temporada`, `porto_fechado`) e `ck_feriado_periodo` (`data_fim >= data_inicio`).
4. Crie a restrição única do contrato `uq_feriado_pais_data_inicio_nome` em `(pais_id, data_inicio, nome)` e o índice de apoio `idx_feriado_uf_id`.
5. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
6. Bloco de prova: tabela, RLS, 3 políticas, a restrição única. Sem carga.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Cada linha é um período. Feriado de um dia tem `data_inicio = data_fim`.
- Parada de fábrica e alta temporada entram na mesma tabela, com o `tipo` próprio e o período inteiro. O Ano Novo Chinês tem duas linhas possíveis: o feriado oficial e a parada de fábrica, que dura semanas (`pesquisa/06_riscos_conformidade_glossario.md`, seção 1, grupo D).
- `uf_id` só se usa para feriado estadual do Brasil; nulo quer dizer que vale no país inteiro.
- `impacto_md` diz o que muda no planejamento (antecipar pedido, reservar frete antes). A carga da E220 preenche.
- A restrição única `(pais_id, data_inicio, nome)` é a chave de idempotência do conector de feriados (E243), que grava com `service_role`.
- Para saber se um intervalo cruza feriado: `data_inicio <= fim_do_intervalo AND data_fim >= inicio_do_intervalo`, filtrando `pais_id` e `cancelado_em IS NULL`. A regra de alerta `FERIADO_CHINA` e o planejador de prazos usam essa consulta.
- A tabela nasce vazia.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, as duas chaves estrangeiras e a restrição única.
- [ ] O teste insere, para a China, o período de teste de 05/02/2027 a 13/02/2027, `tipo = 'feriado'`, e a consulta de intervalo acha a linha para 10/02/2027 e não acha para 20/02/2027.
- [ ] O teste recusa `tipo = 'ponte'` (`23514`), `data_fim` anterior a `data_inicio` (`23514`) e a mesma `(pais_id, data_inicio, nome)` duas vezes (`23505`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `feriado.test.sql` verde). No banco local:

```sql
select conname from pg_constraint
where conrelid = 'public.feriado'::regclass and contype in ('u', 'c') order by 1;
-- esperado: ck_feriado_cancelamento, ck_feriado_periodo, ck_feriado_tipo, uq_feriado_pais_data_inicio_nome
```

**Não fazer**
- Não carregue feriado nenhum: a carga de 2027 é da E220 e a rotina é da E243.
- Não crie função de dias úteis: nenhuma está no contrato desta fase.

### E050 — Criar ncm, com busca textual
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E016, E017, E025
- **Contrato:** tabela `ncm` (`plano/contrato/dados_02_referencia.md`); busca textual (`plano/contrato/dados_00_convencoes.md`, seção 9); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_ncm.sql`, `supabase/rollbacks/<carimbo>_revert_ncm.sql`, `supabase/tests/ncm.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `ncm`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `uq_ncm_codigo`, `ck_ncm_codigo` (`codigo ~ '^[0-9]{8}$'`) e `ck_ncm_vigencia` (`vigencia_fim IS NULL OR vigencia_inicio IS NULL OR vigencia_fim >= vigencia_inicio`).
3. Crie a função de gatilho `public.ncm_preparar()` (`LANGUAGE plpgsql`, `SET search_path = public, pg_temp`), que em cada linha grava `capitulo := left(codigo, 2)`, `posicao := left(codigo, 4)`, `subposicao := left(codigo, 6)` e `busca := to_tsvector('portuguese', unaccent(concat_ws(' ', codigo, descricao, descricao_completa)))`.
4. Ligue a função no gatilho `trg_ncm_preparar`, `BEFORE INSERT OR UPDATE` em `ncm`, por linha.
5. Crie os índices do contrato: `idx_ncm_capitulo` em `(capitulo)` e `idx_ncm_busca`, GIN, em `(busca)`.
6. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
7. Tire o `EXECUTE` de `ncm_preparar()` de `public`, `anon` e `authenticated`: é função interna de gatilho.
8. Bloco de prova (tabela, RLS, 3 políticas, dois gatilhos, índice GIN), reversão e teste pgTAP. Sem carga.

**Detalhes que não podem faltar**
- O código tem 8 dígitos, sem pontos. O arquivo público do Portal Único traz o código com pontos (`4202.92.00`) e também capítulos, posições e subposições; o conector da E236 tira os pontos e grava só os de 8 dígitos (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 4.8).
- `capitulo`, `posicao` e `subposicao` são sempre calculadas pelo gatilho a partir de `codigo`; o que vier no `INSERT` é sobrescrito. Assim a hierarquia nunca diverge do código.
- `unaccent` não é função imutável, por isso a busca fica em coluna mantida por gatilho e não em coluna gerada. Chame `unaccent` com o esquema em que a E016 instalou a extensão; confira com `select extnamespace::regnamespace from pg_extension where extname = 'unaccent'`.
- Consulta padrão de busca, que a tela e `busca_global` (E193) devem repetir: `busca @@ plainto_tsquery('portuguese', unaccent(<termo>))`. Busca por código usa `codigo LIKE '4202%'` ou a coluna `capitulo`.
- `gifts_ncm_id` guarda o `id` de `ncm_codes` do Gifts, dono do NCM de produto de catálogo. Não tem chave estrangeira: é chave de outro sistema, preenchida na E289.
- NCM que sai da tabela oficial não é apagado: o conector fecha `vigencia_fim` e põe `ativo = false`.
- A tabela nasce vazia. A carga é a primeira execução do conector da E236 (E250).

**Pronto quando**
- [ ] O teste insere `codigo = '00000001'` com a descrição "Com a superfície exterior de folhas de plástico ou de matérias têxteis" informando só `codigo` e `descricao`, e lê `capitulo = '00'`, `posicao = '0000'`, `subposicao = '000000'`.
- [ ] A busca por `texteis`, sem acento, acha a linha de teste; a busca por `plasticos` também (radical em português).
- [ ] Alterar a `descricao` atualiza `busca`.
- [ ] O teste recusa `codigo = '4202.92.00'` (`23514`), código com 7 dígitos (`23514`) e código repetido (`23505`).
- [ ] `idx_ncm_busca` é GIN; RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `ncm.test.sql` verde). No banco local:

```sql
select tgname from pg_trigger
where tgrelid = 'public.ncm'::regclass and not tgisinternal order by 1;
-- esperado: trg_ncm_preparar e o gatilho padrão de updated_at da E017
select indexdef from pg_indexes where schemaname = 'public' and indexname = 'idx_ncm_busca';
-- esperado: ... USING gin (busca)
```

**Não fazer**
- Não baixe nem carregue a tabela NCM: é da E236.
- Não crie alíquota, exigência nem medida de defesa por NCM: são a E052, a E056 e a E057.
- Não copie o cadastro de NCM do Gifts: aqui a tabela é só referência de cálculo, vinda da fonte oficial.

### E051 — Criar tributo, com carga dos tributos da importação
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `tributo` e domínio `esfera_tributo` (`plano/contrato/dados_02_referencia.md`); tributos recuperáveis (`plano/contrato/motor_de_custo.md`, seção 3.7); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_tributo.sql`, `supabase/rollbacks/<carimbo>_revert_tributo.sql`, `supabase/tests/tributo.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `tributo`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `uq_tributo_codigo`, `ck_tributo_codigo` (`codigo ~ '^[A-Z][A-Z0-9_]*$'`), `ck_tributo_esfera` (domínio `esfera_tributo`) e `ck_tributo_ordem_calculo` (`ordem_calculo > 0`).
3. Comente tabela e colunas. No comentário de `recuperavel_lucro_real` e de `recuperavel_presumido`, escreva que nulo quer dizer "a definir com o contador".
4. Ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
5. Carregue os 12 tributos da tabela abaixo, com `ON CONFLICT (codigo) DO NOTHING` e `ativo = true`.
6. Bloco de prova: tabela, RLS, 3 políticas e 12 linhas.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Carga (os códigos são os do contrato; R = `recuperavel_lucro_real`, P = `recuperavel_presumido`):

| `ordem_calculo` | `codigo` | `nome` | `esfera` | `base_legal` | R | P |
| --- | --- | --- | --- | --- | --- | --- |
| 10 | II | Imposto de Importação | federal | Decreto 6.759/2009, art. 75 | false | false |
| 20 | ANTIDUMPING | Direito antidumping | federal | Resolução Gecex de cada medida; ver `medida_defesa_comercial` | false | false |
| 30 | AFRMM | Adicional ao Frete para Renovação da Marinha Mercante | setorial | Lei 10.893/2004, arts. 5º e 6º, com a Lei 14.301/2022 | false | false |
| 40 | TUS | Taxa de Utilização do Siscomex | federal | Lei 9.716/1998, art. 3º; Portaria ME 4.131/2021 | false | false |
| 50 | IPI | Imposto sobre Produtos Industrializados | federal | Decreto 7.212/2010, art. 190, I, "a" | true | true |
| 60 | PIS_IMP | PIS-Importação | federal | Lei 10.865/2004, arts. 7º, I, e 8º, I | true | false |
| 70 | COFINS_IMP | COFINS-Importação | federal | Lei 10.865/2004, arts. 7º, I, e 8º, II; o adicional do § 21 não gera crédito | true | false |
| 80 | IS | Imposto Seletivo | federal | EC 132/2023 e EC 143/2026; alíquotas em lei ordinária, a conferir | nulo | nulo |
| 90 | CBS | Contribuição sobre Bens e Serviços | federal | LC 214/2025, arts. 65 a 76 e 347 | true | true |
| 100 | IBS | Imposto sobre Bens e Serviços | estadual | LC 214/2025, arts. 65 a 76 e 344 | true | true |
| 110 | ICMS | ICMS na importação | estadual | LC 87/1996, art. 13, V e § 1º, I | true | true |
| 120 | FCP | Fundo de Combate à Pobreza, adicional do ICMS | estadual | nulo (a pesquisa não traz) | nulo | nulo |

- As bases legais vêm de `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seções 1.2, 1.3, 2.4 e 2.6. Não acrescente artigo que não esteja lá.
- As marcas R e P são o padrão da tabela 3.7 de `motor_de_custo.md`: ICMS e IPI recuperam no lucro presumido e no real; PIS e COFINS só no real; CBS e IBS com padrão "sim" nos dois; II, AFRMM, Taxa Siscomex e antidumping nunca. FCP e IS não estão na tabela 3.7: ficam nulos.
- O Simples Nacional não tem coluna: o motor trata como não recuperável. A condição "se contribuinte" do ICMS vem de `empresa.contribuinte_icms`; a exceção do adicional da COFINS é regra do motor.
- `ordem_calculo` segue a dependência das fórmulas (`motor_de_custo.md`, seções 3.1 a 3.3): II antes do IPI; antidumping, AFRMM e Taxa Siscomex antes de CBS, IBS e ICMS; ICMS por último, com o FCP. Os números vão de 10 em 10 para permitir inserção.
- Estas marcas são ponto de partida. O administrador ajusta com o contador pela tela `/cadastros/fiscal` (E446).

**Pronto quando**
- [ ] `tributo` tem 12 linhas, com os códigos do contrato e nenhum outro.
- [ ] `recuperavel_lucro_real` é verdadeiro em 6 (IPI, PIS_IMP, COFINS_IMP, CBS, IBS, ICMS) e `recuperavel_presumido` em 4 (IPI, CBS, IBS, ICMS).
- [ ] FCP e IS têm as duas marcas nulas.
- [ ] `ordem_calculo` não repete e o ICMS vem depois de II, IPI, PIS_IMP, COFINS_IMP, CBS e IBS.
- [ ] O teste recusa `esfera = 'municipal'` (`23514`) e código repetido (`23505`).
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `tributo.test.sql` verde). No banco local:

```sql
select count(*) as total,
       count(*) filter (where recuperavel_lucro_real) as real_sim,
       count(*) filter (where recuperavel_presumido) as presumido_sim,
       count(*) filter (where recuperavel_lucro_real is null) as a_definir,
       count(distinct ordem_calculo) as ordens
from public.tributo;
-- esperado: 12 | 6 | 4 | 2 | 12
```

**Não fazer**
- Não grave alíquota aqui: alíquota por NCM é `ncm_aliquota` (E052 e E238) e alíquota geral é `parametro_fiscal` (E211).
- Não crie código de tributo fora do contrato (nem `COFINS_ADICIONAL`, nem `IBS_MUNICIPAL`).
- Não decida a recuperabilidade de FCP e IS: fica nula até o contador definir.

### E052 — Criar ncm_aliquota, com vigência
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E050, E051
- **Contrato:** tabela `ncm_aliquota` e domínio `tipo_aliquota` (`plano/contrato/dados_02_referencia.md`); grupo G01 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_ncm_aliquota.sql`, `supabase/rollbacks/<carimbo>_revert_ncm_aliquota.sql`, `supabase/tests/ncm_aliquota.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**Correções das simulações (valem sobre o texto abaixo)**
- Crie a chave única nova do contrato (`NULLS NOT DISTINCT`), usada pelos conectores para repetir a carga.

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `ncm_aliquota`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_ncm_aliquota_ncm_id` e `fk_ncm_aliquota_tributo_id`.
3. Crie `ck_ncm_aliquota_tipo` (domínio `tipo_aliquota`, padrão `'ad_valorem'`), `ck_ncm_aliquota_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`) e `ck_ncm_aliquota_faixa` (`aliquota_pct >= 0` e `valor_especifico >= 0`, quando preenchidos).
4. Crie `ck_ncm_aliquota_valor`, que exige o valor certo para cada tipo: `ad_valorem` com `aliquota_pct` preenchida; `especifica` com `valor_especifico` e `unidade_especifica`; `mista` com as três.
5. Crie o índice do contrato `idx_ncm_aliquota_ncm_id_tributo_id_vigencia_inicio` em `(ncm_id, tributo_id, vigencia_inicio DESC)` e o de apoio `idx_ncm_aliquota_tributo_id`.
6. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do G01.
7. Bloco de prova (tabela, RLS, 3 políticas, índice do contrato), reversão e teste pgTAP. Sem carga.

**Detalhes que não podem faltar**
- `aliquota_pct` guarda o percentual, não a fração: 35% é `35.0000`. É o mesmo padrão dos parâmetros do motor de custo (`plano/contrato/motor_de_custo.md`, seção 6).
- Nunca apagar nem sobrescrever alíquota. Quando muda, feche `vigencia_fim` da linha antiga com a véspera e insira linha nova. O conector da E238 e a tela `EditorAliquota` (E441) seguem essa regra.
- Alíquota vigente em uma data: a linha do `ncm_id` e do `tributo_id` com `vigencia_inicio <= data`, `vigencia_fim` nula ou `>= data`, `cancelado_em IS NULL` e, entre as que sobram, a de maior `vigencia_inicio`. Linha com `ex_codigo` preenchido é destaque ou ex-tarifário: só vale quando o item informa o mesmo código; sem código, vale a linha de `ex_codigo` nulo.
- `fonte` é texto obrigatório. Valores do contrato: `tec` (imposto de importação), `tipi` (IPI), `lc214` (CBS, IBS e Imposto Seletivo) e `manual`.
- Toda linha digitada à mão leva `fonte_url` e `conferido_em`. Linha sem conferência aparece em amarelo na tela (regra de `/cadastros/fiscal`).
- O contrato não define chave única nesta tabela. Não crie uma: a idempotência da carga é do conector da E238 (ver lacunas no fim deste arquivo).
- Valores de teste, lidos em `pesquisa/07_fontes_gratuitas_e_apis.md` (itens A6 e A7): NCM 4202.92.00 com imposto de importação de 35% e IPI de 6,5%. No teste, use o NCM de teste da regra comum 10, não o código real.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, duas chaves estrangeiras e o índice de três colunas com `vigencia_inicio` decrescente.
- [ ] O teste insere duas vigências seguidas do mesmo NCM e tributo (35% até uma data, 20% a partir do dia seguinte) e a consulta de vigência devolve 35 na primeira data e 20 na segunda.
- [ ] O teste recusa `ad_valorem` sem `aliquota_pct` (`23514`), `especifica` sem `unidade_especifica` (`23514`), `vigencia_fim` anterior ao início (`23514`), `tipo = 'fixa'` (`23514`) e `tributo_id` inexistente (`23503`).
- [ ] Não existe política nem `GRANT` de `DELETE`.
- [ ] RLS ligada, 3 políticas, `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `ncm_aliquota.test.sql` verde). No banco local:

```sql
select has_table_privilege('authenticated', 'public.ncm_aliquota', 'DELETE') as pode_apagar,
       (select count(*) from pg_policies where tablename = 'ncm_aliquota' and cmd = 'DELETE') as politicas_delete;
-- esperado: false | 0
```

**Não fazer**
- Não carregue alíquotas da tarifa externa comum nem da TIPI: é da E238.
- Não crie função de "alíquota vigente": a leitura por vigência é feita pela função de borda `calcular-custo` (E234).
- Não grave alíquota geral de PIS, COFINS, CBS ou IBS aqui: essas ficam em `parametro_fiscal`.

### E053 — Criar icms_uf
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E041
- **Contrato:** tabela `icms_uf` (`plano/contrato/dados_02_referencia.md`); grupo G02 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_icms_uf.sql`, `supabase/rollbacks/<carimbo>_revert_icms_uf.sql`, `supabase/tests/icms_uf.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `conferido_em`; vazia quer dizer "a conferir".

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `icms_uf`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_icms_uf_uf_id` e a restrição única do contrato `uq_icms_uf_uf_vigencia_inicio` em `(uf_id, vigencia_inicio)`.
3. Crie `ck_icms_uf_percentuais` (as três colunas de percentual entre 0 e 100) e `ck_icms_uf_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
4. Confira os padrões do contrato: `fcp_pct` com padrão `0` e `aliquota_interestadual_importado_pct` com padrão `4`.
5. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE` e `GRANT`.
6. Crie as três políticas do **G02**: `icms_uf_leitura_autenticados`, `icms_uf_insere_fiscal` e `icms_uf_altera_fiscal` (regra comum 7).
7. Bloco de prova (tabela, RLS, 3 políticas, a restrição única), reversão e teste pgTAP. Sem carga.

**Detalhes que não podem faltar**
- G02: administrador e financeiro criam e alteram; só administrador cancela. Toda alteração exige base legal e nunca apaga a vigência anterior: quando a alíquota de um estado muda, feche `vigencia_fim` da linha antiga e insira a nova.
- O padrão `4` da alíquota interestadual de importado vem da Resolução do Senado 13/2012 (`plano/contrato/motor_de_custo.md`, seção 6).
- O ICMS da importação é do estado do importador de registro, não do porto (`motor_de_custo.md`, seção 3.4). Por isso o motor busca a linha pela UF do importador: da empresa na importação direta, do adquirente na conta e ordem, da trading na encomenda.
- `fcp_pct` entra no divisor da base do ICMS: base ÷ (1 − alíquota − FCP). Um percentual errado aqui muda o custo de toda simulação daquele estado.
- A pesquisa marca a alíquota de cada estado como NÃO VERIFICADO (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 1.2). Por isso esta etapa não carrega nada; a carga da E212 entra com a marca "a conferir".
- Linha vigente em uma data: `uf_id`, `vigencia_inicio <= data`, `vigencia_fim` nula ou `>= data`, `cancelado_em IS NULL`, maior `vigencia_inicio`.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato e os padrões `0` e `4`.
- [ ] O teste insere para uma UF a alíquota interna de teste `18.00` informando só `uf_id`, `aliquota_interna_pct`, `vigencia_inicio` e `base_legal`, e lê `fcp_pct = 0.00` e `aliquota_interestadual_importado_pct = 4.00`.
- [ ] O teste recusa a mesma `(uf_id, vigencia_inicio)` duas vezes (`23505`), alíquota de `120` (`23514`) e `vigencia_fim` anterior ao início (`23514`).
- [ ] As políticas são as do G02 (escrita por `comex_edita_financeiro()`), e `anon` é recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `icms_uf.test.sql` verde). No banco local:

```sql
select policyname, cmd from pg_policies
where schemaname = 'public' and tablename = 'icms_uf' order by 1;
-- esperado: icms_uf_altera_fiscal UPDATE | icms_uf_insere_fiscal INSERT | icms_uf_leitura_autenticados SELECT
```

**Não fazer**
- Não carregue alíquota de estado nenhum: é da E212.
- Não guarde benefício fiscal aqui: é `beneficio_fiscal_uf` (E058).

### E054 — Criar parametro_fiscal e a função parametro_fiscal_vigente
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `parametro_fiscal` (`plano/contrato/dados_02_referencia.md`); padrões de função (`plano/contrato/dados_11_visoes_e_funcoes.md`, início); uso pelo cálculo (`plano/contrato/motor_de_custo.md`, seções 1 e 6); grupo G02 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_parametro_fiscal.sql`, `supabase/rollbacks/<carimbo>_revert_parametro_fiscal.sql`, `supabase/tests/parametro_fiscal.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `parametro_fiscal`, colunas do contrato e das regras comuns 2 e 3.
2. Crie a restrição única do contrato `uq_parametro_fiscal_chave_vigencia_inicio` em `(chave, vigencia_inicio)`.
3. Crie `ck_parametro_fiscal_chave` (`chave ~ '^[A-Z][A-Z0-9_]*$'`), `ck_parametro_fiscal_valor` (`valor_numero IS NOT NULL OR valor_json IS NOT NULL`), `ck_parametro_fiscal_base_legal` (`btrim(base_legal) <> ''`) e `ck_parametro_fiscal_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
4. Comente, ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do **G02** (`parametro_fiscal_leitura_autenticados`, `parametro_fiscal_insere_fiscal`, `parametro_fiscal_altera_fiscal`).
5. Crie a função `public.parametro_fiscal_vigente(chave text, na_data date) RETURNS public.parametro_fiscal`, `LANGUAGE plpgsql`, `STABLE`, `SECURITY INVOKER`, `SET search_path = public, pg_temp`.
6. No corpo: se `chave` ou `na_data` for nulo, levante erro `22023` com a mensagem "Informe a chave e a data do parâmetro fiscal". Senão, selecione a linha com a mesma `chave`, `vigencia_inicio <= na_data`, `vigencia_fim` nula ou `>= na_data` e `cancelado_em IS NULL`, ordenada por `vigencia_inicio DESC`, limite 1.
7. Se não achar, levante erro `P0002` com a mensagem "Parâmetro fiscal <chave> sem valor vigente em <data no formato DD/MM/AAAA>". Se achar, devolva a linha inteira.
8. Aplique `REVOKE ALL ON FUNCTION ... FROM public, anon` e `GRANT EXECUTE ... TO authenticated, service_role`. Feche com prova (tabela, RLS, 3 políticas, função existe e `anon` não executa), reversão e teste pgTAP. Sem carga.

**Detalhes que não podem faltar**
- Os nomes dos parâmetros da função são `chave` e `na_data`, iguais aos de colunas e usados na chamada por nome. Dentro do corpo, qualifique o parâmetro com o nome da função (`parametro_fiscal_vigente.chave`) e a coluna com o apelido da tabela, para o Postgres não acusar referência ambígua.
- Códigos de erro. `dados_11_visoes_e_funcoes.md` pede código próprio no padrão `CX###`, mas o contrato não traz a tabela de códigos. Até ela existir, use códigos padrão do Postgres: `P0002` (nenhum dado encontrado) para "sem valor vigente" e `22023` (parâmetro inválido, o mesmo que o molde usa em validação: `pesquisa/08_padroes_do_ecossistema.md`, seção 9.8) para chave ou data nula. Quem chama trata `P0002` como "parâmetro não cadastrado para a data" e não segue o cálculo.
- `SECURITY INVOKER` basta: a tabela é legível por todo usuário autenticado. A função não grava nada.
- Quem chama: a função de borda `calcular-custo` (E234), que lê os parâmetros pela `data_referencia` da simulação, e a tela `/cadastros/fiscal` (E446). O motor nunca tem número fixo no código (`motor_de_custo.md`, seção 1).
- `valor_numero` guarda percentual ou valor único (percentual como número cheio: 2,1% é `2.1`); `valor_json` guarda faixas e tabelas, como as faixas da Taxa Siscomex. Pelo menos um dos dois é obrigatório.
- G02: alteração exige `base_legal` e nunca apaga a vigência anterior. Para mudar um valor, feche `vigencia_fim` da linha atual e insira linha nova. A trilha de auditoria desta tabela é ligada na E205.
- Use no teste chaves com prefixo `TESTE_`. As chaves reais (`PIS_IMP_PCT`, `CBS_PCT` e as demais da seção 6 de `motor_de_custo.md`) só entram na E211.

**Pronto quando**
- [ ] Com duas linhas de `TESTE_PCT` (1,5 de 01/01/2000 a 31/12/2000 e 2,5 a partir de 01/01/2001, sem fim), a função devolve 1,5 em 30/06/2000 e em 31/12/2000, e 2,5 em 01/01/2001 e em 01/01/2050.
- [ ] A função levanta `P0002`, com "sem valor vigente" na mensagem, em 31/12/1999, para chave que não existe e para chave cuja única linha está cancelada.
- [ ] A função levanta `22023` com chave nula ou data nula.
- [ ] O teste recusa a mesma `(chave, vigencia_inicio)` (`23505`), linha sem `valor_numero` e sem `valor_json` (`23514`), `base_legal` em branco (`23514`) e `vigencia_fim` anterior ao início (`23514`).
- [ ] `anon` não executa a função; `authenticated` executa.
- [ ] As políticas são as do G02.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `parametro_fiscal.test.sql` verde). No banco local:

```sql
select pg_get_function_identity_arguments(p.oid) as argumentos,
       pg_get_function_result(p.oid) as retorno, p.provolatile, p.prosecdef
from pg_proc p where p.proname = 'parametro_fiscal_vigente';
-- esperado: chave text, na_data date | parametro_fiscal | s | f
select has_function_privilege('anon', 'public.parametro_fiscal_vigente(text, date)', 'EXECUTE');
-- esperado: false
```

**Não fazer**
- Não carregue parâmetro nenhum: valores, vigências e bases legais são da E211.
- Não crie valor padrão dentro da função nem devolva nulo para chave ausente: sem linha vigente, o erro é o comportamento certo. O teste da carga (E211) confere a ausência com `throws_ok`.
- Não crie gatilho que bloqueie `UPDATE`: a regra de "fechar e inserir" é aplicada pela tela e conferida pela auditoria.

### E055 — Criar regime_tributario
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `regime_tributario` (`plano/contrato/dados_02_referencia.md`); regimes por data (`plano/contrato/motor_de_custo.md`, seção 1); grupo G02 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_regime_tributario.sql`, `supabase/rollbacks/<carimbo>_revert_regime_tributario.sql`, `supabase/tests/regime_tributario.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `regime_tributario`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `uq_regime_tributario_codigo`, `ck_regime_tributario_codigo` (`codigo ~ '^[A-Z][A-Z0-9_]*$'`), `ck_regime_tributario_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`) e `ck_regime_tributario_tributos` (`cardinality(tributos_aplicaveis) > 0`).
3. Crie a restrição de exclusão `ex_regime_tributario_vigencia`: `EXCLUDE USING gist (daterange(vigencia_inicio, vigencia_fim, '[]') WITH &&) WHERE (cancelado_em IS NULL)`. Ela impede dois regimes ativos na mesma data.
4. Comente tabela e colunas. No comentário de `tributos_aplicaveis`, escreva que os valores são códigos de `tributo.codigo`.
5. Ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do **G02** (`regime_tributario_leitura_autenticados`, `regime_tributario_insere_fiscal`, `regime_tributario_altera_fiscal`).
6. Bloco de prova: tabela, RLS, 3 políticas, restrição de exclusão. Sem carga.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Esta etapa cria só a tabela. Os regimes `PRE_REFORMA`, `TRANSICAO_2027`, `TRANSICAO_2029_2032` e `POS_2033` entram na E211, com vigência e base legal.
- O regime existe porque a conta muda com a reforma tributária: a `data_referencia` da simulação escolhe o regime, e o regime diz quais tributos entram e qual versão da fórmula o motor usa (`versao_formula`). O usuário pode forçar outro regime para simular.
- A exclusão trata `vigencia_fim` nula como "sem fim". Um regime aberto bloqueia qualquer outro com início posterior: para cadastrar o seguinte, feche antes o atual. O erro de violação é `23P01`.
- `tributos_aplicaveis` é vetor de texto; não há chave estrangeira para vetor. A conferência de que cada código existe em `tributo` é feita no teste da carga (E211), não por restrição.
- Linha cancelada sai da exclusão, para permitir corrigir um cadastro errado sem apagar.
- G02: administrador e financeiro criam e alteram; só administrador cancela.
- `processo_importacao` e `simulacao_custo` apontam para esta tabela (`regime_tributario_id`): o regime usado no cálculo fica gravado no processo e na simulação.
- No teste, use datas de 1800 e 1801 e os códigos `TESTE_A` e `TESTE_B`. Assim o teste continua passando depois que a E211 cadastrar os regimes reais, inclusive o último, sem data de fim.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, com `tributos_aplicaveis text[] NOT NULL`.
- [ ] O teste insere `TESTE_A` (01/01/1800 a 31/12/1800) e `TESTE_B` (01/01/1801 a 31/12/1801) sem erro.
- [ ] O teste recusa um terceiro regime de 01/06/1800 a 30/06/1801 (`23P01`), `tributos_aplicaveis` vazio (`23514`), código repetido (`23505`) e `vigencia_fim` anterior ao início (`23514`).
- [ ] Depois de cancelar `TESTE_A` com motivo, um regime novo no mesmo período é aceito.
- [ ] As políticas são as do G02 e `anon` é recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `regime_tributario.test.sql` verde). No banco local:

```sql
select conname, contype from pg_constraint
where conrelid = 'public.regime_tributario'::regclass and contype = 'x';
-- esperado: ex_regime_tributario_vigencia | x
select count(*) from public.regime_tributario;
-- esperado: 0 logo depois desta etapa (a carga da E211 preenche)
```

**Não fazer**
- Não carregue regime nenhum: é da E211.
- Não escreva fórmula de tributo no banco: a fórmula é do motor de custo (E229 a E232).

### E056 — Criar orgao_anuente e ncm_exigencia
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabelas `orgao_anuente` e `ncm_exigencia`, domínios `tipo_exigencia` e `momento_exigencia` (`plano/contrato/dados_02_referencia.md`); grupos G01 e G02 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_orgao_anuente_ncm_exigencia.sql`, `supabase/rollbacks/<carimbo>_revert_orgao_anuente_ncm_exigencia.sql`, `supabase/tests/orgao_anuente_ncm_exigencia.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**Correções das simulações (valem sobre o texto abaixo)**
- Crie a chave única nova do contrato (`NULLS NOT DISTINCT`), usada pelos conectores para repetir a carga.

**O que fazer**
1. Crie a migração pelo modelo da E017 com as tabelas `orgao_anuente` e `ncm_exigencia`, nesta ordem, com as colunas do contrato e das regras comuns 2 e 3.
2. Em `orgao_anuente`, crie `uq_orgao_anuente_sigla` e `ck_orgao_anuente_sigla` (`sigla = upper(sigla) AND btrim(sigla) <> ''`).
3. Em `ncm_exigencia`, crie `fk_ncm_exigencia_orgao_id`, `ck_ncm_exigencia_ncm_prefixo` (`ncm_prefixo ~ '^[0-9]{2,8}$'`), `ck_ncm_exigencia_tipo` (domínio `tipo_exigencia`), `ck_ncm_exigencia_momento` (domínio `momento_exigencia`), `ck_ncm_exigencia_valores` (`prazo_tipico_dias >= 0` e `custo_tipico_brl >= 0`, quando preenchidos) e `ck_ncm_exigencia_vigencia` (`vigencia_inicio IS NULL OR vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
4. Crie o índice do contrato `idx_ncm_exigencia_ncm_prefixo` em `(ncm_prefixo text_pattern_ops)` e o de apoio `idx_ncm_exigencia_orgao_id`.
5. Comente, ligue gatilho padrão, RLS, `REVOKE` e `GRANT` nas duas tabelas.
6. Em `orgao_anuente`, crie as três políticas do **G01**. Em `ncm_exigencia`, as três do **G02** (`ncm_exigencia_leitura_autenticados`, `ncm_exigencia_insere_fiscal`, `ncm_exigencia_altera_fiscal`).
7. Carregue em `orgao_anuente` os 6 órgãos da tabela abaixo, com todas as colunas preenchidas como está nela, com `ON CONFLICT (sigla) DO NOTHING`.
8. Bloco de prova (duas tabelas, RLS, 3 políticas em cada, os 6 órgãos presentes), reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Carga de `orgao_anuente` (as siglas são as do contrato; vazio = nulo):

| `sigla` | `nome` | `site` | `sistema_licenca` | `orientacao_md` |
| --- | --- | --- | --- | --- |
| ANATEL | Agência Nacional de Telecomunicações | `https://www.gov.br/anatel/pt-br` | Homologação prévia em organismo designado; monitoramento na DUIMP | Carregador e bateria de celular vendidos no Brasil precisam de homologação. Desde 01/06/2026 a Anatel monitora na importação os NCM 8504.40.10, 8506, 8517.1, 8517.6, 8526.92.00, 8528.7, 8543.70.11 e os cabos 8544.20.00, 8544.42.00, 8544.49.00 e 8544.70 (Notícia Siscomex Importação 047/2026). A CONFERIR: exigência para power bank e fone Bluetooth em ato oficial. |
| INMETRO | Instituto Nacional de Metrologia, Qualidade e Tecnologia | `https://www.gov.br/inmetro/pt-br` | LPCO no Portal Único, com pedido antes no sistema Orquestra | Anui produto com regulamentação compulsória: brinquedos (Portaria 302/2021), artigos escolares (Portaria 423/2021), isqueiros a gás e outros. O atributo "Referência de licenciamento" do Catálogo de Produtos tem opção de dispensa. Brinde com apelo infantil pode ser tratado como brinquedo. A CONFERIR: taxa de R$ 53,53 e prazo médio de 16 dias. |
| ANVISA | Agência Nacional de Vigilância Sanitária | `https://www.gov.br/anvisa/pt-br` | LPCO no Portal Único | Cosméticos, alimentos, saneantes e dispositivos médicos são sujeitos a intervenção sanitária (RDC 81/2008). Garrafas, copos e utensílios de plástico têm atributo obrigatório da Anvisa, com a opção "não se aplica". Material em contato com alimento precisa cumprir os regulamentos sanitários mesmo sem licença. A CONFERIR: se artigo em contato com alimento exige LPCO. |
| IBAMA | Instituto Brasileiro do Meio Ambiente e dos Recursos Naturais Renováveis | `https://www.gov.br/ibama/pt-br` | Cadastro Técnico Federal (CTF/APP) | Bolsas, mochilas, bonés e relógios têm atributo obrigatório sobre couro ou partes de animais silvestres; a resposta usual dispensa. Importador de pilhas e baterias precisa de cadastro no CTF/APP, plano de gerenciamento e relatório anual; o Ibama não anui a licença de importação desses itens. |
| MAPA | Ministério da Agricultura e Pecuária | | Inspeção agropecuária na chegada | Não alcança o brinde típico. Embalagem e suporte de madeira bruta precisam da marca IPPC (NIMF 15); irregularidade leva a devolução ou destruição (Portaria MAPA 514/2022). A CONFERIR: regras para brinde de madeira, bambu ou couro. |
| DECEX | Departamento de Operações de Comércio Exterior | | | |

- Os textos de `orientacao_md` resumem `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 10.3, e `pesquisa/06_riscos_conformidade_glossario.md`, seção 5. O que a pesquisa marca NÃO VERIFICADO está escrito como "A CONFERIR". Os endereços de `site` são a raiz dos endereços oficiais citados nessas seções; a pesquisa não cita endereço do MAPA nem do DECEX.
- Os órgãos entram agora, completos, porque `empresa_habilitacao` (E062) e `produto_conformidade` (E069) apontam para esta tabela. A E213 repete a carga com `ON CONFLICT (sigla) DO NOTHING` e acrescenta `DFPC` e `MIN_DEFESA`; o conector da E237 cria os órgãos que o arquivo de atributos trouxer e que ainda não existirem. Nenhum dos dois altera as 6 linhas daqui.
- `sigla` aceita ponto, hífen e sublinhado (o arquivo de atributos traz `MIN.DEFESA` e `SPC-MA`): a restrição só exige maiúsculas.
- `ncm_prefixo` aceita de 2 a 8 dígitos: capítulo, posição, subposição ou código inteiro. Exemplos do contrato: `8504` e `950300`.
- Para achar as exigências de um NCM, quem consulta gera os prefixos do código (para `85044010`: `85`, `850`, `8504`, `85044`, `850440`, `8504401`, `85044010`) e busca `ncm_prefixo = ANY(prefixos)`, com `cancelado_em IS NULL` e vigência na data. Essa forma usa o índice; `'85044010' LIKE ncm_prefixo || '%'` não usa. O verificador de conformidade (E180) segue a primeira.
- `bloqueia_embarque = true` marca a exigência que precisa estar deferida antes do embarque: importar sem licença custa multa de 30% do valor aduaneiro (`pesquisa/06_riscos_conformidade_glossario.md`, seção 7). A exigência de um órgão para um NCM não quer dizer, sozinha, que há licença, porque vários atributos têm opção de dispensa (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 10.1); a coluna `condicao` guarda quando ela se aplica.
- `ncm_exigencia` nasce vazia. Recebe linhas do conector de atributos (E237), do conector do Portal Único (E249), com `service_role`, e da carga da E213. O contrato não define chave única nesta tabela.

**Pronto quando**
- [ ] `orgao_anuente` tem os 6 órgãos da tabela, com `orientacao_md` preenchida em 5 (todos menos `DECEX`). `ncm_exigencia` não recebe linha nesta etapa.
- [ ] O teste insere uma exigência de teste (`ncm_prefixo = '0000'`, órgão de teste, `tipo = 'homologacao'`, `momento = 'antes_do_embarque'`, `bloqueia_embarque = true`) e a acha pela consulta de prefixos do código `00001234`.
- [ ] O teste recusa `ncm_prefixo = '85.04'` (`23514`), `tipo = 'alvara'` (`23514`), `momento = 'depois'` (`23514`), `orgao_id` inexistente (`23503`) e sigla repetida (`23505`).
- [ ] `orgao_anuente` tem as políticas do G01 e `ncm_exigencia` as do G02.
- [ ] `anon` é recusado nas duas.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `orgao_anuente_ncm_exigencia.test.sql` verde). No banco local:

```sql
select string_agg(sigla, ', ' order by sigla) as siglas, count(orientacao_md) as com_orientacao
from public.orgao_anuente
where sigla in ('ANATEL', 'INMETRO', 'ANVISA', 'IBAMA', 'MAPA', 'DECEX');
-- esperado: ANATEL, ANVISA, DECEX, IBAMA, INMETRO, MAPA | 5
select indexdef from pg_indexes where schemaname = 'public' and indexname = 'idx_ncm_exigencia_ncm_prefixo';
-- esperado: ... USING btree (ncm_prefixo text_pattern_ops)
```

**Não fazer**
- Não carregue exigência por NCM nem outros órgãos: é da E213 e da E237.
- Não crie `produto_conformidade` nem a função de verificação: são a E069 e a E180.
- Não afirme em dado que um produto exige licença sem fonte: o que a pesquisa marca como NÃO VERIFICADO entra na E213 como "a conferir".

### E057 — Criar medida_defesa_comercial
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E041
- **Contrato:** tabela `medida_defesa_comercial`, domínios `tipo_medida_defesa` e `tipo_aliquota` (`plano/contrato/dados_02_referencia.md`); grupo G02 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_medida_defesa_comercial.sql`, `supabase/rollbacks/<carimbo>_revert_medida_defesa_comercial.sql`, `supabase/tests/medida_defesa_comercial.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `medida_defesa_comercial`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_medida_defesa_comercial_pais_origem_id`.
3. Crie `ck_medida_defesa_comercial_tipo` (domínio `tipo_medida_defesa`), `ck_medida_defesa_comercial_tipo_direito` (domínio `tipo_aliquota`), `ck_medida_defesa_comercial_ncm_prefixo` (`ncm_prefixo ~ '^[0-9]{2,8}$'`), `ck_medida_defesa_comercial_valor` (`valor >= 0`), `ck_medida_defesa_comercial_excecoes` (`jsonb_typeof(excecoes) = 'array'`) e `ck_medida_defesa_comercial_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
4. Crie o índice do contrato `idx_medida_defesa_comercial_ncm_prefixo_pais_origem_id` em `(ncm_prefixo text_pattern_ops, pais_origem_id)` e o de apoio `idx_medida_defesa_comercial_pais_origem_id`.
5. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do **G02** (`medida_defesa_comercial_leitura_autenticados`, `medida_defesa_comercial_insere_fiscal`, `medida_defesa_comercial_altera_fiscal`).
6. Bloco de prova: tabela, RLS, 3 políticas, índice do contrato. Sem carga.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- `tipo_direito` e `unidade` andam juntos: `ad_valorem` usa `unidade = 'pct'` e `valor` em percentual (78,3% é `78.3000`); `especifica` usa dinheiro por unidade física (`USD/kg`, `USD/un`, `USD/par`, `USD/t`). O motor calcula: específico = valor × quantidade na unidade × taxa de câmbio; ad valorem = valor aduaneiro × percentual (`plano/contrato/motor_de_custo.md`, seção 3.1, passo 6).
- `excecoes` é uma lista de exportadores com direito diferente do geral. O `valor` da linha é o das "demais empresas". O formato de cada item é definido pela carga da E213.
- A busca por NCM segue a mesma forma da E056: gerar os prefixos do código e filtrar `ncm_prefixo = ANY(prefixos)` e `pais_origem_id`, com `ativo`, `cancelado_em IS NULL` e vigência na data.
- Medida com prazo vencido mas mantida durante revisão continua valendo (caso dos lápis em `pesquisa/06_riscos_conformidade_glossario.md`, seção 6): nesse caso `vigencia_fim` fica nula e `ativo = true`. Quem decide é a pessoa que confere, não uma regra automática.
- Deixar de pagar o direito custa multa de 75% (mesma seção da pesquisa). Por isso item com medida gera o alerta `ANTIDUMPING_NO_ITEM` na criação do processo.
- O conector da E245 grava com `service_role` e, ao detectar mudança, abre alerta para revisão humana antes de a linha valer no cálculo.
- Valor de teste lido na pesquisa (seção 6): canetas esferográficas, NCM 9608.10.00, origem China, direito específico de US$ 6,07 por quilo. No teste, use prefixo e país de teste.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, com `excecoes jsonb` de padrão `'[]'` e `ativo` de padrão `true`.
- [ ] O teste insere uma medida de teste (`tipo = 'antidumping'`, `ncm_prefixo = '00001000'`, `tipo_direito = 'especifica'`, `valor = 6.0700`, `unidade = 'USD/kg'`, `ato_normativo` preenchido) e a acha pela consulta de prefixos do código `00001000` e pelo país.
- [ ] O teste recusa `tipo = 'quota'` (`23514`), `tipo_direito = 'fixa'` (`23514`), `ncm_prefixo` com letras (`23514`), `excecoes = '{}'` (`23514`) e `pais_origem_id` inexistente (`23503`).
- [ ] As políticas são as do G02 e `anon` é recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `medida_defesa_comercial.test.sql` verde). No banco local:

```sql
select indexdef from pg_indexes
where schemaname = 'public' and indexname = 'idx_medida_defesa_comercial_ncm_prefixo_pais_origem_id';
-- esperado: ... USING btree (ncm_prefixo text_pattern_ops, pais_origem_id)
select count(*) from public.medida_defesa_comercial;
-- esperado: 0 logo depois desta etapa (a carga da E213 preenche)
```

**Não fazer**
- Não carregue medida nenhuma: é da E213 e do conector E245.
- Não crie a regra de alerta nem o cálculo do antidumping: são da E217 e do motor (E232).

### E058 — Criar beneficio_fiscal_uf
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E041
- **Contrato:** tabela `beneficio_fiscal_uf`, domínios `tipo_beneficio_fiscal` e `publico_beneficio` (`plano/contrato/dados_02_referencia.md`); grupo G02 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_beneficio_fiscal_uf.sql`, `supabase/rollbacks/<carimbo>_revert_beneficio_fiscal_uf.sql`, `supabase/tests/beneficio_fiscal_uf.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `beneficio_fiscal_uf`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_beneficio_fiscal_uf_uf_id` e o índice `idx_beneficio_fiscal_uf_uf_id`.
3. Crie `ck_beneficio_fiscal_uf_tipo` (domínio `tipo_beneficio_fiscal`), `ck_beneficio_fiscal_uf_publico` (domínio `publico_beneficio`), `ck_beneficio_fiscal_uf_percentuais` (as quatro colunas `_pct` entre 0 e 100, quando preenchidas), `ck_beneficio_fiscal_uf_codigo` (`codigo ~ '^[A-Z][A-Z0-9_]*$'`) e `ck_beneficio_fiscal_uf_vigencia` (`vigencia_inicio IS NULL OR vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
4. Crie a restrição única do contrato como `uq_beneficio_fiscal_uf_codigo_vigencia_inicio UNIQUE NULLS NOT DISTINCT (codigo, vigencia_inicio)`.
5. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE`, `GRANT` e as três políticas do **G02** (`beneficio_fiscal_uf_leitura_autenticados`, `beneficio_fiscal_uf_insere_fiscal`, `beneficio_fiscal_uf_altera_fiscal`).
6. Bloco de prova: tabela, RLS, 3 políticas, a restrição única. Sem carga.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- `vigencia_inicio` pode ser nula nesta tabela. `NULLS NOT DISTINCT` impede dois benefícios com o mesmo `codigo` e sem data de início.
- Como o motor lê os campos (`plano/contrato/motor_de_custo.md`, seção 3.4): `antecipacao_pct` é o ICMS pago no desembaraço (zero ou nulo quando só há diferimento); `carga_efetiva_interna_pct` e `carga_efetiva_interestadual_pct` são a carga sobre o valor de saída; `taxa_fundo_pct` soma à carga.
- O benefício só vale para importador estabelecido no estado que o concede: filial própria ou trading local. `publico` guarda quem pode usar. Na conta e ordem, o ICMS é do estado do adquirente e o benefício da trading não vale para a empresa (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1).
- `riscos_md` é mostrado no resultado da simulação quando o cenário usa o benefício (autuação no estado de destino, suspensão do regime, queda de 2029 a 2032 e fim em 2033). `requisitos_md` guarda as exigências (estabelecimento, garantia, fundos).
- A pesquisa marca vários números como NÃO VERIFICADO (`pesquisa/05_portos_estados_incentivos.md`, seções 3 e 8). A carga é da E212, com `fonte_url`, `conferido_em` e a marca "a conferir".
- `trading_contrato` (E067), `processo_importacao` e `simulacao_custo` apontam para esta tabela.
- Valores de teste lidos na pesquisa (seção 3, Santa Catarina): carga de 2,6% na saída a 4% nos 36 primeiros meses, antecipação de 2,6% no TTD 409 e 0,4% para fundos. No teste, use o código `TESTE_BENEFICIO`.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, com `ativo` de padrão `true`.
- [ ] O teste insere `TESTE_BENEFICIO` para uma UF (`tipo = 'diferimento_com_credito'`, `publico = 'filial_propria_no_estado'`, `carga_efetiva_interestadual_pct = 2.60`, `antecipacao_pct = 2.60`, `taxa_fundo_pct = 0.40`) e lê os valores.
- [ ] O teste recusa o mesmo `codigo` duas vezes sem `vigencia_inicio` (`23505`), `tipo = 'subsidio'` (`23514`), `publico = 'todos'` (`23514`) e percentual de `150` (`23514`).
- [ ] As políticas são as do G02 e `anon` é recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `beneficio_fiscal_uf.test.sql` verde). No banco local:

```sql
select pg_get_constraintdef(oid) from pg_constraint
where conname = 'uq_beneficio_fiscal_uf_codigo_vigencia_inicio';
-- esperado: UNIQUE NULLS NOT DISTINCT (codigo, vigencia_inicio)
```

**Não fazer**
- Não carregue benefício nenhum: é da E212.
- Não calcule ganho fiscal no banco: é do motor de custo (E232).

### E059 — Criar documento_tipo
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025
- **Contrato:** tabela `documento_tipo`, domínios `emissor_documento` e `modal` (`plano/contrato/dados_02_referencia.md`); domínio `modalidade_importacao` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G10 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_documento_tipo.sql`, `supabase/rollbacks/<carimbo>_revert_documento_tipo.sql`, `supabase/tests/documento_tipo.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `documento_tipo`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `uq_documento_tipo_codigo`, `ck_documento_tipo_codigo` (`codigo ~ '^[A-Z][A-Z0-9_]*$'`) e `ck_documento_tipo_emissor` (domínio `emissor_documento`).
3. Crie `ck_documento_tipo_aplica_modais` (`aplica_modais <@ ARRAY[...]` com os valores do domínio `modal`) e `ck_documento_tipo_aplica_modalidades` (`aplica_modalidades <@ ARRAY['direta','conta_e_ordem','encomenda']`, valores do domínio `modalidade_importacao`).
4. Crie `ck_documento_tipo_campos_conferencia` (`jsonb_typeof(campos_conferencia) = 'array'`).
5. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE` e `GRANT`.
6. Crie as três políticas do **G10**: `documento_tipo_leitura_autenticados`, `documento_tipo_insere_configurador` e `documento_tipo_altera_configurador`, com `comex_pode_configurar()` na escrita e cancelamento só de administrador (regra comum 7).
7. Bloco de prova (tabela, RLS, 3 políticas), reversão e teste pgTAP. Sem carga.

**Detalhes que não podem faltar**
- Grupo: `permissoes.md` cita `documento_tipo` duas vezes, em G01 ("todas de `dados_02`") e em G10, pelo nome. Vale o G10, que é o mais específico: coordenador e administrador criam e alteram; só administrador cancela; todo autenticado lê. Relate a duplicidade na PR.
- Vetor vazio em `aplica_modais` ou `aplica_modalidades` quer dizer "todos". Exemplos de uso na carga: o conhecimento aéreo só no modal `aereo`; a nota da trading só em `conta_e_ordem` e `encomenda`.
- `etapa_exigida_codigo` guarda o código de uma etapa do Kanban (`kanban_etapa.codigo`, criada na E109). É texto, sem chave estrangeira: a ligação é por código e a carga da E214 preenche.
- `campos_conferencia` é a lista do que conferir no documento, com dica. O contrato não define o formato de cada item: a carga da E214 usa objetos com `chave`, `rotulo` e `dica`, e a conferência cruzada (E179) compara pelas mesmas chaves. Aqui só se garante que é uma lista.
- `original_fisico = true` marca documento que precisa chegar em papel (o BL original, quando não há liberação eletrônica).
- `kanban_etapa_item_modelo` (E110) e `processo_documento` (E121) apontam para esta tabela.
- A tabela nasce vazia. Os códigos do contrato (`PO`, `PI`, `CI`, `PL`, `BL`, `DUIMP` e os demais) entram na E214.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, com `aplica_modais` e `aplica_modalidades` de padrão `'{}'`, `campos_conferencia` de padrão `'[]'` e `original_fisico` de padrão `false`.
- [ ] O teste insere `TESTE_DOC` com `emissor = 'fornecedor'`, `aplica_modais = ARRAY['aereo']` e uma lista de dois itens em `campos_conferencia`, cada um com `chave`, `rotulo` e `dica`.
- [ ] O teste recusa `emissor = 'cliente'` (`23514`), `aplica_modais = ARRAY['trem']` (`23514`), `aplica_modalidades = ARRAY['propria']` (`23514`), `campos_conferencia = '{}'` (`23514`) e código repetido (`23505`).
- [ ] As políticas são as do G10 e `anon` é recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `documento_tipo.test.sql` verde). No banco local:

```sql
select policyname, cmd from pg_policies
where schemaname = 'public' and tablename = 'documento_tipo' order by 1;
-- esperado: documento_tipo_altera_configurador UPDATE | documento_tipo_insere_configurador INSERT
--           | documento_tipo_leitura_autenticados SELECT
```

**Não fazer**
- Não carregue tipos de documento nem campos de conferência: é da E214.
- Não crie a chave estrangeira para `kanban_etapa`: a coluna guarda código, não `id`.

### E060 — Criar custo_categoria
- **Fase:** F03 · **Tipo:** banco
- **Depende de:** E017, E025, E051
- **Contrato:** tabela `custo_categoria`, domínios `grupo_custo` e `base_rateio` (`plano/contrato/dados_02_referencia.md`); grupo G10 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_custo_categoria.sql`, `supabase/rollbacks/<carimbo>_revert_custo_categoria.sql`, `supabase/tests/custo_categoria.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `entra_na_base_icms`.

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `custo_categoria`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_custo_categoria_tributo_id` e o índice `idx_custo_categoria_tributo_id`.
3. Crie `uq_custo_categoria_codigo`, `ck_custo_categoria_codigo` (`codigo ~ '^[A-Z][A-Z0-9_]*$'`), `ck_custo_categoria_grupo` (domínio `grupo_custo`) e `ck_custo_categoria_base_rateio_padrao` (domínio `base_rateio`, padrão `'valor'`).
4. Comente tabela e colunas; ligue gatilho padrão, RLS, `REVOKE` e `GRANT`.
5. Crie as três políticas do **G10**: `custo_categoria_leitura_autenticados`, `custo_categoria_insere_configurador` e `custo_categoria_altera_configurador`.
6. Bloco de prova: tabela, RLS, 3 políticas. Sem carga.
7. Reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Grupo: como na E059, vale o G10 (coordenador e administrador criam e alteram; só administrador cancela). A tela `/config/custos` do contrato lista administrador e financeiro: a divergência está nas lacunas deste arquivo; as políticas seguem `permissoes.md`.
- `tributo_id` liga a categoria ao tributo quando o custo é um tributo (categoria `II` aponta para o tributo `II`). Nas demais fica nulo.
- `compoe_valor_aduaneiro = true` marca o que entra no valor aduaneiro: mercadoria, frete internacional, seguro e despesas no exterior até o porto de descarga. Capatazia e despesas em território nacional ficam com `false` (`plano/contrato/motor_de_custo.md`, seção 3.1, passo 3).
- `base_rateio_padrao` é como o custo se distribui pelos itens quando o lançamento não diz outra base: `valor`, `peso`, `volume`, `quantidade` ou `manual` (`motor_de_custo.md`, seção 3.8).
- `recuperavel` é o padrão da categoria para o custo líquido. A regra por regime de tributação fica em `tributo` (E051).
- `ordem` define a posição na cascata de custo e nas tabelas de previsto contra realizado.
- `custo_lancamento`, `custo_rateio`, `despesa_parceiro` e `parceiro_tabela_preco` (E065) apontam para esta tabela.
- A tabela nasce vazia. Os códigos do contrato (`MERCADORIA`, `FRETE_INT`, `SEGURO`, `THC_DESTINO`, `ARMAZENAGEM`, `DESPACHANTE` e os demais) entram na E215.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, com `compoe_valor_aduaneiro` e `recuperavel` de padrão `false`, `base_rateio_padrao` de padrão `'valor'` e `ativo` de padrão `true`.
- [ ] O teste insere `TESTE_CUSTO` (`grupo = 'porto_destino'`, `ordem = 1`) e lê `base_rateio_padrao = 'valor'`.
- [ ] O teste insere uma categoria ligada a um tributo de teste e recusa `tributo_id` inexistente (`23503`).
- [ ] O teste recusa `grupo = 'impostos'` (`23514`), `base_rateio_padrao = 'igual'` (`23514`), código repetido (`23505`) e `ordem` nula (`23502`).
- [ ] As políticas são as do G10 e `anon` é recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `custo_categoria.test.sql` verde). No banco local:

```sql
select column_name, column_default from information_schema.columns
where table_schema = 'public' and table_name = 'custo_categoria'
  and column_name in ('base_rateio_padrao', 'compoe_valor_aduaneiro', 'recuperavel', 'ativo') order by 1;
-- esperado: ativo true | base_rateio_padrao 'valor'::text | compoe_valor_aduaneiro false | recuperavel false
```

**Não fazer**
- Não carregue categorias de custo: é da E215.
- Não crie `custo_lancamento` nem regra de rateio: são da F10 e da E184.

## Anexo A — Países (ISO 3166-1), carga da E041

Formato: `codigo_iso2;codigo_iso3;nome_pt;nome_en`. São 249 linhas, uma por código atribuído da ISO 3166-1. Códigos tirados da lista ISO; nomes em português e em inglês do repertório CLDR. Uso: passo 5 da E041.

```
AD;AND;Andorra;Andorra
AE;ARE;Emirados Árabes Unidos;United Arab Emirates
AF;AFG;Afeganistão;Afghanistan
AG;ATG;Antígua e Barbuda;Antigua and Barbuda
AI;AIA;Anguila;Anguilla
AL;ALB;Albânia;Albania
AM;ARM;Armênia;Armenia
AO;AGO;Angola;Angola
AQ;ATA;Antártida;Antarctica
AR;ARG;Argentina;Argentina
AS;ASM;Samoa Americana;American Samoa
AT;AUT;Áustria;Austria
AU;AUS;Austrália;Australia
AW;ABW;Aruba;Aruba
AX;ALA;Ilhas Aland;Åland Islands
AZ;AZE;Azerbaijão;Azerbaijan
BA;BIH;Bósnia e Herzegovina;Bosnia and Herzegovina
BB;BRB;Barbados;Barbados
BD;BGD;Bangladesh;Bangladesh
BE;BEL;Bélgica;Belgium
BF;BFA;Burquina Faso;Burkina Faso
BG;BGR;Bulgária;Bulgaria
BH;BHR;Barein;Bahrain
BI;BDI;Burundi;Burundi
BJ;BEN;Benin;Benin
BL;BLM;São Bartolomeu;Saint Barthélemy
BM;BMU;Bermudas;Bermuda
BN;BRN;Brunei;Brunei
BO;BOL;Bolívia;Bolivia
BQ;BES;Países Baixos Caribenhos;Caribbean Netherlands
BR;BRA;Brasil;Brazil
BS;BHS;Bahamas;Bahamas
BT;BTN;Butão;Bhutan
BV;BVT;Ilha Bouvet;Bouvet Island
BW;BWA;Botsuana;Botswana
BY;BLR;Bielorrússia;Belarus
BZ;BLZ;Belize;Belize
CA;CAN;Canadá;Canada
CC;CCK;Ilhas Cocos;Cocos (Keeling) Islands
CD;COD;República Democrática do Congo;Democratic Republic of the Congo
CF;CAF;República Centro-Africana;Central African Republic
CG;COG;República do Congo;Republic of the Congo
CH;CHE;Suíça;Switzerland
CI;CIV;Costa do Marfim;Côte d'Ivoire
CK;COK;Ilhas Cook;Cook Islands
CL;CHL;Chile;Chile
CM;CMR;Camarões;Cameroon
CN;CHN;China;China
CO;COL;Colômbia;Colombia
CR;CRI;Costa Rica;Costa Rica
CU;CUB;Cuba;Cuba
CV;CPV;Cabo Verde;Cape Verde
CW;CUW;Curaçao;Curaçao
CX;CXR;Ilha Christmas;Christmas Island
CY;CYP;Chipre;Cyprus
CZ;CZE;Tchéquia;Czechia
DE;DEU;Alemanha;Germany
DJ;DJI;Djibuti;Djibouti
DK;DNK;Dinamarca;Denmark
DM;DMA;Dominica;Dominica
DO;DOM;República Dominicana;Dominican Republic
DZ;DZA;Argélia;Algeria
EC;ECU;Equador;Ecuador
EE;EST;Estônia;Estonia
EG;EGY;Egito;Egypt
EH;ESH;Saara Ocidental;Western Sahara
ER;ERI;Eritreia;Eritrea
ES;ESP;Espanha;Spain
ET;ETH;Etiópia;Ethiopia
FI;FIN;Finlândia;Finland
FJ;FJI;Fiji;Fiji
FK;FLK;Ilhas Malvinas (Falkland);Falkland Islands
FM;FSM;Micronésia;Micronesia
FO;FRO;Ilhas Faroé;Faroe Islands
FR;FRA;França;France
GA;GAB;Gabão;Gabon
GB;GBR;Reino Unido;United Kingdom
GD;GRD;Granada;Grenada
GE;GEO;Geórgia;Georgia
GF;GUF;Guiana Francesa;French Guiana
GG;GGY;Guernsey;Guernsey
GH;GHA;Gana;Ghana
GI;GIB;Gibraltar;Gibraltar
GL;GRL;Groenlândia;Greenland
GM;GMB;Gâmbia;Gambia
GN;GIN;Guiné;Guinea
GP;GLP;Guadalupe;Guadeloupe
GQ;GNQ;Guiné Equatorial;Equatorial Guinea
GR;GRC;Grécia;Greece
GS;SGS;Ilhas Geórgia do Sul e Sandwich do Sul;South Georgia and South Sandwich Islands
GT;GTM;Guatemala;Guatemala
GU;GUM;Guam;Guam
GW;GNB;Guiné-Bissau;Guinea-Bissau
GY;GUY;Guiana;Guyana
HK;HKG;Hong Kong;Hong Kong
HM;HMD;Ilhas Heard e McDonald;Heard and McDonald Islands
HN;HND;Honduras;Honduras
HR;HRV;Croácia;Croatia
HT;HTI;Haiti;Haiti
HU;HUN;Hungria;Hungary
ID;IDN;Indonésia;Indonesia
IE;IRL;Irlanda;Ireland
IL;ISR;Israel;Israel
IM;IMN;Ilha de Man;Isle of Man
IN;IND;Índia;India
IO;IOT;Território Britânico do Oceano Índico;British Indian Ocean Territory
IQ;IRQ;Iraque;Iraq
IR;IRN;Irã;Iran
IS;ISL;Islândia;Iceland
IT;ITA;Itália;Italy
JE;JEY;Jersey;Jersey
JM;JAM;Jamaica;Jamaica
JO;JOR;Jordânia;Jordan
JP;JPN;Japão;Japan
KE;KEN;Quênia;Kenya
KG;KGZ;Quirguistão;Kyrgyzstan
KH;KHM;Camboja;Cambodia
KI;KIR;Quiribati;Kiribati
KM;COM;Comores;Comoros
KN;KNA;São Cristóvão e Névis;Saint Kitts and Nevis
KP;PRK;Coreia do Norte;North Korea
KR;KOR;Coreia do Sul;South Korea
KW;KWT;Kuwait;Kuwait
KY;CYM;Ilhas Cayman;Cayman Islands
KZ;KAZ;Cazaquistão;Kazakhstan
LA;LAO;Laos;Laos
LB;LBN;Líbano;Lebanon
LC;LCA;Santa Lúcia;Saint Lucia
LI;LIE;Liechtenstein;Liechtenstein
LK;LKA;Sri Lanka;Sri Lanka
LR;LBR;Libéria;Liberia
LS;LSO;Lesoto;Lesotho
LT;LTU;Lituânia;Lithuania
LU;LUX;Luxemburgo;Luxembourg
LV;LVA;Letônia;Latvia
LY;LBY;Líbia;Libya
MA;MAR;Marrocos;Morocco
MC;MCO;Mônaco;Monaco
MD;MDA;Moldávia;Moldova
ME;MNE;Montenegro;Montenegro
MF;MAF;São Martinho;Saint Martin
MG;MDG;Madagascar;Madagascar
MH;MHL;Ilhas Marshall;Marshall Islands
MK;MKD;Macedônia do Norte;North Macedonia
ML;MLI;Mali;Mali
MM;MMR;Mianmar;Myanmar
MN;MNG;Mongólia;Mongolia
MO;MAC;Macau;Macao
MP;MNP;Ilhas Marianas do Norte;Northern Mariana Islands
MQ;MTQ;Martinica;Martinique
MR;MRT;Mauritânia;Mauritania
MS;MSR;Montserrat;Montserrat
MT;MLT;Malta;Malta
MU;MUS;Maurício;Mauritius
MV;MDV;Maldivas;Maldives
MW;MWI;Malaui;Malawi
MX;MEX;México;Mexico
MY;MYS;Malásia;Malaysia
MZ;MOZ;Moçambique;Mozambique
NA;NAM;Namíbia;Namibia
NC;NCL;Nova Caledônia;New Caledonia
NE;NER;Níger;Niger
NF;NFK;Ilha Norfolk;Norfolk Island
NG;NGA;Nigéria;Nigeria
NI;NIC;Nicarágua;Nicaragua
NL;NLD;Países Baixos;Netherlands
NO;NOR;Noruega;Norway
NP;NPL;Nepal;Nepal
NR;NRU;Nauru;Nauru
NU;NIU;Niue;Niue
NZ;NZL;Nova Zelândia;New Zealand
OM;OMN;Omã;Oman
PA;PAN;Panamá;Panama
PE;PER;Peru;Peru
PF;PYF;Polinésia Francesa;French Polynesia
PG;PNG;Papua-Nova Guiné;Papua New Guinea
PH;PHL;Filipinas;Philippines
PK;PAK;Paquistão;Pakistan
PL;POL;Polônia;Poland
PM;SPM;São Pedro e Miquelão;Saint Pierre and Miquelon
PN;PCN;Ilhas Pitcairn;Pitcairn Islands
PR;PRI;Porto Rico;Puerto Rico
PS;PSE;Palestina;Palestine
PT;PRT;Portugal;Portugal
PW;PLW;Palau;Palau
PY;PRY;Paraguai;Paraguay
QA;QAT;Catar;Qatar
RE;REU;Reunião;Réunion
RO;ROU;Romênia;Romania
RS;SRB;Sérvia;Serbia
RU;RUS;Rússia;Russia
RW;RWA;Ruanda;Rwanda
SA;SAU;Arábia Saudita;Saudi Arabia
SB;SLB;Ilhas Salomão;Solomon Islands
SC;SYC;Seicheles;Seychelles
SD;SDN;Sudão;Sudan
SE;SWE;Suécia;Sweden
SG;SGP;Singapura;Singapore
SH;SHN;Santa Helena;Saint Helena
SI;SVN;Eslovênia;Slovenia
SJ;SJM;Svalbard e Jan Mayen;Svalbard and Jan Mayen
SK;SVK;Eslováquia;Slovakia
SL;SLE;Serra Leoa;Sierra Leone
SM;SMR;San Marino;San Marino
SN;SEN;Senegal;Senegal
SO;SOM;Somália;Somalia
SR;SUR;Suriname;Suriname
SS;SSD;Sudão do Sul;South Sudan
ST;STP;São Tomé e Príncipe;São Tomé and Príncipe
SV;SLV;El Salvador;El Salvador
SX;SXM;Sint Maarten;Sint Maarten
SY;SYR;Síria;Syria
SZ;SWZ;Essuatíni;Eswatini
TC;TCA;Ilhas Turcas e Caicos;Turks and Caicos Islands
TD;TCD;Chade;Chad
TF;ATF;Territórios Franceses do Sul;French Southern Territories
TG;TGO;Togo;Togo
TH;THA;Tailândia;Thailand
TJ;TJK;Tadjiquistão;Tajikistan
TK;TKL;Tokelau;Tokelau
TL;TLS;Timor-Leste;Timor-Leste
TM;TKM;Turcomenistão;Turkmenistan
TN;TUN;Tunísia;Tunisia
TO;TON;Tonga;Tonga
TR;TUR;Turquia;Türkiye
TT;TTO;Trinidad e Tobago;Trinidad and Tobago
TV;TUV;Tuvalu;Tuvalu
TW;TWN;Taiwan;Taiwan
TZ;TZA;Tanzânia;Tanzania
UA;UKR;Ucrânia;Ukraine
UG;UGA;Uganda;Uganda
UM;UMI;Ilhas Menores Distantes dos EUA;U.S. Outlying Islands
US;USA;Estados Unidos;United States
UY;URY;Uruguai;Uruguay
UZ;UZB;Uzbequistão;Uzbekistan
VA;VAT;Cidade do Vaticano;Vatican City
VC;VCT;São Vicente e Granadinas;Saint Vincent and Grenadines
VE;VEN;Venezuela;Venezuela
VG;VGB;Ilhas Virgens Britânicas;British Virgin Islands
VI;VIR;Ilhas Virgens Americanas;U.S. Virgin Islands
VN;VNM;Vietnã;Vietnam
VU;VUT;Vanuatu;Vanuatu
WF;WLF;Wallis e Futuna;Wallis and Futuna
WS;WSM;Samoa;Samoa
YE;YEM;Iêmen;Yemen
YT;MYT;Mayotte;Mayotte
ZA;ZAF;África do Sul;South Africa
ZM;ZMB;Zâmbia;Zambia
ZW;ZWE;Zimbábue;Zimbabwe
```

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E041 a E060 (todas as tabelas): `dados_00_convencoes.md` (seção 3) e `permissoes.md` (regra geral 2) dizem que cancelar é preencher `cancelado_em` com motivo, mas as tabelas de `dados_02_referencia.md` não listam `cancelado_em`, `cancelado_por` e `motivo_cancelamento`. Como G01, G02 e G10 têm papel na coluna "Cancela", as etapas criam as três colunas em todas as tabelas. Falta o contrato dizer, tabela a tabela, se elas entram e como convivem com `ativo` e com a vigência.
- E054: a função `parametro_fiscal_vigente` está no título do roteiro e não tem bloco `### funcao:` em `dados_11_visoes_e_funcoes.md`. A etapa usa a assinatura `parametro_fiscal_vigente(chave text, na_data date) → parametro_fiscal`.
- E054: `dados_11_visoes_e_funcoes.md` pede erro com código próprio (`CX001`...), mas não existe tabela de códigos no contrato. A etapa usa os códigos padrão `P0002` e `22023`.
- E054 e E211: os exemplos de chave no comentário de `parametro_fiscal` em `dados_02_referencia.md` (`TUS_DI_BASE`, `TUS_DUIMP_BASE`, `PIS_IMP_GERAL_PCT`) diferem dos nomes da seção 6 de `motor_de_custo.md` (`TUS_BASE`, `PIS_IMP_PCT`). Falta fixar a lista de chaves.
- E059 e E060: `documento_tipo` e `custo_categoria` aparecem em dois grupos de `permissoes.md`: G01 ("todas de `dados_02_referencia.md`") e G10 (pelo nome). As etapas seguem o G10. A tela `/config/custos` lista administrador e financeiro, e o G10 dá a escrita a coordenador e administrador.
- E045, E047 e E048: a tela `/cadastros/locais` dá edição a coordenador e administrador, mas `local_logistico`, `rota_logistica` e `tarifa_local` estão em G01 (só administrador). As etapas seguem `permissoes.md`.
- E041: o contrato pede `codigo_bacen` e `acordo_preferencial` em `pais`, e nenhum arquivo de `pesquisa/` traz a tabela de códigos de país do Banco Central nem a lista de acordos com preferência tarifária. As colunas ficam sem carga. A lista ISO de países também não está na pesquisa: foi posta no Anexo A.
- E043: o comentário da coluna `codigo` lista 10 termos (sem FAS) e o título da etapa pede 11. O contrato não define as chaves de `responsabilidades`: a etapa fixou 11 trechos. A pesquisa 06 só traz a divisão de cinco termos.
- E044: a tabela de códigos de unidade do Siscomex (`codigo_siscomex`) não está na pesquisa.
- E046: tara e medidas internas dos contêineres e todos os dados do contêiner refrigerado não estão na pesquisa.
- E050: o contrato pede `busca` mantida por gatilho e não nomeia a função de gatilho. A etapa usa `ncm_preparar()` e `trg_ncm_preparar`, e a mesma função calcula `capitulo`, `posicao` e `subposicao`.
- E051: o contrato não diz a `esfera` nem a `ordem_calculo` de cada tributo, e a tabela 3.7 de `motor_de_custo.md` não cita FCP nem Imposto Seletivo. A etapa pôs AFRMM como `setorial`, ordenou pelos passos do motor e deixou a recuperabilidade de FCP e IS nula.
- E052 e E056: `ncm_aliquota` e `ncm_exigencia` não têm chave única no contrato. Os conectores E238 e E237 ficam sem apoio do banco para repetir a carga sem duplicar.
- E055: o contrato não pede restrição de sobreposição entre regimes. A etapa cria uma restrição de exclusão por período, porque o motor escolhe o regime pela data.
- E056: o título do roteiro não pede carga e a E213 também carrega os órgãos anuentes. A etapa carrega, já completos, os 6 órgãos cujas siglas estão no contrato; a E213 usa `ON CONFLICT DO NOTHING` e só acrescenta os outros dois. Falta o roteiro dizer qual das duas etapas é dona dessa carga.
- E059: o contrato não define o formato dos itens de `campos_conferencia` (a E214 adotou `chave`, `rotulo` e `dica`).
- E047 e E058: as chaves únicas do contrato incluem colunas que aceitam nulo (`armador_parceiro_id`, `servico`, `vigencia_inicio`). As etapas usam `UNIQUE NULLS NOT DISTINCT`.
