// Gerado a partir da tabela da E308 (plano/etapas/F19_front_fundacao.md). Não editar à mão:
// a etapa da tela troca a importação da página provisória pela página real, mantendo o caminho.
import { lazy } from "react";
import { Navigate, Route } from "react-router-dom";
import { ProtectedRoute } from "../features/acesso/components/ProtectedRoute";
import { RouteSkeleton } from "../components/RouteSkeleton";
import { LayoutAutenticado } from "../features/layout/components/LayoutAutenticado";
import { LayoutPublico } from "../features/layout/components/LayoutPublico";
import {
  ROLES_ADMIN,
  ROLES_CAIXA,
  ROLES_COMPRA,
  ROLES_CONFIG,
  ROLES_CONTRATOS,
  ROLES_DIRECAO,
  ROLES_FINANCEIRO,
  ROLES_FISCAL,
  ROLES_TODOS,
  ROLES_VALORES,
} from "./papeisPorRota";

const Pagina_entrar_Entrar_tsx = lazy(() => import("@/pages/entrar/Entrar"));
const Pagina_recuperar_senha_RecuperarSenha_tsx = lazy(
  () => import("@/pages/recuperar-senha/RecuperarSenha"),
);
const Pagina_definir_senha_DefinirSenha_tsx = lazy(
  () => import("@/pages/definir-senha/DefinirSenha"),
);
const Pagina_sem_acesso_SemAcesso_tsx = lazy(() => import("@/pages/sem-acesso/SemAcesso"));
const Pagina_nao_encontrada_NaoEncontrada_tsx = lazy(
  () => import("@/pages/nao-encontrada/NaoEncontrada"),
);
const Pagina_publico_cotacao_CotacaoPublica_tsx = lazy(
  () => import("@/pages/publico/cotacao/CotacaoPublica"),
);
const Pagina_publico_pedido_PedidoPublico_tsx = lazy(
  () => import("@/pages/publico/pedido/PedidoPublico"),
);
const Pagina_publico_processo_ProcessoPublico_tsx = lazy(
  () => import("@/pages/publico/processo/ProcessoPublico"),
);
const Pagina_publico_despesa_DespesaPublica_tsx = lazy(
  () => import("@/pages/publico/despesa/DespesaPublica"),
);
const Pagina_inicio_Painel_tsx = lazy(() => import("@/pages/inicio/Painel"));
const Pagina_excecoes_Excecoes_tsx = lazy(() => import("@/pages/excecoes/Excecoes"));
const Pagina_pendencias_Pendencias_tsx = lazy(() => import("@/pages/pendencias/Pendencias"));
const Pagina_tarefas_Tarefas_tsx = lazy(() => import("@/pages/tarefas/Tarefas"));
const Pagina_notificacoes_Notificacoes_tsx = lazy(
  () => import("@/pages/notificacoes/Notificacoes"),
);
const Pagina_busca_Busca_tsx = lazy(() => import("@/pages/busca/Busca"));
const Pagina_processos_Processos_tsx = lazy(() => import("@/pages/processos/Processos"));
const Pagina_processos_ProcessosLista_tsx = lazy(() => import("@/pages/processos/ProcessosLista"));
const Pagina_processos_ProcessosCalendario_tsx = lazy(
  () => import("@/pages/processos/ProcessosCalendario"),
);
const Pagina_processos_ProcessosLinhaDoTempo_tsx = lazy(
  () => import("@/pages/processos/ProcessosLinhaDoTempo"),
);
const Pagina_processos_ProcessosMapa_tsx = lazy(() => import("@/pages/processos/ProcessosMapa"));
const Pagina_processos_ProcessoNovo_tsx = lazy(() => import("@/pages/processos/ProcessoNovo"));
const Pagina_processos_ProcessoDetalhe_tsx = lazy(
  () => import("@/pages/processos/ProcessoDetalhe"),
);
const Pagina_processos_abas_AbaResumo_tsx = lazy(() => import("@/pages/processos/abas/AbaResumo"));
const Pagina_processos_abas_AbaItens_tsx = lazy(() => import("@/pages/processos/abas/AbaItens"));
const Pagina_processos_abas_AbaPedidos_tsx = lazy(
  () => import("@/pages/processos/abas/AbaPedidos"),
);
const Pagina_processos_abas_AbaEmbarque_tsx = lazy(
  () => import("@/pages/processos/abas/AbaEmbarque"),
);
const Pagina_processos_abas_AbaDocumentos_tsx = lazy(
  () => import("@/pages/processos/abas/AbaDocumentos"),
);
const Pagina_processos_abas_AbaAduana_tsx = lazy(() => import("@/pages/processos/abas/AbaAduana"));
const Pagina_processos_abas_AbaFinanceiro_tsx = lazy(
  () => import("@/pages/processos/abas/AbaFinanceiro"),
);
const Pagina_processos_abas_AbaCustos_tsx = lazy(() => import("@/pages/processos/abas/AbaCustos"));
const Pagina_processos_abas_AbaQualidade_tsx = lazy(
  () => import("@/pages/processos/abas/AbaQualidade"),
);
const Pagina_processos_abas_AbaRiscos_tsx = lazy(() => import("@/pages/processos/abas/AbaRiscos"));
const Pagina_processos_abas_AbaChecklist_tsx = lazy(
  () => import("@/pages/processos/abas/AbaChecklist"),
);
const Pagina_processos_abas_AbaHistorico_tsx = lazy(
  () => import("@/pages/processos/abas/AbaHistorico"),
);
const Pagina_pedidos_Pedidos_tsx = lazy(() => import("@/pages/pedidos/Pedidos"));
const Pagina_pedidos_PedidoDetalhe_tsx = lazy(() => import("@/pages/pedidos/PedidoDetalhe"));
const Pagina_embarques_Embarques_tsx = lazy(() => import("@/pages/embarques/Embarques"));
const Pagina_conteineres_Conteineres_tsx = lazy(() => import("@/pages/conteineres/Conteineres"));
const Pagina_documentos_Documentos_tsx = lazy(() => import("@/pages/documentos/Documentos"));
const Pagina_ocorrencias_Ocorrencias_tsx = lazy(() => import("@/pages/ocorrencias/Ocorrencias"));
const Pagina_recebimentos_Recebimentos_tsx = lazy(
  () => import("@/pages/recebimentos/Recebimentos"),
);
const Pagina_recebimentos_RecebimentoDetalhe_tsx = lazy(
  () => import("@/pages/recebimentos/RecebimentoDetalhe"),
);
const Pagina_inteligencia_Inteligencia_tsx = lazy(
  () => import("@/pages/inteligencia/Inteligencia"),
);
const Pagina_inteligencia_importadores_Importadores_tsx = lazy(
  () => import("@/pages/inteligencia/importadores/Importadores"),
);
const Pagina_inteligencia_importadores_ImportadorPerfil_tsx = lazy(
  () => import("@/pages/inteligencia/importadores/ImportadorPerfil"),
);
const Pagina_inteligencia_exportadores_Exportadores_tsx = lazy(
  () => import("@/pages/inteligencia/exportadores/Exportadores"),
);
const Pagina_inteligencia_embarques_Embarques_tsx = lazy(
  () => import("@/pages/inteligencia/embarques/Embarques"),
);
const Pagina_inteligencia_rede_Rede_tsx = lazy(() => import("@/pages/inteligencia/rede/Rede"));
const Pagina_inteligencia_matriz_Matriz_tsx = lazy(
  () => import("@/pages/inteligencia/matriz/Matriz"),
);
const Pagina_inteligencia_comparar_periodos_CompararPeriodos_tsx = lazy(
  () => import("@/pages/inteligencia/comparar-periodos/CompararPeriodos"),
);
const Pagina_inteligencia_precos_Precos_tsx = lazy(
  () => import("@/pages/inteligencia/precos/Precos"),
);
const Pagina_inteligencia_anatel_Anatel_tsx = lazy(
  () => import("@/pages/inteligencia/anatel/Anatel"),
);
const Pagina_inteligencia_monitoramentos_Monitoramentos_tsx = lazy(
  () => import("@/pages/inteligencia/monitoramentos/Monitoramentos"),
);
const Pagina_inteligencia_deduplicacao_Deduplicacao_tsx = lazy(
  () => import("@/pages/inteligencia/deduplicacao/Deduplicacao"),
);
const Pagina_inteligencia_importar_Importar_tsx = lazy(
  () => import("@/pages/inteligencia/importar/Importar"),
);
const Pagina_inteligencia_fontes_Fontes_tsx = lazy(
  () => import("@/pages/inteligencia/fontes/Fontes"),
);
const Pagina_fornecedores_Fornecedores_tsx = lazy(
  () => import("@/pages/fornecedores/Fornecedores"),
);
const Pagina_fornecedores_FornecedorPerfil_tsx = lazy(
  () => import("@/pages/fornecedores/FornecedorPerfil"),
);
const Pagina_fornecedores_comparar_Comparar_tsx = lazy(
  () => import("@/pages/fornecedores/comparar/Comparar"),
);
const Pagina_fornecedores_listas_Listas_tsx = lazy(
  () => import("@/pages/fornecedores/listas/Listas"),
);
const Pagina_fornecedores_listas_ListaItens_tsx = lazy(
  () => import("@/pages/fornecedores/listas/ListaItens"),
);
const Pagina_cotacoes_Cotacoes_tsx = lazy(() => import("@/pages/cotacoes/Cotacoes"));
const Pagina_cotacoes_nova_CotacaoNova_tsx = lazy(
  () => import("@/pages/cotacoes/nova/CotacaoNova"),
);
const Pagina_cotacoes_CotacaoDetalhe_tsx = lazy(() => import("@/pages/cotacoes/CotacaoDetalhe"));
const Pagina_amostras_Amostras_tsx = lazy(() => import("@/pages/amostras/Amostras"));
const Pagina_amostras_AmostraDetalhe_tsx = lazy(() => import("@/pages/amostras/AmostraDetalhe"));
const Pagina_inspecoes_Inspecoes_tsx = lazy(() => import("@/pages/inspecoes/Inspecoes"));
const Pagina_inspecoes_InspecaoDetalhe_tsx = lazy(
  () => import("@/pages/inspecoes/InspecaoDetalhe"),
);
const Pagina_mensagens_Mensagens_tsx = lazy(() => import("@/pages/mensagens/Mensagens"));
const Pagina_contratos_Contratos_tsx = lazy(() => import("@/pages/contratos/Contratos"));
const Pagina_financeiro_pagamentos_Pagamentos_tsx = lazy(
  () => import("@/pages/financeiro/pagamentos/Pagamentos"),
);
const Pagina_financeiro_cambio_Cambio_tsx = lazy(() => import("@/pages/financeiro/cambio/Cambio"));
const Pagina_financeiro_numerarios_Numerarios_tsx = lazy(
  () => import("@/pages/financeiro/numerarios/Numerarios"),
);
const Pagina_financeiro_despesas_Despesas_tsx = lazy(
  () => import("@/pages/financeiro/despesas/Despesas"),
);
const Pagina_financeiro_custos_Custos_tsx = lazy(() => import("@/pages/financeiro/custos/Custos"));
const Pagina_financeiro_fluxo_de_caixa_FluxoDeCaixa_tsx = lazy(
  () => import("@/pages/financeiro/fluxo-de-caixa/FluxoDeCaixa"),
);
const Pagina_financeiro_radar_Radar_tsx = lazy(() => import("@/pages/financeiro/radar/Radar"));
const Pagina_simulador_Simulacoes_tsx = lazy(() => import("@/pages/simulador/Simulacoes"));
const Pagina_simulador_SimulacaoNova_tsx = lazy(() => import("@/pages/simulador/SimulacaoNova"));
const Pagina_simulador_SimulacaoDetalhe_tsx = lazy(
  () => import("@/pages/simulador/SimulacaoDetalhe"),
);
const Pagina_simulador_SimulacaoComparar_tsx = lazy(
  () => import("@/pages/simulador/SimulacaoComparar"),
);
const Pagina_ferramentas_cubagem_Cubagem_tsx = lazy(
  () => import("@/pages/ferramentas/cubagem/Cubagem"),
);
const Pagina_ferramentas_prazos_Prazos_tsx = lazy(
  () => import("@/pages/ferramentas/prazos/Prazos"),
);
const Pagina_ferramentas_ncm_VerificadorNcm_tsx = lazy(
  () => import("@/pages/ferramentas/ncm/VerificadorNcm"),
);
const Pagina_ferramentas_aql_Aql_tsx = lazy(() => import("@/pages/ferramentas/aql/Aql"));
const Pagina_ferramentas_incoterms_Incoterms_tsx = lazy(
  () => import("@/pages/ferramentas/incoterms/Incoterms"),
);
const Pagina_planejamento_Planejamento_tsx = lazy(
  () => import("@/pages/planejamento/Planejamento"),
);
const Pagina_conhecimento_Conhecimento_tsx = lazy(
  () => import("@/pages/conhecimento/Conhecimento"),
);
const Pagina_conhecimento_Artigo_tsx = lazy(() => import("@/pages/conhecimento/Artigo"));
const Pagina_conhecimento_glossario_Glossario_tsx = lazy(
  () => import("@/pages/conhecimento/glossario/Glossario"),
);
const Pagina_conhecimento_riscos_Riscos_tsx = lazy(
  () => import("@/pages/conhecimento/riscos/Riscos"),
);
const Pagina_conhecimento_assistente_Assistente_tsx = lazy(
  () => import("@/pages/conhecimento/assistente/Assistente"),
);
const Pagina_conhecimento_decisoes_Decisoes_tsx = lazy(
  () => import("@/pages/conhecimento/decisoes/Decisoes"),
);
const Pagina_conhecimento_licoes_Licoes_tsx = lazy(
  () => import("@/pages/conhecimento/licoes/Licoes"),
);
const Pagina_cadastros_produtos_Produtos_tsx = lazy(
  () => import("@/pages/cadastros/produtos/Produtos"),
);
const Pagina_cadastros_produtos_ProdutoFicha_tsx = lazy(
  () => import("@/pages/cadastros/produtos/ProdutoFicha"),
);
const Pagina_cadastros_ncm_Ncm_tsx = lazy(() => import("@/pages/cadastros/ncm/Ncm"));
const Pagina_cadastros_parceiros_Parceiros_tsx = lazy(
  () => import("@/pages/cadastros/parceiros/Parceiros"),
);
const Pagina_cadastros_empresas_Empresas_tsx = lazy(
  () => import("@/pages/cadastros/empresas/Empresas"),
);
const Pagina_cadastros_tradings_Tradings_tsx = lazy(
  () => import("@/pages/cadastros/tradings/Tradings"),
);
const Pagina_cadastros_locais_Locais_tsx = lazy(() => import("@/pages/cadastros/locais/Locais"));
const Pagina_cadastros_tabelas_Tabelas_tsx = lazy(
  () => import("@/pages/cadastros/tabelas/Tabelas"),
);
const Pagina_cadastros_fiscal_Fiscal_tsx = lazy(() => import("@/pages/cadastros/fiscal/Fiscal"));
const Pagina_relatorios_Relatorios_tsx = lazy(() => import("@/pages/relatorios/Relatorios"));
const Pagina_relatorios_Relatorio_tsx = lazy(() => import("@/pages/relatorios/Relatorio"));
const Pagina_config_kanban_ConfigKanban_tsx = lazy(
  () => import("@/pages/config/kanban/ConfigKanban"),
);
const Pagina_config_alertas_ConfigAlertas_tsx = lazy(
  () => import("@/pages/config/alertas/ConfigAlertas"),
);
const Pagina_config_documentos_ConfigDocumentos_tsx = lazy(
  () => import("@/pages/config/documentos/ConfigDocumentos"),
);
const Pagina_config_custos_ConfigCustos_tsx = lazy(
  () => import("@/pages/config/custos/ConfigCustos"),
);
const Pagina_config_verificacoes_ConfigVerificacoes_tsx = lazy(
  () => import("@/pages/config/verificacoes/ConfigVerificacoes"),
);
const Pagina_config_usuarios_ConfigUsuarios_tsx = lazy(
  () => import("@/pages/config/usuarios/ConfigUsuarios"),
);
const Pagina_config_integracoes_ConfigIntegracoes_tsx = lazy(
  () => import("@/pages/config/integracoes/ConfigIntegracoes"),
);
const Pagina_config_auditoria_ConfigAuditoria_tsx = lazy(
  () => import("@/pages/config/auditoria/ConfigAuditoria"),
);
const Pagina_config_sistema_ConfigSistema_tsx = lazy(
  () => import("@/pages/config/sistema/ConfigSistema"),
);
const Pagina_perfil_Perfil_tsx = lazy(() => import("@/pages/perfil/Perfil"));

