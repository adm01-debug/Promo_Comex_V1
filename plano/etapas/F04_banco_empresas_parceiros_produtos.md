# F04 — Banco: empresas, parceiros e produtos

Esta fase cria as 11 tabelas de `plano/contrato/dados_03_empresas_parceiros_produtos.md` e a função `validar_cnpj`. Elas dizem quem importa (as empresas do grupo e as habilitações que precisam manter), quem presta serviço (despachante, agente de carga, trading, transportadora, banco, inspetora e os demais tipos de parceiro, com contatos, tabela de preço, avaliação e contrato de trading) e o que é importado (produto, conformidade regulatória, ficha no Catálogo do Portal Único e histórico de preço). Antes de começar precisam estar concluídas: E017 (modelo de migração e gatilhos padrão), E018 (`tenants` e as funções de empresa), E024 (chaves mestras do kit), E025 (funções de autorização), E035 (`anexo`) e, da F03, E041, E042, E044, E050, E056, E058 e E060. No fim da fase, as 11 tabelas existem com `tenant_id`, a política restritiva de empresa e as políticas do grupo de `plano/contrato/permissoes.md` (G03 a G06), sem nenhuma linha carregada. A carga real é das etapas E491 a E494 e os dados de demonstração são da E220. Seis colunas desta fase nascem sem chave estrangeira, porque apontam para tabela criada depois; a restrição entra na E167.

Como conferir a fase inteira: `supabase db reset` termina sem erro; `npm run teste:banco` passa em todos os arquivos de teste desta fase; e a consulta abaixo, no banco local (endereço em `supabase status`), devolve 11 linhas, todas com `rls = true`, `politicas = 4` e `restritivas = 1`.

```sql
select c.relname as tabela, c.relrowsecurity as rls,
       count(p.policyname) as politicas,
       count(p.policyname) filter (where p.permissive = 'RESTRICTIVE') as restritivas
from pg_class c
join pg_namespace n on n.oid = c.relnamespace
left join pg_policies p on p.schemaname = 'public' and p.tablename = c.relname
where n.nspname = 'public' and c.relkind = 'r' and c.relname in (
  'empresa','empresa_habilitacao','parceiro','parceiro_contato','parceiro_tabela_preco','parceiro_avaliacao',
  'trading_contrato','produto','produto_conformidade','produto_catalogo_pu','produto_preco_historico')
group by 1, 2 order by 1;
```

Contrato desta fase: `plano/contrato/dados_03_empresas_parceiros_produtos.md` (tabelas e domínios), `plano/contrato/dados_00_convencoes.md` (colunas padrão, nomes, multiempresa, ordem dos blocos da migração), `plano/contrato/permissoes.md` (grupos G03, G04, G05 e G06), `plano/contrato/fks_tardias.md` (colunas que nascem sem chave estrangeira) e `plano/contrato/dados_01_base_e_transversais.md` (seção A.2, chaves mestras).

Regras comuns da fase. Valem para todas as etapas abaixo; cada etapa cita só o que é próprio dela.

1. **Migração.** Um arquivo por etapa, criado a partir do modelo de migração da E017 (o caminho do modelo está na linha da E017 em `PROGRESSO.md`), na ordem de blocos de `plano/contrato/dados_00_convencoes.md`, seção 6. A estrutura do molde está em `pesquisa/08_padroes_do_ecossistema.md`, seção 9.8. Tudo idempotente; restrição criada dentro do `CREATE TABLE` ou em bloco `DO` que consulta `pg_constraint` antes.
2. **Colunas.** `id uuid PRIMARY KEY DEFAULT gen_random_uuid()`; `tenant_id uuid NOT NULL REFERENCES public.tenants(id)`; as colunas do contrato, na ordem do contrato; as três de cancelamento (regra 3); `created_at`, `updated_at`, `created_by`, `updated_by`.
3. **Cancelamento.** `cancelado_em timestamptz`, `cancelado_por uuid` e `motivo_cancelamento text`, como mandam `dados_00_convencoes.md` (seção 3) e a regra geral 2 de `permissoes.md`, com `ck_<tabela>_cancelamento CHECK (cancelado_em IS NULL OR nullif(btrim(motivo_cancelamento), '') IS NOT NULL)`. Cancelar é um `UPDATE` que grava as três colunas. Não crie política nem `GRANT` de `DELETE`.
4. **Domínios.** Coluna marcada `CK dom(x)` vira `CHECK` com nome `ck_<tabela>_<coluna>` e os valores copiados do bloco `### dominio: x` do contrato.
5. **Chaves estrangeiras e índices.** Nome `fk_<tabela>_<coluna>`, `ON DELETE RESTRICT`, salvo onde a etapa disser outra coisa. Crie `idx_<tabela>_tenant_id` em toda tabela e `idx_<tabela>_<coluna>` em toda coluna de chave estrangeira que não seja a primeira coluna de outro índice ou restrição única.
6. **Colunas tardias.** As seis colunas de `plano/contrato/fks_tardias.md` que são desta fase nascem como `uuid` sem `REFERENCES`, com índice e com o comentário "chave estrangeira criada na E167": `empresa_habilitacao.parceiro_id`, `parceiro_avaliacao.processo_id`, `produto.fornecedor_nacional_id`, `produto_catalogo_pu.fabricante_fornecedor_id`, `produto_preco_historico.fornecedor_exterior_id` e `produto_preco_historico.importador_nacional_id`.
7. **Gatilhos.** `a_fill_tenant_id` (`BEFORE INSERT`, executa `public.fill_tenant_id_from_profile()`, do molde) e o gatilho padrão de `updated_at` e autoria da E017 (`trg_<tabela>_updated_at`). Tabela filha recebe também `trg_fill_tenant_id_from_<tabela>` (`BEFORE INSERT`), que copia o `tenant_id` da mãe com a função `fill_tenant_id_from_<mãe>()` indicada na etapa, no padrão do molde (`pesquisa/08_padroes_do_ecossistema.md`, seção 9.8). Ele dispara depois de `a_fill_tenant_id`, então vale o valor da mãe: a filha nunca fica em empresa diferente, e a gravação sem sessão de usuário (função de borda, rotina) funciona. Toda função de gatilho criada nesta fase é `SECURITY DEFINER`, tem `SET search_path = public, pg_temp` e recebe `REVOKE ALL ON FUNCTION ... FROM PUBLIC, anon, authenticated`.
8. **Permissões.** Na mesma migração: `ENABLE ROW LEVEL SECURITY`; `REVOKE ALL ON public.<tabela> FROM PUBLIC, anon, authenticated` (o Supabase concede privilégios por padrão em tabela nova); `GRANT SELECT, INSERT, UPDATE ON public.<tabela> TO authenticated`; `GRANT ALL ON public.<tabela> TO service_role`; a política restritiva de empresa e três políticas do grupo, sempre com `DROP POLICY IF EXISTS` antes. Modelo:

```sql
-- toda tabela da fase: isolamento por empresa
create policy tenant_isolation_<tabela> on public.<tabela>
  as restrictive for all to authenticated
  using (public.tenant_in_my_group(tenant_id))
  with check (public.tenant_in_my_group(tenant_id));

-- leitura de todos da empresa (G03, G04 e G06)
create policy <tabela>_leitura_empresa on public.<tabela>
  for select to authenticated using (public.tenant_in_my_group(tenant_id));

-- leitura do G05: só quem vê valores financeiros
create policy <tabela>_leitura_financeiro on public.<tabela>
  for select to authenticated
  using ((select public.comex_ve_financeiro()) and public.tenant_in_my_group(tenant_id));

-- escrita: <editores> criam e alteram; só <canceladores> cancelam
create policy <tabela>_insere_<sufixo> on public.<tabela>
  for insert to authenticated
  with check ((select public.comex_papel_em(array[<editores>]::public.app_role[]))
    and (cancelado_em is null
         or (select public.comex_papel_em(array[<canceladores>]::public.app_role[]))));
create policy <tabela>_altera_<sufixo> on public.<tabela>
  for update to authenticated
  using (<a mesma condição do insert>) with check (<a mesma condição do insert>);
```

| Grupo | Leitura | Editores (`app_role`) | Canceladores (`app_role`) | Sufixo das políticas de escrita |
| --- | --- | --- | --- | --- |
| G03 Empresas | `_leitura_empresa` | `'admin','diretor'` | `'admin'` | `direcao` |
| G04 Parceiros | `_leitura_empresa` | `'buyer','coordinator','admin'` | `'coordinator','admin'` | `compras` |
| G05 Condições comerciais | `_leitura_financeiro` | `'coordinator','finance','admin'` | `'admin'` | `condicoes` |
| G06 Produtos | `_leitura_empresa` | `'buyer','coordinator','admin'` | `'coordinator','admin'` | `compras` |