export function elementosDeRota() {
  return (
    <>
      <Route
        path="/sem-acesso"
        element={
          <ProtectedRoute>
            <RouteSkeleton variant="form">
              <Pagina_sem_acesso_SemAcesso_tsx />
            </RouteSkeleton>
          </ProtectedRoute>
        }
      />
      <Route element={<LayoutPublico />}>
        <Route
          path="/entrar"
          element={
            <RouteSkeleton variant="form">
              <Pagina_entrar_Entrar_tsx />
            </RouteSkeleton>
          }
        />
        <Route
          path="/recuperar-senha"
          element={
            <RouteSkeleton variant="form">
              <Pagina_recuperar_senha_RecuperarSenha_tsx />
            </RouteSkeleton>
          }
        />
        <Route
          path="/definir-senha"
          element={
            <RouteSkeleton variant="form">
              <Pagina_definir_senha_DefinirSenha_tsx />
            </RouteSkeleton>
          }
        />
        <Route
          path="/publico/cotacao/:token"
          element={
            <RouteSkeleton variant="form">
              <Pagina_publico_cotacao_CotacaoPublica_tsx />
            </RouteSkeleton>
          }
        />
        <Route
          path="/publico/pedido/:token"
          element={
            <RouteSkeleton variant="form">
              <Pagina_publico_pedido_PedidoPublico_tsx />
            </RouteSkeleton>
          }
        />
        <Route
          path="/publico/processo/:token"
          element={
            <RouteSkeleton variant="dashboard">
              <Pagina_publico_processo_ProcessoPublico_tsx />
            </RouteSkeleton>
          }
        />
        <Route
          path="/publico/despesa/:token"
          element={
            <RouteSkeleton variant="form">
              <Pagina_publico_despesa_DespesaPublica_tsx />
            </RouteSkeleton>
          }
        />
      </Route>
      <Route element={<LayoutAutenticado />}>
        <Route
          path="/"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_inicio_Painel_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/excecoes"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_excecoes_Excecoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/pendencias"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_pendencias_Pendencias_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/tarefas"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="kanban">
                <Pagina_tarefas_Tarefas_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/notificacoes"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_notificacoes_Notificacoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/busca"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_busca_Busca_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/processos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="kanban">
                <Pagina_processos_Processos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/processos/lista"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_processos_ProcessosLista_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/processos/calendario"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_processos_ProcessosCalendario_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/processos/linha-do-tempo"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_processos_ProcessosLinhaDoTempo_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/processos/mapa"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_processos_ProcessosMapa_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/processos/novo"
          element={
            <ProtectedRoute requiredRole={ROLES_COMPRA}>
              <RouteSkeleton variant="form">
                <Pagina_processos_ProcessoNovo_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/pedidos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_pedidos_Pedidos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/pedidos/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_pedidos_PedidoDetalhe_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/embarques"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_embarques_Embarques_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conteineres"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_conteineres_Conteineres_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/documentos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_documentos_Documentos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/ocorrencias"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_ocorrencias_Ocorrencias_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/recebimentos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_recebimentos_Recebimentos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/recebimentos/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_recebimentos_RecebimentoDetalhe_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_inteligencia_Inteligencia_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/importadores"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_importadores_Importadores_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/importadores/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_inteligencia_importadores_ImportadorPerfil_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/exportadores"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_exportadores_Exportadores_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/embarques"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_embarques_Embarques_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/rede"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_inteligencia_rede_Rede_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/matriz"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_matriz_Matriz_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/comparar-periodos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_comparar_periodos_CompararPeriodos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/precos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_inteligencia_precos_Precos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/anatel"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_anatel_Anatel_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/monitoramentos"
          element={
            <ProtectedRoute requiredRole={ROLES_COMPRA}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_monitoramentos_Monitoramentos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/deduplicacao"
          element={
            <ProtectedRoute requiredRole={ROLES_COMPRA}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_deduplicacao_Deduplicacao_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/importar"
          element={
            <ProtectedRoute requiredRole={ROLES_COMPRA}>
              <RouteSkeleton variant="form">
                <Pagina_inteligencia_importar_Importar_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inteligencia/fontes"
          element={
            <ProtectedRoute requiredRole={ROLES_CONFIG}>
              <RouteSkeleton variant="table">
                <Pagina_inteligencia_fontes_Fontes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/fornecedores"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_fornecedores_Fornecedores_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/fornecedores/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_fornecedores_FornecedorPerfil_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/fornecedores/comparar"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_fornecedores_comparar_Comparar_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/fornecedores/listas"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_fornecedores_listas_Listas_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/fornecedores/listas/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_fornecedores_listas_ListaItens_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cotacoes"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_cotacoes_Cotacoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cotacoes/nova"
          element={
            <ProtectedRoute requiredRole={ROLES_COMPRA}>
              <RouteSkeleton variant="form">
                <Pagina_cotacoes_nova_CotacaoNova_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cotacoes/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_cotacoes_CotacaoDetalhe_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/amostras"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="kanban">
                <Pagina_amostras_Amostras_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/amostras/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_amostras_AmostraDetalhe_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inspecoes"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_inspecoes_Inspecoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/inspecoes/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_inspecoes_InspecaoDetalhe_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/mensagens"
          element={
            <ProtectedRoute requiredRole={ROLES_COMPRA}>
              <RouteSkeleton variant="form">
                <Pagina_mensagens_Mensagens_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/contratos"
          element={
            <ProtectedRoute requiredRole={ROLES_CONTRATOS}>
              <RouteSkeleton variant="table">
                <Pagina_contratos_Contratos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/financeiro/pagamentos"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="table">
                <Pagina_financeiro_pagamentos_Pagamentos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/financeiro/cambio"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="dashboard">
                <Pagina_financeiro_cambio_Cambio_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/financeiro/numerarios"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="table">
                <Pagina_financeiro_numerarios_Numerarios_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/financeiro/despesas"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="table">
                <Pagina_financeiro_despesas_Despesas_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/financeiro/custos"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="table">
                <Pagina_financeiro_custos_Custos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/financeiro/fluxo-de-caixa"
          element={
            <ProtectedRoute requiredRole={ROLES_CAIXA}>
              <RouteSkeleton variant="dashboard">
                <Pagina_financeiro_fluxo_de_caixa_FluxoDeCaixa_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/financeiro/radar"
          element={
            <ProtectedRoute requiredRole={ROLES_FINANCEIRO}>
              <RouteSkeleton variant="dashboard">
                <Pagina_financeiro_radar_Radar_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/simulador"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="table">
                <Pagina_simulador_Simulacoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/simulador/nova"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="form">
                <Pagina_simulador_SimulacaoNova_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/simulador/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="dashboard">
                <Pagina_simulador_SimulacaoDetalhe_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/simulador/comparar/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="table">
                <Pagina_simulador_SimulacaoComparar_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/ferramentas/cubagem"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_ferramentas_cubagem_Cubagem_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/ferramentas/prazos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_ferramentas_prazos_Prazos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/ferramentas/ncm"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_ferramentas_ncm_VerificadorNcm_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/ferramentas/aql"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_ferramentas_aql_Aql_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/ferramentas/incoterms"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_ferramentas_incoterms_Incoterms_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/planejamento"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="dashboard">
                <Pagina_planejamento_Planejamento_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conhecimento"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_conhecimento_Conhecimento_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conhecimento/:slug"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_conhecimento_Artigo_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conhecimento/glossario"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_conhecimento_glossario_Glossario_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conhecimento/riscos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_conhecimento_riscos_Riscos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conhecimento/assistente"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_conhecimento_assistente_Assistente_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conhecimento/decisoes"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_conhecimento_decisoes_Decisoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/conhecimento/licoes"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_conhecimento_licoes_Licoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/produtos"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_cadastros_produtos_Produtos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/produtos/:id"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_cadastros_produtos_ProdutoFicha_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/ncm"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_cadastros_ncm_Ncm_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/parceiros"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_cadastros_parceiros_Parceiros_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/empresas"
          element={
            <ProtectedRoute requiredRole={ROLES_DIRECAO}>
              <RouteSkeleton variant="table">
                <Pagina_cadastros_empresas_Empresas_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/tradings"
          element={
            <ProtectedRoute requiredRole={ROLES_VALORES}>
              <RouteSkeleton variant="table">
                <Pagina_cadastros_tradings_Tradings_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/locais"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_cadastros_locais_Locais_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/tabelas"
          element={
            <ProtectedRoute requiredRole={ROLES_ADMIN}>
              <RouteSkeleton variant="table">
                <Pagina_cadastros_tabelas_Tabelas_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/cadastros/fiscal"
          element={
            <ProtectedRoute requiredRole={ROLES_FISCAL}>
              <RouteSkeleton variant="table">
                <Pagina_cadastros_fiscal_Fiscal_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/relatorios"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="table">
                <Pagina_relatorios_Relatorios_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/relatorios/:codigo"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="dashboard">
                <Pagina_relatorios_Relatorio_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/kanban"
          element={
            <ProtectedRoute requiredRole={ROLES_CONFIG}>
              <RouteSkeleton variant="form">
                <Pagina_config_kanban_ConfigKanban_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/alertas"
          element={
            <ProtectedRoute requiredRole={ROLES_CONFIG}>
              <RouteSkeleton variant="table">
                <Pagina_config_alertas_ConfigAlertas_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/documentos"
          element={
            <ProtectedRoute requiredRole={ROLES_CONFIG}>
              <RouteSkeleton variant="table">
                <Pagina_config_documentos_ConfigDocumentos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/custos"
          element={
            <ProtectedRoute requiredRole={ROLES_FISCAL}>
              <RouteSkeleton variant="table">
                <Pagina_config_custos_ConfigCustos_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/verificacoes"
          element={
            <ProtectedRoute requiredRole={ROLES_CONFIG}>
              <RouteSkeleton variant="table">
                <Pagina_config_verificacoes_ConfigVerificacoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/usuarios"
          element={
            <ProtectedRoute requiredRole={ROLES_ADMIN}>
              <RouteSkeleton variant="table">
                <Pagina_config_usuarios_ConfigUsuarios_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/integracoes"
          element={
            <ProtectedRoute requiredRole={ROLES_ADMIN}>
              <RouteSkeleton variant="dashboard">
                <Pagina_config_integracoes_ConfigIntegracoes_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/auditoria"
          element={
            <ProtectedRoute requiredRole={ROLES_DIRECAO}>
              <RouteSkeleton variant="table">
                <Pagina_config_auditoria_ConfigAuditoria_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/config/sistema"
          element={
            <ProtectedRoute requiredRole={ROLES_ADMIN}>
              <RouteSkeleton variant="form">
                <Pagina_config_sistema_ConfigSistema_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/perfil"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_perfil_Perfil_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        {/* rota-mãe de /processos/:id e as doze abas, em caminho absoluto para o verificador do contrato */}
        <Route path="/processos/:id" element={<Pagina_processos_ProcessoDetalhe_tsx />}>
          <Route index element={<Navigate to="resumo" replace />} />
          <Route path="/processos/:id/resumo" element={<Pagina_processos_abas_AbaResumo_tsx />} />
          <Route path="/processos/:id/itens" element={<Pagina_processos_abas_AbaItens_tsx />} />
          <Route path="/processos/:id/pedidos" element={<Pagina_processos_abas_AbaPedidos_tsx />} />
          <Route
            path="/processos/:id/embarque"
            element={<Pagina_processos_abas_AbaEmbarque_tsx />}
          />
          <Route
            path="/processos/:id/documentos"
            element={<Pagina_processos_abas_AbaDocumentos_tsx />}
          />
          <Route path="/processos/:id/aduana" element={<Pagina_processos_abas_AbaAduana_tsx />} />
          <Route
            path="/processos/:id/financeiro"
            element={<Pagina_processos_abas_AbaFinanceiro_tsx />}
          />
          <Route path="/processos/:id/custos" element={<Pagina_processos_abas_AbaCustos_tsx />} />
          <Route
            path="/processos/:id/qualidade"
            element={<Pagina_processos_abas_AbaQualidade_tsx />}
          />
          <Route path="/processos/:id/riscos" element={<Pagina_processos_abas_AbaRiscos_tsx />} />
          <Route
            path="/processos/:id/checklist"
            element={<Pagina_processos_abas_AbaChecklist_tsx />}
          />
          <Route
            path="/processos/:id/historico"
            element={<Pagina_processos_abas_AbaHistorico_tsx />}
          />
        </Route>
        <Route
          path="*"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_nao_encontrada_NaoEncontrada_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
        <Route
          path="/nao-encontrada"
          element={
            <ProtectedRoute requiredRole={ROLES_TODOS}>
              <RouteSkeleton variant="form">
                <Pagina_nao_encontrada_NaoEncontrada_tsx />
              </RouteSkeleton>
            </ProtectedRoute>
          }
        />
      </Route>
    </>
  );
}