9. **Sem carga.** Nenhuma etapa desta fase insere linha de negócio. A carga real é das etapas E491 a E494; a de demonstração, da E220.
10. **Prova.** O bloco `DO $prova$` do fim levanta exceção se faltar tabela, se a RLS estiver desligada, se não houver exatamente 4 políticas (uma restritiva), se faltar gatilho (dois na tabela mãe, três na filha) ou se alguma coluna tardia tiver chave estrangeira.
11. **Teste pgTAP.** Um arquivo por etapa em `supabase/tests/`, dentro de `BEGIN ... ROLLBACK`. Cada teste cria as próprias linhas de apoio (um grupo em `organizations`, uma empresa em `tenants` e o que mais precisar), com as colunas obrigatórias que a E018 criou. Nas tabelas mães (`empresa`, `parceiro`, `produto`), informe `tenant_id` no `INSERT`: sem sessão de usuário, o gatilho `a_fill_tenant_id` não preenche. Nas filhas, não informe: o teste confere que a linha herdou o `tenant_id` da mãe. Não dependa das sementes (`supabase/seeds/`). As cargas pequenas da F03 (países, estados, moedas e unidades) vêm das migrações e podem ser lidas pelo código (`BR`, `SP`, `BRL`, `USD`, `UN`). Cobre estrutura, restrições (caso feliz e ao menos duas recusas), recusa do papel `anon` (`42501`) e recusa de `INSERT` por usuário autenticado sem papel (`42501`). O teste papel a papel é da E198 e o de isolamento entre empresas é da E203.

### E061 — Criar a função validar_cnpj e a tabela empresa
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E041
- **Contrato:** tabela `empresa`, domínios `regime_empresa` e `radar_modalidade` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G03 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_validar_cnpj_empresa.sql`, `supabase/rollbacks/<carimbo>_revert_validar_cnpj_empresa.sql`, `supabase/tests/validar_cnpj_empresa.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017. Nesta etapa, a função vem **antes** da tabela, porque a restrição do CNPJ depende dela; é a única exceção à ordem dos blocos.
2. Crie `public.validar_cnpj(cnpj text) RETURNS boolean`, `LANGUAGE plpgsql`, `IMMUTABLE`, `STRICT`, `SET search_path = public, pg_temp`, com o algoritmo descrito em "Detalhes".
3. Aplique `REVOKE ALL ON FUNCTION public.validar_cnpj(text) FROM PUBLIC, anon` e `GRANT EXECUTE ON FUNCTION public.validar_cnpj(text) TO authenticated, service_role`. O papel `authenticated` precisa executar: a restrição de `empresa.cnpj` chama a função a cada gravação.
4. Crie a tabela `empresa` com as colunas do contrato e as das regras comuns 2 e 3.
5. Crie as chaves: `fk_empresa_empresa_tenant_id` (para `tenants`), `fk_empresa_uf_id`, `fk_empresa_matriz_id` (para a própria tabela), `uq_empresa_empresa_tenant_id`, `uq_empresa_finance_empresa_id` e `uq_empresa_cnpj`.
6. Crie `ck_empresa_cnpj_formato` (`cnpj ~ '^[0-9A-Z]{12}[0-9]{2}$'`), `ck_empresa_cnpj_digitos` (`public.validar_cnpj(cnpj)`), `ck_empresa_regime` (domínio `regime_empresa`), `ck_empresa_radar_modalidade` (domínio `radar_modalidade`, padrão `'nao_habilitada'`), `ck_empresa_radar_limite_usd` (`radar_limite_usd IS NULL OR radar_limite_usd > 0`) e `ck_empresa_matriz` (`matriz_id IS NULL OR matriz_id <> id`).
7. Crie os índices `idx_empresa_tenant_id`, `idx_empresa_uf_id` e `idx_empresa_matriz_id`; comente; ligue os dois gatilhos, a RLS, `REVOKE`, `GRANT`, `tenant_isolation_empresa` e as políticas do **G03**: `empresa_leitura_empresa`, `empresa_insere_direcao` e `empresa_altera_direcao`.
8. Feche com a prova (função existe, `anon` não executa, tabela, RLS, 4 políticas, 2 gatilhos), a reversão e o teste pgTAP.

**Detalhes que não podem faltar**
- Algoritmo de `validar_cnpj`. (a) Normaliza a entrada: tira ponto, barra, hífen e espaço e passa para maiúsculas. Depois disso, devolve falso se o texto não casar com `^[0-9A-Z]{12}[0-9]{2}$`: 14 posições, as 12 primeiras com dígito ou letra, as 2 últimas com dígito. (b) Devolve falso para `00000000000000`. (c) O valor de cada caractere é `ascii(caractere) - 48`: `0` a `9` valem 0 a 9; `A` a `Z` valem 17 a 42. (d) Primeiro dígito verificador: sobre as 12 primeiras posições, da direita para a esquerda, pesos 2, 3, 4, 5, 6, 7, 8, 9, 2, 3, 4, 5; some valor × peso; resto da divisão por 11; se o resto for menor que 2, o dígito é 0; senão, 11 menos o resto. (e) Segundo dígito: a mesma conta sobre as 13 posições (as 12 mais o primeiro dígito), com pesos 2 a 9 repetindo da direita para a esquerda. (f) Devolve verdadeiro se os dois dígitos calculados forem iguais às posições 13 e 14.
- Vetores de teste. Válidos: `11222333000181`, `00000000000191`, `12ABC34501DE35` (alfanumérico), `11.222.333/0001-81` (com máscara) e `12abc34501de35` (minúsculas). Inválidos: `11222333000180` e `12ABC34501DE36` (dígito errado), `1122233300018` (13 posições), `112223330001811` (15 posições), texto vazio, `12ABC34501DEA5` (letra no dígito) e `00000000000000`. Com entrada nula a função devolve nulo.
- A pesquisa só registra que o CNPJ alfanumérico existe e que a coluna deve ser texto de 14 caracteres (`pesquisa/07_fontes_gratuitas_e_apis.md`, seção 1). Confira a regra dos dígitos na página oficial da Receita Federal sobre o CNPJ alfanumérico antes de fechar a PR; se divergir, vale a fonte oficial e a divergência entra na PR.
- A função aceita máscara e minúsculas para dar a mesma resposta que o utilitário do front: a E457 testa os dois com os mesmos vetores. A coluna `empresa.cnpj`, porém, guarda só o CNPJ limpo, com 14 caracteres em maiúsculas: quem garante é `ck_empresa_cnpj_formato`, e a tela normaliza antes de gravar (campo de CNPJ da E305). A E096 (`importador_cnpj`) e o conector da E241 reutilizam a função.
- `empresa_tenant_id` é a empresa do grupo que a linha detalha; `tenant_id` é a coluna padrão de isolamento. Grave as duas com o mesmo valor. O contrato não pede restrição para isso; o teste insere com as duas iguais.
- O cadastro mestre das empresas é do Finance: `finance_empresa_id` guarda a chave de lá e é preenchida na integração (E290). Não declare `empresa` em `chave_mestra_alvo`: no registro do kit, a entidade `empresa` aponta para `singu_empresa_id` (`pesquisa/08_padroes_do_ecossistema.md`, seção 2.3), que é outra coisa. Registre a divergência em `PROGRESSO.md`, seção "Decisões pendentes do dono".
- `radar_limite_usd` é o limite por período de seis meses da modalidade `limitada` (US$ 50.000 ou US$ 150.000, `pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 5.2). Em `expressa` e `ilimitada` fica nulo. `regime` e `contribuinte_icms` definem os tributos recuperáveis no motor de custo (`plano/contrato/motor_de_custo.md`, seção 3.7).

**Pronto quando**
- [ ] `validar_cnpj` devolve o resultado esperado para os 5 vetores válidos e os 7 inválidos.
- [ ] A função é `IMMUTABLE`, `anon` não a executa e `authenticated` executa.
- [ ] O teste insere uma empresa com CNPJ `12ABC34501DE35`, `regime = 'lucro_presumido'` e UF `SP`, e lê `radar_modalidade = 'nao_habilitada'` e `contribuinte_icms = true`.
- [ ] O teste recusa CNPJ com dígito errado (`23514`), CNPJ gravado com máscara (`23514`), CNPJ repetido (`23505`), segunda linha para o mesmo `empresa_tenant_id` (`23505`), `regime = 'mei'` (`23514`) e `matriz_id` igual ao próprio `id` (`23514`).
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado, autenticado sem papel não insere.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `validar_cnpj_empresa.test.sql` verde). No banco local:

```sql
select public.validar_cnpj('11222333000181') as a, public.validar_cnpj('12ABC34501DE35') as b,
       public.validar_cnpj('11.222.333/0001-81') as c, public.validar_cnpj('11222333000180') as d,
       public.validar_cnpj('00000000000000') as e;
-- esperado: t | t | t | f | f
select conname, pg_get_constraintdef(oid) from pg_constraint
where conrelid = 'public.empresa'::regclass and conname like 'ck_empresa_cnpj%' order by 1;
-- esperado: ck_empresa_cnpj_digitos CHECK (validar_cnpj(cnpj)) | ck_empresa_cnpj_formato CHECK ((cnpj ~ '^[0-9A-Z]{12}[0-9]{2}$'::text))
```

**Não fazer**
- Não carregue empresa nenhuma: a empresa real entra na E491.
- Não copie cadastro do Finance nem crie tabela de sócios: o Comex guarda só a chave.
- Não use a função para `parceiro.documento`: aquele campo aceita registro estrangeiro.

### E062 — Criar empresa_habilitacao
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E056, E061
- **Contrato:** tabela `empresa_habilitacao` e domínio `tipo_habilitacao` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G03 (`plano/contrato/permissoes.md`); coluna tardia em `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_empresa_habilitacao.sql`, `supabase/rollbacks/<carimbo>_revert_empresa_habilitacao.sql`, `supabase/tests/empresa_habilitacao.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `empresa_habilitacao`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_empresa_habilitacao_empresa_id`, `fk_empresa_habilitacao_orgao_id` (para `orgao_anuente`) e `fk_empresa_habilitacao_anexo_id` (para `anexo`).
3. Crie `parceiro_id uuid` **sem** chave estrangeira (regra comum 6): `parceiro` nasce na E063.
4. Crie `ck_empresa_habilitacao_tipo` (domínio `tipo_habilitacao`), `ck_empresa_habilitacao_situacao` (lista do contrato: `ativa`, `em_andamento`, `vencida`, `suspensa`, `nao_possui`) e `ck_empresa_habilitacao_validade` (`emitido_em IS NULL OR valido_ate IS NULL OR valido_ate >= emitido_em`).
5. Crie os índices do contrato `idx_empresa_habilitacao_empresa_id_tipo` em `(empresa_id, tipo)` e `idx_empresa_habilitacao_valido_ate` em `(valido_ate)`, e os de apoio em `tenant_id`, `orgao_id`, `parceiro_id` e `anexo_id`.
6. Crie a função de gatilho `public.fill_tenant_id_from_empresa()` (regra comum 7): quando `NEW.empresa_id` não é nulo, copia para `NEW.tenant_id` o `tenant_id` da linha de `empresa`. A E067 reutiliza.
7. Comente; ligue os dois gatilhos padrão e `trg_fill_tenant_id_from_empresa_habilitacao`; ligue RLS, `REVOKE`, `GRANT`, `tenant_isolation_empresa_habilitacao` e as políticas do **G03**: `empresa_habilitacao_leitura_empresa`, `empresa_habilitacao_insere_direcao` e `empresa_habilitacao_altera_direcao`.
8. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Uso de cada tipo: `radar` é a habilitação no comércio exterior; `anatel_cadastro`, `inmetro_registro`, `ibama_ctf` e `anvisa_afe` são cadastros em órgão e usam `orgao_id`; `vinculo_adquirente` é o vínculo com a trading no Portal Único e usa `parceiro_id`; `procuracao_despachante` também usa `parceiro_id`; `certificado_digital` não usa nenhum dos dois.
- Conta e ordem e encomenda exigem o vínculo no Portal Único antes do registro da declaração (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1). A lista de verificação da etapa de planejamento confere a linha `vinculo_adquirente` com `situacao = 'ativa'`.
- A habilitação cai depois de doze meses sem operação (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 5.3). Na linha de tipo `radar`, `valido_ate` guarda essa data, calculada por quem cadastra.
- `valido_ate` alimenta a regra de alerta `HABILITACAO_VENCENDO` (60 e 30 dias antes, seção 5 do manual). O índice por `valido_ate` existe para essa rotina. A regra é carregada na E217.
- A tabela guarda histórico: pode haver várias linhas do mesmo tipo para a mesma empresa (renovações). Não crie chave única.
- A modalidade e o limite do Radar ficam em `empresa`; aqui fica o documento, com número, validade e anexo.
- `situacao` não muda sozinha nesta etapa: quem atualiza é a pessoa, pela tela `/cadastros/empresas` (E443).

**Pronto quando**
- [ ] A tabela tem as colunas do contrato; `parceiro_id` existe sem chave estrangeira e com índice.
- [ ] O teste insere uma habilitação `radar`, `situacao = 'ativa'`, com `valido_ate` no futuro, para uma empresa de teste.
- [ ] O teste recusa `tipo = 'alvara'` (`23514`), `situacao = 'cancelada'` (`23514`), `empresa_id` inexistente (`23503`) e `valido_ate` anterior a `emitido_em` (`23514`).
- [ ] O teste insere duas linhas do mesmo tipo para a mesma empresa sem erro.
- [ ] A habilitação inserida sem `tenant_id` herda o da empresa; `fill_tenant_id_from_empresa()` não é executável por `anon` nem por `authenticated`.
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `empresa_habilitacao.test.sql` verde). No banco local:

```sql
select string_agg(confrelid::regclass::text, ', ' order by confrelid::regclass::text)
from pg_constraint
where conrelid = 'public.empresa_habilitacao'::regclass and contype = 'f';
-- esperado: anexo, empresa, orgao_anuente, tenants  (nenhuma chave para parceiro)
```

**Não fazer**
- Não crie a chave estrangeira de `parceiro_id`: é da E167.
- Não crie a regra de alerta nem a rotina que avisa do vencimento: são da E217 e da E191.

### E063 — Criar parceiro
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E024, E025, E041
- **Contrato:** tabela `parceiro` e domínio `tipo_parceiro` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G04 (`plano/contrato/permissoes.md`); chaves mestras (`plano/contrato/dados_01_base_e_transversais.md`, seção A.2)
- **Arquivos:** `supabase/migrations/<carimbo>_parceiro.sql`, `supabase/rollbacks/<carimbo>_revert_parceiro.sql`, `supabase/tests/parceiro.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `parceiro`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_parceiro_pais_id` e `fk_parceiro_uf_id`.
3. Crie `ck_parceiro_tipo` (os 17 valores do domínio `tipo_parceiro`), `ck_parceiro_scac` (`scac ~ '^[A-Z]{2,4}$'`, quando preenchido) e `ck_parceiro_nota` (`nota IS NULL OR nota BETWEEN 1 AND 5`).
4. Crie o índice do contrato `idx_parceiro_tipo_ativo` em `(tipo, ativo)` e os de apoio `idx_parceiro_tenant_id`, `idx_parceiro_pais_id`, `idx_parceiro_uf_id`, `idx_parceiro_singu_fornecedor_id` e `idx_parceiro_singu_transportadora_id`.
5. Comente; ligue os dois gatilhos, RLS, `REVOKE`, `GRANT`, `tenant_isolation_parceiro` e as políticas do **G04**: `parceiro_leitura_empresa`, `parceiro_insere_compras` e `parceiro_altera_compras`.
6. Declare a tabela nas chaves mestras do kit: `INSERT INTO public.chave_mestra_alvo (tabela, entidade) VALUES ('parceiro', 'fornecedor') ON CONFLICT (tabela) DO NOTHING`. Antes, confira os nomes das colunas no modelo do kit em `supabase/promo-tarefas/` (arquivo de chaves mestras).
7. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Um parceiro tem um tipo só. A mesma empresa que é agente de carga e despachante vira duas linhas.
- `singu_fornecedor_id` e `singu_transportadora_id` são chaves do Singu, dono do cadastro de fornecedor nacional. Não têm chave estrangeira e nascem nulas; são preenchidas pelo tratador de eventos `empresa.criada` e `empresa.atualizada` (E288) e pela integração da E291.
- `chave_mestra_alvo` aceita uma entidade por tabela. O contrato pede `fornecedor` ou `transportadora`, conforme o tipo: declare `fornecedor` e deixe `singu_transportadora_id` só como coluna com índice e comentário. Não rode `chaves_mestras_aplicar()` sem ler o modelo do kit: ela não pode criar coluna nova nesta tabela. Relate a limitação na PR.
- `documento` guarda CNPJ ou registro estrangeiro, em texto livre. Não aplique `validar_cnpj` por restrição; a tela valida quando o país é o Brasil (E442).
- `scac` é o código do armador (exemplos do contrato: `COSU`, `MAEU`, `MSCU`); `prefixos_conteiner` guarda os prefixos de contêiner do armador e serve para sugerir o armador a partir do número do contêiner; `iata` é da companhia aérea. Os três só fazem sentido nos tipos `armador` e `cia_aerea`.
- `atende_locais` é vetor de `id` de `local_logistico`. Vetor não tem chave estrangeira: a tela só oferece locais existentes.
- `nota` é a média das avaliações e é mantida pelo gatilho da E066. Ninguém digita.
- G04: comprador, coordenador e administrador criam e alteram; só coordenador e administrador cancelam; todos da empresa leem. A tela `/cadastros/parceiros` do contrato cita edição só por coordenador e administrador: vale `permissoes.md` nas políticas, e a divergência está nas lacunas deste arquivo.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, com `prefixos_conteiner` e `atende_locais` de padrão `'{}'` e `ativo` de padrão `true`.
- [ ] O teste insere um despachante no Brasil e um armador com `scac = 'TSTU'` e `prefixos_conteiner = ARRAY['TSTU']`.
- [ ] O teste recusa `tipo = 'fornecedor'` (`23514`), `scac = 'abc'` (`23514`), `nota = 7` (`23514`) e `pais_id` inexistente (`23503`).
- [ ] `chave_mestra_alvo` tem a linha `parceiro` → `fornecedor`.
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado, autenticado sem papel não insere.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `parceiro.test.sql` verde). No banco local:

```sql
select entidade from public.chave_mestra_alvo where tabela = 'parceiro';
-- esperado: fornecedor
select policyname, permissive, cmd from pg_policies
where schemaname = 'public' and tablename = 'parceiro' order by 1;
-- esperado: parceiro_altera_compras PERMISSIVE UPDATE | parceiro_insere_compras PERMISSIVE INSERT
--           | parceiro_leitura_empresa PERMISSIVE SELECT | tenant_isolation_parceiro RESTRICTIVE ALL
```

**Não fazer**
- Não cadastre fornecedor estrangeiro aqui: ele é `fornecedor_exterior` (E071).
- Não copie cadastro do Singu nem chame o Singu: a integração é da E291.
- Não carregue parceiros: os reais entram na E491.

### E064 — Criar parceiro_contato
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E063
- **Contrato:** tabela `parceiro_contato` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G04 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_parceiro_contato.sql`, `supabase/rollbacks/<carimbo>_revert_parceiro_contato.sql`, `supabase/tests/parceiro_contato.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `parceiro_contato`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_parceiro_contato_parceiro_id` com `ON DELETE CASCADE`: a convenção permite cascata em tabela `*_contato`, que não existe sem a mãe (`plano/contrato/dados_00_convencoes.md`, seção 7).
3. Crie `ck_parceiro_contato_nome` (`btrim(nome) <> ''`) e `ck_parceiro_contato_email` (`email IS NULL OR email ~ '^[^@[:space:]]+@[^@[:space:]]+$'`).
4. Crie os índices `idx_parceiro_contato_parceiro_id` e `idx_parceiro_contato_tenant_id`.
5. Crie a função de gatilho `public.fill_tenant_id_from_parceiro()` (regra comum 7): quando `NEW.parceiro_id` não é nulo, copia para `NEW.tenant_id` o `tenant_id` da linha de `parceiro`. A E065 e a E066 reutilizam.
6. Comente; ligue os dois gatilhos padrão e `trg_fill_tenant_id_from_parceiro_contato`; ligue RLS, `REVOKE`, `GRANT`, `tenant_isolation_parceiro_contato` e as políticas do **G04**: `parceiro_contato_leitura_empresa`, `parceiro_contato_insere_compras` e `parceiro_contato_altera_compras`.
7. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- A cascata só vale para quem tem `DELETE`, que é o `service_role`. Pela tela nada é apagado: o contato é cancelado com motivo ou desativado (`ativo = false`).
- `recebe_alertas = true` marca contato externo que recebe aviso sem ter login. `papeis_alerta` lista os tipos de aviso que ele recebe. O envio é da E268 e da E269: contato com telefone brasileiro recebe um link que abre a conversa no Zapp para uma pessoa revisar e enviar; o sistema não manda mensagem automática a terceiro (`plano/contrato/integracoes.md`, função `notificacoes-enviar`).
- `idioma` tem padrão `'pt'`. O contrato não fecha a lista; os idiomas do sistema são `pt`, `en` e `zh`.
- `principal` marca o contato preferido do parceiro. O contrato não pede unicidade: a tela cuida de desmarcar o anterior.
- `telefone` e `whatsapp` ficam em texto, com código do país quando for de fora do Brasil.
- `processo_participante` aponta para esta tabela (`parceiro_contato_id`).
- O contato herda o `tenant_id` do parceiro pelo gatilho `trg_fill_tenant_id_from_parceiro_contato`; quem insere não precisa informar.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato, com `idioma` de padrão `'pt'`, `principal` e `recebe_alertas` de padrão `false`, `papeis_alerta` de padrão `'{}'` e `ativo` de padrão `true`.
- [ ] O teste insere dois contatos para um parceiro de teste, um deles `principal`.
- [ ] O teste recusa `nome` em branco (`23514`), `email = 'sem-arroba'` (`23514`) e `parceiro_id` inexistente (`23503`).
- [ ] A chave estrangeira tem `ON DELETE CASCADE` (`confdeltype = 'c'`).
- [ ] O contato inserido sem `tenant_id` herda o do parceiro; `fill_tenant_id_from_parceiro()` não é executável por `anon` nem por `authenticated`.
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `parceiro_contato.test.sql` verde). No banco local:

```sql
select confdeltype from pg_constraint where conname = 'fk_parceiro_contato_parceiro_id';
-- esperado: c
select has_table_privilege('authenticated', 'public.parceiro_contato', 'DELETE');
-- esperado: false
```

**Não fazer**
- Não crie envio de mensagem nem preferência de notificação: são da E268 e da E269.
- Não crie contato de fornecedor estrangeiro aqui: é `fornecedor_contato` (E072).

### E065 — Criar parceiro_tabela_preco
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E042, E060, E063, E064
- **Contrato:** tabela `parceiro_tabela_preco` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G05 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_parceiro_tabela_preco.sql`, `supabase/rollbacks/<carimbo>_revert_parceiro_tabela_preco.sql`, `supabase/tests/parceiro_tabela_preco.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `parceiro_tabela_preco`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_parceiro_tabela_preco_parceiro_id`, `fk_parceiro_tabela_preco_custo_categoria_id`, `fk_parceiro_tabela_preco_moeda_id` e `fk_parceiro_tabela_preco_anexo_id`.
3. Crie `ck_parceiro_tabela_preco_base` (lista do contrato: `fixo`, `pct_cif`, `pct_fob`, `por_conteiner`, `por_processo`, `por_kg`, `por_m3`, `por_dia`), `ck_parceiro_tabela_preco_valores` (`valor >= 0`; `minimo >= 0` e `maximo >= 0` quando preenchidos; `maximo >= minimo` quando os dois existem) e `ck_parceiro_tabela_preco_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
4. Crie os índices `idx_parceiro_tabela_preco_parceiro_id_servico` em `(parceiro_id, servico, vigencia_inicio DESC)`, `idx_parceiro_tabela_preco_tenant_id`, `idx_parceiro_tabela_preco_custo_categoria_id`, `idx_parceiro_tabela_preco_moeda_id` e `idx_parceiro_tabela_preco_anexo_id`.
5. Comente; ligue os dois gatilhos padrão e `trg_fill_tenant_id_from_parceiro_tabela_preco`, com `fill_tenant_id_from_parceiro()` (E064); ligue RLS, `REVOKE`, `GRANT` e `tenant_isolation_parceiro_tabela_preco`.
6. Crie as políticas do **G05**: `parceiro_tabela_preco_leitura_financeiro`, `parceiro_tabela_preco_insere_condicoes` e `parceiro_tabela_preco_altera_condicoes`.
7. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- G05: leem comprador, coordenador, financeiro, diretor e administrador (`comex_ve_financeiro()`); criam e alteram coordenador, financeiro e administrador; só administrador cancela. Leitor e assistente não veem preço combinado: para eles o `SELECT` devolve zero linhas, sem erro.
- Com `base` em `pct_cif` ou `pct_fob`, `valor` é percentual (1,5% é `1.5000`); nas outras bases é dinheiro na moeda de `moeda_id`. `minimo` e `maximo` são sempre dinheiro. Escreva isso nos comentários.
- `servico` é texto livre; use os nomes do contrato (`honorario_despacho`, `sda`, `frete_rodoviario`, `taxa_administracao`). `custo_categoria_id` liga o preço à categoria de custo, para o simulador pré-preencher a despesa e para comparar com o realizado.
- Preço combinado não é sobrescrito: quando muda, feche `vigencia_fim` e insira linha nova. O preço vigente em uma data é o de maior `vigencia_inicio` não posterior à data.
- Duas leituras dependem desta tabela: o simulador, que pré-preenche despesas de despachante, transporte e trading (`plano/contrato/motor_de_custo.md`, seção 3.6), e a regra de alerta `DESPESA_ACIMA_DA_TABELA`, que compara a despesa lançada pelo parceiro com o preço combinado.
- `anexo_id` aponta para a proposta ou tabela assinada. Anexo de condição comercial segue a mesma restrição de leitura.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato e quatro chaves estrangeiras de negócio, além de `tenant_id`.
- [ ] O teste insere um honorário de teste (`servico = 'honorario_despacho'`, `base = 'por_processo'`, `valor = 1500.0000`, moeda `BRL`, `vigencia_inicio` informada).
- [ ] O teste recusa `base = 'por_hora'` (`23514`), `valor` negativo (`23514`), `maximo` menor que `minimo` (`23514`), `vigencia_fim` anterior ao início (`23514`) e `moeda_id` inexistente (`23503`).
- [ ] A política de leitura usa `comex_ve_financeiro()`.
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `parceiro_tabela_preco.test.sql` verde). No banco local:

```sql
select policyname, cmd, qual like '%comex_ve_financeiro%' as usa_financeiro from pg_policies
where schemaname = 'public' and tablename = 'parceiro_tabela_preco' and cmd = 'SELECT';
-- esperado: parceiro_tabela_preco_leitura_financeiro | SELECT | true
```

**Não fazer**
- Não crie a comparação de despesa com a tabela nem o alerta: são da E191 e da E217.
- Não crie `despesa_parceiro`: é da E144.

### E066 — Criar parceiro_avaliacao
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E063, E064
- **Contrato:** tabela `parceiro_avaliacao` e coluna `parceiro.nota` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G04 (`plano/contrato/permissoes.md`); coluna tardia em `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_parceiro_avaliacao.sql`, `supabase/rollbacks/<carimbo>_revert_parceiro_avaliacao.sql`, `supabase/tests/parceiro_avaliacao.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `parceiro_avaliacao`, colunas do contrato e das regras comuns 2 e 3. Dê a `avaliado_por` o padrão `auth.uid()`.
2. Crie `fk_parceiro_avaliacao_parceiro_id`. Crie `processo_id uuid` **sem** chave estrangeira (regra comum 6): `processo_importacao` nasce na E112.
3. Crie `ck_parceiro_avaliacao_notas` (cada uma das quatro notas é nula ou está entre 1 e 5) e `ck_parceiro_avaliacao_conteudo` (ao menos uma nota ou o `comentario` preenchido).
4. Crie os índices `idx_parceiro_avaliacao_parceiro_id`, `idx_parceiro_avaliacao_processo_id` e `idx_parceiro_avaliacao_tenant_id`, e o único parcial `uq_parceiro_avaliacao_processo_avaliador` em `(parceiro_id, processo_id, avaliado_por) WHERE processo_id IS NOT NULL AND cancelado_em IS NULL`.
5. Crie a função de gatilho `public.parceiro_avaliacao_atualizar_nota()` (regra comum 7) e o gatilho `trg_parceiro_avaliacao_nota`, `AFTER INSERT OR UPDATE` em `parceiro_avaliacao`, por linha.
6. Comente; ligue os dois gatilhos padrão e `trg_fill_tenant_id_from_parceiro_avaliacao`, com `fill_tenant_id_from_parceiro()` (E064); ligue RLS, `REVOKE`, `GRANT` e `tenant_isolation_parceiro_avaliacao`.
7. Crie as políticas do **G04**: `parceiro_avaliacao_leitura_empresa`, `parceiro_avaliacao_insere_compras` e `parceiro_avaliacao_altera_compras`. No `WITH CHECK` da política de inserção, acrescente `AND avaliado_por = (select auth.uid())`.
8. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Regra da nota do parceiro: `parceiro.nota` é a média, arredondada a uma casa, de todas as notas preenchidas (prazo, comunicação, custo e qualidade) das avaliações não canceladas do parceiro. Sem nota nenhuma, fica nula. É a mesma regra que a E078 aplica a `fornecedor_exterior.nota_geral`.
- O gatilho recalcula o parceiro da linha nova. Se o `UPDATE` trocar `parceiro_id`, recalcule também o parceiro antigo. Cancelar uma avaliação é um `UPDATE` e também dispara o recálculo.
- A função é `SECURITY DEFINER` porque grava em `parceiro` em nome do sistema; ela só altera a coluna `nota` do parceiro da avaliação.
- Cada pessoa avalia o parceiro uma vez por processo: a segunda tentativa é recusada com `23505`. Avaliação sem processo não tem esse limite. Ninguém avalia em nome de outro: a política de inserção exige `avaliado_por` igual ao usuário da sessão.
- O contrato define `parceiro.nota` como "média das avaliações" e não diz quem a mantém. Esta etapa assume o gatilho; a decisão está nas lacunas deste arquivo.
- A avaliação é pedida no encerramento do processo: "Fornecedor e parceiros avaliados" é item obrigatório da etapa 14 (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 2). `processo_id` liga a avaliação ao processo; avaliação avulsa fica com `processo_id` nulo.
- `avaliado_por` guarda `auth.users.id` de quem avaliou. Em teste sem sessão, informe o valor. A avaliação herda o `tenant_id` do parceiro.
- G04: comprador, coordenador e administrador criam e alteram; só coordenador e administrador cancelam.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato; `processo_id` existe sem chave estrangeira e com índice.
- [ ] Com uma avaliação de notas 4, 5, 3 e 4, `parceiro.nota` fica `4.0`. Com uma segunda, de outra pessoa, só com `nota_prazo = 2`, fica `3.6`.
- [ ] Cancelar a segunda avaliação, com motivo, devolve `parceiro.nota` a `4.0`.
- [ ] O teste recusa `nota_prazo = 6` (`23514`), `nota_custo = 0` (`23514`), avaliação sem nota e sem comentário (`23514`), `parceiro_id` inexistente (`23503`) e a segunda avaliação da mesma pessoa no mesmo processo (`23505`).
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `parceiro_avaliacao.test.sql` verde). No banco local:

```sql
select tgname from pg_trigger
where tgrelid = 'public.parceiro_avaliacao'::regclass and not tgisinternal order by 1;
-- esperado: a_fill_tenant_id, trg_fill_tenant_id_from_parceiro_avaliacao, trg_parceiro_avaliacao_nota
--           e o gatilho padrão de updated_at da E017
select has_function_privilege('authenticated', 'public.parceiro_avaliacao_atualizar_nota()', 'EXECUTE');
-- esperado: false
```

**Não fazer**
- Não crie a chave estrangeira de `processo_id`: é da E167.
- Não crie a avaliação de fornecedor estrangeiro: é `fornecedor_avaliacao` (E078).
- Não crie visão de desempenho de parceiros: os relatórios são da E448.

### E067 — Criar trading_contrato
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E041, E058, E061, E062, E063
- **Contrato:** tabela `trading_contrato` e domínio `modalidade_importacao` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G05 (`plano/contrato/permissoes.md`)
- **Arquivos:** `supabase/migrations/<carimbo>_trading_contrato.sql`, `supabase/rollbacks/<carimbo>_revert_trading_contrato.sql`, `supabase/tests/trading_contrato.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**Correções das simulações (valem sobre o texto abaixo)**
- Coluna nova `pct_sinal_encomenda`, usada pelo alerta `ADIANTAMENTO_NA_ENCOMENDA`.

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `trading_contrato`, colunas do contrato e das regras comuns 2 e 3.
2. Crie as chaves estrangeiras `fk_trading_contrato_parceiro_id`, `fk_trading_contrato_empresa_id`, `fk_trading_contrato_uf_desembaraco_id` (para `uf`), `fk_trading_contrato_beneficio_fiscal_id` (para `beneficio_fiscal_uf`) e `fk_trading_contrato_anexo_id`.
3. Crie `ck_trading_contrato_modalidade` com `modalidade IN ('conta_e_ordem', 'encomenda')`: são os dois valores do domínio `modalidade_importacao` que valem para trading.
4. Crie `ck_trading_contrato_base_taxa` (lista do contrato: `cif`, `fob`, `valor_nf`, `custo_total`), `ck_trading_contrato_percentuais` (`taxa_administracao_pct` e `repasse_beneficio_pct` entre 0 e 100, `taxa_minima_brl >= 0`, quando preenchidos) e `ck_trading_contrato_vigencia` (`vigencia_fim IS NULL OR vigencia_fim >= vigencia_inicio`).
5. Crie um índice de apoio para cada chave estrangeira e `idx_trading_contrato_tenant_id`.
6. Comente; ligue os dois gatilhos padrão e `trg_fill_tenant_id_from_trading_contrato`, com `fill_tenant_id_from_empresa()` (E062): o contrato é da empresa e herda o `tenant_id` dela. Ligue RLS, `REVOKE`, `GRANT`, `tenant_isolation_trading_contrato` e as políticas do **G05**: `trading_contrato_leitura_financeiro`, `trading_contrato_insere_condicoes` e `trading_contrato_altera_condicoes`.
7. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- O que muda por modalidade (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.1). Conta e ordem: a empresa compra e paga o exterior, a trading registra a declaração, e o ICMS é do estado da empresa. Encomenda: a trading compra com recursos dela e revende, e o ICMS é do estado da trading. Importação direta não tem contrato de trading: o valor `direta` é recusado aqui.
- `beneficio_fiscal_id` é o benefício estadual que a trading usa. Na conta e ordem ele não vale para a empresa; o motor só o aplica na encomenda (`plano/contrato/motor_de_custo.md`, seções 3.4 e 3.5). Não bloqueie o campo: ele é informativo nos dois casos.
- O motor lê deste contrato: `taxa_administracao_pct`, `base_taxa`, `taxa_minima_brl`, `repasse_beneficio_pct` e a UF de desembaraço. A taxa da trading é `taxa_administracao_pct` × base, respeitado o mínimo.
- `vinculo_portal_unico_em` é a data do vínculo de adquirente ou encomendante no Portal Único, que precisa existir antes do registro da declaração. Nulo quer dizer "ainda sem vínculo"; a lista de verificação do planejamento cobra.
- O `parceiro_id` deve ser um parceiro de `tipo = 'trading'`. Um `CHECK` não lê outra tabela e o contrato não pede gatilho: a tela `/cadastros/tradings` (E443) só oferece parceiros desse tipo.
- G05: leitura por `comex_ve_financeiro()`; coordenador, financeiro e administrador criam e alteram; só administrador cancela.
- `processo_importacao` e `simulacao_custo` apontam para esta tabela (`trading_contrato_id`).

**Pronto quando**
- [ ] A tabela tem as colunas do contrato e cinco chaves estrangeiras de negócio, além de `tenant_id`.
- [ ] O teste insere um contrato de `encomenda` com `taxa_administracao_pct = 3.000`, `base_taxa = 'cif'`, `repasse_beneficio_pct = 50.00` e UF de desembaraço `SC`.
- [ ] O teste recusa `modalidade = 'direta'` (`23514`), `base_taxa = 'lucro'` (`23514`), `repasse_beneficio_pct = 120` (`23514`), `vigencia_fim` anterior ao início (`23514`) e `empresa_id` inexistente (`23503`).
- [ ] A política de leitura usa `comex_ve_financeiro()`.
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `trading_contrato.test.sql` verde). No banco local:

```sql
select pg_get_constraintdef(oid) from pg_constraint where conname = 'ck_trading_contrato_modalidade';
-- esperado: CHECK ((modalidade = ANY (ARRAY['conta_e_ordem'::text, 'encomenda'::text])))
select count(*) from pg_constraint
where conrelid = 'public.trading_contrato'::regclass and contype = 'f';
-- esperado: 6 (tenants, parceiro, empresa, uf, beneficio_fiscal_uf e anexo)
```

**Não fazer**
- Não carregue contrato nenhum: o contrato real depende da decisão D-12 do dono e entra na E491.
- Não calcule taxa de trading nem ganho fiscal no banco: é do motor de custo (E232).

### E068 — Criar produto, com cubagem calculada e busca
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E024, E025, E044, E050
- **Contrato:** tabela `produto` e domínio `status_produto` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G06 (`plano/contrato/permissoes.md`); coluna tardia em `plano/contrato/fks_tardias.md`; chaves mestras (`plano/contrato/dados_01_base_e_transversais.md`, seção A.2)
- **Arquivos:** `supabase/migrations/<carimbo>_produto.sql`, `supabase/rollbacks/<carimbo>_revert_produto.sql`, `supabase/tests/produto.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `produto`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `caixa_cbm` como coluna gerada: `numeric(8,4) GENERATED ALWAYS AS (round(caixa_comprimento_cm * caixa_largura_cm * caixa_altura_cm / 1000000.0, 4)) STORED`.
3. Crie `fk_produto_ncm_id` e `fk_produto_unidade_id`. Crie `fornecedor_nacional_id uuid` **sem** chave estrangeira (regra comum 6): `importador_nacional` nasce na E095.
4. Crie `uq_produto_codigo` e `uq_produto_gifts_produto_id`.
5. Crie `ck_produto_ncm_confianca` (lista do contrato: `sugerida`, `conferida`, `consulta_formal`), `ck_produto_status` (domínio `status_produto`, padrão `'ideia'`), `ck_produto_especificacoes` (`jsonb_typeof(especificacoes) = 'object'`) e `ck_produto_medidas` (toda medida, peso, quantidade por caixa, preço e volume anual preenchido é maior que zero).
6. Crie os índices do contrato `idx_produto_ncm_id`, `idx_produto_status` e `idx_produto_busca`, este GIN sobre `to_tsvector('portuguese'::regconfig, coalesce(nome, '') || ' ' || coalesce(descricao, ''))`. Crie os de apoio `idx_produto_tenant_id`, `idx_produto_unidade_id`, `idx_produto_fornecedor_nacional_id` e `idx_produto_gifts_variante_id`.
7. Comente; ligue os dois gatilhos, RLS, `REVOKE`, `GRANT`, `tenant_isolation_produto` e as políticas do **G06**: `produto_leitura_empresa`, `produto_insere_compras` e `produto_altera_compras`.
8. Declare a tabela nas chaves mestras: `INSERT INTO public.chave_mestra_alvo (tabela, entidade) VALUES ('produto', 'produto') ON CONFLICT (tabela) DO NOTHING`, conferindo os nomes das colunas no modelo do kit em `supabase/promo-tarefas/`.
9. Feche com prova (inclusive `caixa_cbm` gerada e `fornecedor_nacional_id` sem chave), reversão e teste pgTAP.

**Detalhes que não podem faltar**
- `caixa_cbm` é o volume da caixa em metros cúbicos: comprimento × largura × altura, em centímetros, dividido por 1.000.000. Se faltar uma das três medidas, fica nula. Ninguém grava nessa coluna: `INSERT` ou `UPDATE` com valor nela dá erro `428C9`.
- Busca: a consulta precisa repetir a mesma expressão do índice para usá-lo: `to_tsvector('portuguese'::regconfig, coalesce(nome, '') || ' ' || coalesce(descricao, '')) @@ plainto_tsquery('portuguese', <termo>)`. O contrato pede índice de expressão nesta tabela, sem coluna `busca`; `unaccent` não entra, porque não é imutável e não pode ficar em índice de expressão. Relate na PR a diferença em relação à seção 9 de `dados_00_convencoes.md`.
- `codigo` é obrigatório e único, e nesta etapa não tem padrão: o gatilho que gera o código é da E168. Até lá, quem insere informa o código; o teste usa `PRD-TESTE-0001`.
- `gifts_produto_id` e `gifts_variante_id` são chaves do Gifts (Gestão de Produtos), dono do cadastro de produto de catálogo. Não têm chave estrangeira. `gifts_produto_id` é único: um produto do Gifts tem uma linha aqui. Produto que ainda não existe no catálogo fica com as duas nulas.
- G06 diz que os campos espelhados do Gifts só mudam pela sincronização. O contrato não lista quais são esses campos; a E289 adota `gifts_produto_id`, `gifts_variante_id`, `sku_promo`, `nome`, `descricao`, `categoria`, `foto_url` e `ncm_id`. Não crie trava agora: a sincronização é da E289 e o teste da E198 registra se a alteração direta passa. Anote a pendência em `PROGRESSO.md`, seção "Achados".
- `chave_mestra_alvo` aceita uma entidade por tabela: declare `produto`; `gifts_variante_id` fica só como coluna com índice. Não rode `chaves_mestras_aplicar()` sem ler o modelo do kit.
- As cinco marcas (`tem_bateria`, `tem_radiofrequencia`, `contato_alimento`, `uso_infantil`, `marca_terceiro`) alimentam o verificador de conformidade (E180). O produto piloto recomendado tem as cinco falsas (`plano/05_MANUAL_DA_IMPORTACAO.md`, seção 1.3).
- `preco_nacional_brl` e `preco_nacional_em` são o que se paga hoje ao fornecedor nacional; servem de referência para a economia da importação. `fornecedor_nacional_id` aponta para o importador nacional de quem se compra hoje.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato na ordem; `caixa_cbm` é gerada e armazenada.
- [ ] O teste insere um produto com caixa de 60 × 40 × 50 cm e lê `caixa_cbm = 0.1200`; sem a altura, lê nulo.
- [ ] O teste recusa gravar `caixa_cbm` direto (`428C9`), `status = 'novo'` (`23514`), `ncm_confianca = 'certa'` (`23514`), `codigo` repetido (`23505`), `gifts_produto_id` repetido (`23505`) e `peso_unit_g = 0` (`23514`).
- [ ] A busca por `mochilas` acha o produto de teste de nome "Mochila escolar de poliéster", e o plano da consulta usa `idx_produto_busca` quando a tabela tem volume (confira com `SET enable_seqscan = off` e `EXPLAIN`).
- [ ] `fornecedor_nacional_id` não tem chave estrangeira e tem índice; `chave_mestra_alvo` tem `produto` → `produto`.
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado, autenticado sem papel não insere.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `produto.test.sql` verde). No banco local:

```sql
select attgenerated from pg_attribute
where attrelid = 'public.produto'::regclass and attname = 'caixa_cbm';
-- esperado: s
select indexdef from pg_indexes where schemaname = 'public' and indexname = 'idx_produto_busca';
-- esperado: ... USING gin (to_tsvector('portuguese'::regconfig, ((COALESCE(nome, ''::text) || ' '::text) || COALESCE(descricao, ''::text))))
select count(*) from pg_constraint
where conrelid = 'public.produto'::regclass and contype = 'f';
-- esperado: 3 (tenants, ncm e unidade_medida)
```

**Não fazer**
- Não crie o gatilho de código automático: é da E168.
- Não crie a sincronização com o Gifts nem a trava dos campos espelhados: são da E289.
- Não crie a chave estrangeira de `fornecedor_nacional_id`: é da E167.
- Não carregue produtos: os pilotos entram na E494.

### E069 — Criar produto_conformidade e produto_catalogo_pu
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E035, E050, E056, E061, E063, E068
- **Contrato:** tabelas `produto_conformidade` e `produto_catalogo_pu`, domínios `status_conformidade` e `situacao_catalogo_pu` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); domínio `tipo_exigencia` (`plano/contrato/dados_02_referencia.md`); grupo G06 (`plano/contrato/permissoes.md`); coluna tardia em `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_produto_conformidade_catalogo_pu.sql`, `supabase/rollbacks/<carimbo>_revert_produto_conformidade_catalogo_pu.sql`, `supabase/tests/produto_conformidade_catalogo_pu.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com as duas tabelas, colunas do contrato e das regras comuns 2 e 3.
2. Em `produto_conformidade`, crie as chaves estrangeiras para `produto`, `ncm_exigencia`, `orgao_anuente`, `parceiro` e `anexo`; a restrição única do contrato `uq_produto_conformidade_exigencia` em `(produto_id, orgao_id, tipo, descricao)`; `ck_produto_conformidade_tipo` (domínio `tipo_exigencia`), `ck_produto_conformidade_status` (domínio `status_conformidade`, padrão `'nao_avaliado'`) e `ck_produto_conformidade_custo_brl` (`custo_brl IS NULL OR custo_brl >= 0`).
3. Em `produto_catalogo_pu`, crie as chaves estrangeiras para `produto`, `empresa` e `ncm`; crie `fabricante_fornecedor_id uuid` **sem** chave estrangeira (regra comum 6): `fornecedor_exterior` nasce na E071.
4. Ainda em `produto_catalogo_pu`, crie a restrição única do contrato `uq_produto_catalogo_pu_produto_empresa` em `(produto_id, empresa_id)`; `ck_produto_catalogo_pu_situacao` (domínio `situacao_catalogo_pu`, padrão `'nao_iniciado'`); `ck_produto_catalogo_pu_denominacao` (`char_length(denominacao) BETWEEN 1 AND 120`); `ck_produto_catalogo_pu_descricao` (`char_length(descricao_detalhada) BETWEEN 1 AND 3700`); `ck_produto_catalogo_pu_atributos` (`jsonb_typeof(atributos) = 'object'`) e `ck_produto_catalogo_pu_versao` (`versao IS NULL OR versao >= 1`).
5. Crie `idx_<tabela>_tenant_id` nas duas e um índice de apoio em cada chave estrangeira que não abre a restrição única: em `produto_conformidade`, `ncm_exigencia_id`, `orgao_id`, `parceiro_id` e `anexo_id`; em `produto_catalogo_pu`, `empresa_id`, `ncm_id` e `fabricante_fornecedor_id`.
6. Crie a função de gatilho `public.fill_tenant_id_from_produto()` (regra comum 7): quando `NEW.produto_id` não é nulo, copia para `NEW.tenant_id` o `tenant_id` da linha de `produto`. A E070 reutiliza.
7. Comente; ligue nas duas tabelas os dois gatilhos padrão e `trg_fill_tenant_id_from_<tabela>`; ligue RLS, `REVOKE`, `GRANT`, a política restritiva e as três do **G06** em cada tabela (`<tabela>_leitura_empresa`, `<tabela>_insere_compras`, `<tabela>_altera_compras`).
8. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- `produto_conformidade` é preenchida pelo verificador `verificar_conformidade_produto` (E180), a partir de `ncm_exigencia` e das marcas do produto. A restrição única de quatro colunas é a chave que o verificador usa para criar ou atualizar sem duplicar. A pessoa edita depois `status`, certificado, validade, parceiro e anexo.
- `titular` diz em nome de quem está a homologação ou o registro. Certificado em nome de outro importador é um risco catalogado (`pesquisa/06_riscos_conformidade_glossario.md`, seção 1, grupo I); a regra de titularidade está marcada como NÃO VERIFICADO na seção 5 da mesma pesquisa, então o campo é só informativo.
- `valido_ate` alimenta a regra de alerta `LICENCA_VENCENDO` (30, 15 e 7 dias antes). `status = 'vencido'` não muda sozinho nesta etapa.
- `produto_catalogo_pu` é a ficha do produto no Catálogo de Produtos do Portal Único, exigida para a DUIMP. O catálogo é por empresa, por isso a restrição única é `(produto_id, empresa_id)`. Os limites de 120 e 3.700 caracteres são os do campo `denominacao` e do campo `descricao` da API do Catálogo (`pesquisa/09_tributos_reforma_e_apis_oficiais.md`, seção 3.2).
- O sistema não transmite ao Portal Único. A pessoa ou o despachante cadastra lá e digita aqui `codigo_catalogo`, `versao` e `transmitido_em`. `atributos` guarda os atributos exigidos pelo NCM, com os códigos do arquivo público de atributos (conector da E237).
- Ordem usual de `situacao`: `nao_iniciado`, `rascunho`, `em_revisao`, `aprovado_interno`, `transmitido`, `ativado`; `retificar` quando o Portal Único desativa o produto por atributo novo (aviso tratado na E249). Não crie gatilho de transição.
- `codigo_operador_estrangeiro` é o código do exportador ou fabricante no Portal Único; `fabricante_fornecedor_id` liga ao cadastro de `fornecedor_exterior`.
- Itens do manual que leem esta tabela: "cadastro do produto no Catálogo iniciado" na etapa de pedido e "produto ativo no Catálogo" na etapa de trânsito.

**Pronto quando**
- [ ] As duas tabelas têm as colunas do contrato; `fabricante_fornecedor_id` existe sem chave estrangeira e com índice.
- [ ] O teste insere uma conformidade de teste (órgão de teste, `tipo = 'homologacao'`) e lê `status = 'nao_avaliado'`; a segunda linha com os mesmos `(produto_id, orgao_id, tipo, descricao)` é recusada (`23505`).
- [ ] O teste insere uma ficha de catálogo e lê `situacao = 'nao_iniciado'` e `atributos = '{}'`; a segunda ficha do mesmo produto para a mesma empresa é recusada (`23505`).
- [ ] O teste recusa `status = 'ok'` (`23514`), `situacao = 'enviado'` (`23514`), `denominacao` com 121 caracteres (`23514`), `atributos = '[]'` (`23514`) e `orgao_id` nulo (`23502`).
- [ ] As duas linhas de teste, inseridas sem `tenant_id`, herdam o do produto.
- [ ] RLS ligada e 4 políticas (uma restritiva) em cada tabela; `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `produto_conformidade_catalogo_pu.test.sql` verde). No banco local:

```sql
select conrelid::regclass as tabela, count(*) as fks from pg_constraint
where conrelid in ('public.produto_conformidade'::regclass, 'public.produto_catalogo_pu'::regclass)
  and contype = 'f' group by 1 order by 1;
-- esperado: produto_catalogo_pu 4 (tenants, produto, empresa, ncm)
--           | produto_conformidade 6 (tenants, produto, ncm_exigencia, orgao_anuente, parceiro, anexo)
```

**Não fazer**
- Não crie a função `verificar_conformidade_produto`: é da E180.
- Não chame a API do Catálogo do Portal Único: o conector autenticado é da E249 e nasce desligado.
- Não crie a chave estrangeira de `fabricante_fornecedor_id`: é da E167.
- Não crie `classificacao_fiscal_parecer`: é da E146.

### E070 — Criar produto_preco_historico
- **Fase:** F04 · **Tipo:** banco
- **Depende de:** E017, E018, E025, E042, E068, E069
- **Contrato:** tabela `produto_preco_historico` (`plano/contrato/dados_03_empresas_parceiros_produtos.md`); grupo G06 (`plano/contrato/permissoes.md`); colunas tardias em `plano/contrato/fks_tardias.md`
- **Arquivos:** `supabase/migrations/<carimbo>_produto_preco_historico.sql`, `supabase/rollbacks/<carimbo>_revert_produto_preco_historico.sql`, `supabase/tests/produto_preco_historico.test.sql`, `src/integrations/supabase/types.ts` (gerado)

**O que fazer**
1. Crie a migração pelo modelo da E017 com a tabela `produto_preco_historico`, colunas do contrato e das regras comuns 2 e 3.
2. Crie `fk_produto_preco_historico_produto_id` e `fk_produto_preco_historico_moeda_id`.
3. Crie `fornecedor_exterior_id uuid` e `importador_nacional_id uuid` **sem** chave estrangeira (regra comum 6): as tabelas nascem na E071 e na E095.
4. Crie `ck_produto_preco_historico_origem` (lista do contrato: `nacional`, `cotacao_exterior`, `importacao_realizada`, `simulacao`), `ck_produto_preco_historico_valores` (`preco_unitario >= 0`; `quantidade > 0` e `custo_unitario_brl >= 0` quando preenchidos) e `ck_produto_preco_historico_referencia` (`(referencia_tipo IS NULL) = (referencia_id IS NULL)`).
5. Crie o índice do contrato `idx_produto_preco_historico_produto_id_data` em `(produto_id, data DESC)` e os de apoio em `tenant_id`, `moeda_id`, `fornecedor_exterior_id` e `importador_nacional_id`.
6. Comente; ligue os dois gatilhos padrão e `trg_fill_tenant_id_from_produto_preco_historico`, com `fill_tenant_id_from_produto()` (E069); ligue RLS, `REVOKE`, `GRANT`, `tenant_isolation_produto_preco_historico` e as políticas do **G06**: `produto_preco_historico_leitura_empresa`, `produto_preco_historico_insere_compras` e `produto_preco_historico_altera_compras`.
7. Feche com prova, reversão e teste pgTAP.

**Detalhes que não podem faltar**
- Uso de cada `origem`. `nacional`: preço pago ao fornecedor brasileiro, com `importador_nacional_id` e moeda `BRL`. `cotacao_exterior`: preço cotado por fornecedor estrangeiro, com `fornecedor_exterior_id`. `importacao_realizada`: preço e custo por unidade de um processo fechado, gravados por `fechar_processo` (E184), com `custo_unitario_brl` preenchido. `simulacao`: custo estimado por uma simulação.
- `preco_unitario` vai na moeda de `moeda_id`. `custo_unitario_brl` é o custo já nacionalizado, em reais, e só existe quando houve cálculo.
- `referencia_tipo` e `referencia_id` apontam para o registro de origem (referência polimórfica, sem chave estrangeira). A convenção pede `CHECK` com os tipos aceitos, mas o contrato não lista os tipos desta tabela: crie só a restrição que exige os dois juntos e registre a pendência em `PROGRESSO.md`, seção "Achados".
- É a base da visão `vw_economia_importacao` (E196), que compara o custo por unidade importado com o preço nacional de referência.
- O preço herda o `tenant_id` do produto. Isso vale também quando quem grava é `fechar_processo` (E184), que roda sem escolher empresa.
- A tabela é histórico: uma linha por preço observado, em uma data. Não há chave única. Erro de digitação é corrigido por quem pode alterar; linha indevida é cancelada com motivo.
- G06: todos da empresa leem; comprador, coordenador e administrador criam e alteram; só coordenador e administrador cancelam.

**Pronto quando**
- [ ] A tabela tem as colunas do contrato; `fornecedor_exterior_id` e `importador_nacional_id` existem sem chave estrangeira e com índice.
- [ ] O teste insere dois preços do mesmo produto em datas diferentes (um `nacional` em `BRL`, um `cotacao_exterior` em `USD`) e a consulta `ORDER BY data DESC LIMIT 1` devolve o mais recente.
- [ ] O teste recusa `origem = 'catalogo'` (`23514`), `preco_unitario` negativo (`23514`), `referencia_tipo` preenchido com `referencia_id` nulo (`23514`), `moeda_id` inexistente (`23503`) e `data` nula (`23502`).
- [ ] O índice `(produto_id, data DESC)` existe.
- [ ] RLS ligada, 4 políticas (uma restritiva), `anon` recusado.

**Como verificar**
`supabase db reset` e `npm run teste:banco` (arquivo `produto_preco_historico.test.sql` verde). No banco local:

```sql
select indexdef from pg_indexes
where schemaname = 'public' and indexname = 'idx_produto_preco_historico_produto_id_data';
-- esperado: ... USING btree (produto_id, data DESC)
select count(*) from pg_constraint
where conrelid = 'public.produto_preco_historico'::regclass and contype = 'f';
-- esperado: 3 (tenants, produto e moeda)
```

**Não fazer**
- Não crie as chaves estrangeiras das duas colunas tardias: são da E167.
- Não grave preço a partir de processo ou de cotação aqui: quem grava é `fechar_processo` (E184) e as telas.
- Não crie a visão de economia: é da E196.

## Anotações de quem escreveu a fase

Pontos vistos durante a escrita. Boa parte foi decidida depois em `plano/contrato/`; onde houver resposta lá ou em `regras_complementares.md`, ela vale. O que não tiver resposta, o executor relata na PR.

- E061 a E070 (todas as tabelas): `dados_00_convencoes.md` (seção 3) e `permissoes.md` (regra geral 2) dizem que cancelar é preencher `cancelado_em` com motivo, mas as tabelas de `dados_03_empresas_parceiros_produtos.md` não listam `cancelado_em`, `cancelado_por` e `motivo_cancelamento`. Como G03 a G06 têm papel na coluna "Cancela", as etapas criam as três colunas em todas as tabelas. Falta o contrato dizer, tabela a tabela, se elas entram e como convivem com `ativo`, `status` e `situacao`.
- E061: a função `validar_cnpj` está no título do roteiro e não tem bloco `### funcao:` em `dados_11_visoes_e_funcoes.md`. A etapa usa `validar_cnpj(cnpj text) → boolean`, que aceita máscara e minúsculas para dar a mesma resposta que o utilitário do front (E457). A regra dos dígitos verificadores do CNPJ alfanumérico não está em nenhum arquivo de `pesquisa/`; a etapa descreve o algoritmo e manda conferir na fonte oficial.
- E061: `dados_01_base_e_transversais.md` (A.2) manda declarar `empresa` → entidade `empresa` em `chave_mestra_alvo`, mas no registro do kit a entidade `empresa` tem a coluna `singu_empresa_id` (`pesquisa/08`, seção 2.3) e a tabela `empresa` do contrato usa `finance_empresa_id`. A etapa não declara e registra a decisão pendente.
- E061: o contrato não diz se `empresa.tenant_id` (coluna padrão) deve ser igual a `empresa.empresa_tenant_id`. A etapa recomenda igual, sem restrição no banco.
- E063 e E068: `chave_mestra_alvo` tem chave primária `tabela`, uma entidade por tabela, mas `parceiro` tem duas chaves do Singu (`singu_fornecedor_id` e `singu_transportadora_id`) e `produto` tem duas do Gifts (`gifts_produto_id` e `gifts_variante_id`). As etapas declaram `fornecedor` e `produto` e deixam a segunda chave só como coluna.
- E063: a tela `/cadastros/parceiros` cita edição por coordenador e administrador, e o G04 de `permissoes.md` inclui o comprador. As etapas seguem `permissoes.md`.
- E063 e E066: `parceiro.nota` é "média das avaliações", mas nenhuma função do contrato a mantém. A E066 cria o gatilho `trg_parceiro_avaliacao_nota` e a função `parceiro_avaliacao_atualizar_nota()`, com a mesma regra da E078. O contrato também não pede a unicidade por processo e avaliador, que a etapa criou para ficar igual à avaliação de fornecedor.
- E067: o contrato não pede restrição de que `trading_contrato.parceiro_id` seja um parceiro de `tipo = 'trading'`. A etapa deixa a conferência para a tela.
- E068: o exemplo de código de `produto` no contrato (`PRD-000123`) difere do formato das convenções e de `gerar_codigo` (`PREFIXO-AAAA-NNNN`). Falta fixar o formato que a E168 vai gerar.
- E068: o G06 diz que os campos espelhados do Gifts só mudam pela sincronização, e o contrato não lista quais colunas de `produto` são espelhadas (a E289 adotou uma lista). Nenhuma etapa cria a trava no banco: a E068 não cria, e a E289 só restringe o que a sincronização grava.
- E068: o contrato pede em `produto` um índice GIN de expressão sobre `nome` e `descricao`, sem coluna `busca`; a seção 9 de `dados_00_convencoes.md` pede coluna `busca` com `unaccent` mantida por gatilho. A etapa segue a tabela do contrato, sem `unaccent`.
- E070: a convenção de referência polimórfica pede `CHECK` nos tipos aceitos, e o contrato não lista os valores de `referencia_tipo` de `produto_preco_historico`.
- E062, E064 a E067, E069 e E070 (tabelas filhas): `dados_00_convencoes.md` cita só o gatilho `a_fill_tenant_id`. As etapas acrescentam o padrão do molde para tabela filha (`trg_fill_tenant_id_from_<tabela>` com `fill_tenant_id_from_empresa()`, `fill_tenant_id_from_parceiro()` e `fill_tenant_id_from_produto()`), para a filha herdar a empresa da mãe. Essas três funções não estão em `dados_11_visoes_e_funcoes.md`.
