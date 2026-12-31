/** Papéis do Comex, na grafia do enum `app_role` do banco (E018). */
export type AppRole =
  "admin" | "diretor" | "coordinator" | "buyer" | "finance" | "assistente" | "viewer";

export const ROLES_TODOS: AppRole[] = [
  "admin",
  "diretor",
  "coordinator",
  "buyer",
  "finance",
  "assistente",
  "viewer",
];
export const ROLES_COMPRA: AppRole[] = ["admin", "coordinator", "buyer"];
export const ROLES_VALORES: AppRole[] = ["admin", "diretor", "coordinator", "buyer", "finance"];
export const ROLES_FINANCEIRO: AppRole[] = ["admin", "diretor", "coordinator", "finance"];
export const ROLES_CAIXA: AppRole[] = ["admin", "diretor", "finance"];
export const ROLES_CONTRATOS: AppRole[] = ["admin", "diretor", "coordinator", "buyer"];
export const ROLES_CONFIG: AppRole[] = ["admin", "coordinator"];
export const ROLES_FISCAL: AppRole[] = ["admin", "finance"];
export const ROLES_DIRECAO: AppRole[] = ["admin", "diretor"];
export const ROLES_ADMIN: AppRole[] = ["admin"];

/** Rotas com lista de papéis. Toda rota sem parâmetro do contrato está aqui. */
export const PAPEIS_POR_HREF: Readonly<Record<string, AppRole[]>> = {
  "/": ROLES_TODOS,
  "/excecoes": ROLES_TODOS,
  "/pendencias": ROLES_TODOS,
  "/tarefas": ROLES_TODOS,
  "/notificacoes": ROLES_TODOS,
  "/busca": ROLES_TODOS,
  "/processos": ROLES_TODOS,
  "/processos/lista": ROLES_TODOS,
  "/processos/calendario": ROLES_TODOS,
  "/processos/linha-do-tempo": ROLES_TODOS,
  "/processos/mapa": ROLES_TODOS,
  "/processos/novo": ROLES_COMPRA,
  "/pedidos": ROLES_TODOS,
  "/embarques": ROLES_TODOS,
  "/conteineres": ROLES_TODOS,
  "/documentos": ROLES_TODOS,
  "/ocorrencias": ROLES_TODOS,
  "/recebimentos": ROLES_TODOS,
  "/inteligencia": ROLES_TODOS,
  "/inteligencia/importadores": ROLES_TODOS,
  "/inteligencia/exportadores": ROLES_TODOS,
  "/inteligencia/embarques": ROLES_TODOS,
  "/inteligencia/rede": ROLES_TODOS,
  "/inteligencia/matriz": ROLES_TODOS,
  "/inteligencia/comparar-periodos": ROLES_TODOS,
  "/inteligencia/precos": ROLES_TODOS,
  "/inteligencia/anatel": ROLES_TODOS,
  "/inteligencia/monitoramentos": ROLES_COMPRA,
  "/inteligencia/deduplicacao": ROLES_COMPRA,
  "/inteligencia/importar": ROLES_COMPRA,
  "/inteligencia/fontes": ROLES_CONFIG,
  "/fornecedores": ROLES_TODOS,
  "/fornecedores/busca": ROLES_TODOS,
  "/fornecedores/comparar": ROLES_TODOS,
  "/fornecedores/listas": ROLES_TODOS,
  "/cotacoes": ROLES_TODOS,
  "/cotacoes/nova": ROLES_COMPRA,
  "/amostras": ROLES_TODOS,
  "/inspecoes": ROLES_TODOS,
  "/mensagens": ROLES_COMPRA,
  "/contratos": ROLES_CONTRATOS,
  "/financeiro/pagamentos": ROLES_VALORES,
  "/financeiro/cambio": ROLES_VALORES,
  "/financeiro/numerarios": ROLES_VALORES,
  "/financeiro/despesas": ROLES_VALORES,
  "/financeiro/custos": ROLES_VALORES,
  "/financeiro/fluxo-de-caixa": ROLES_CAIXA,
  "/financeiro/radar": ROLES_FINANCEIRO,
  "/simulador": ROLES_VALORES,
  "/simulador/nova": ROLES_VALORES,
  "/ferramentas/cubagem": ROLES_TODOS,
  "/ferramentas/prazos": ROLES_TODOS,
  "/ferramentas/ncm": ROLES_TODOS,
  "/ferramentas/aql": ROLES_TODOS,
  "/ferramentas/incoterms": ROLES_TODOS,
  "/planejamento": ROLES_VALORES,
  "/conhecimento": ROLES_TODOS,
  "/conhecimento/glossario": ROLES_TODOS,
  "/conhecimento/riscos": ROLES_TODOS,
  "/conhecimento/assistente": ROLES_TODOS,
  "/conhecimento/decisoes": ROLES_TODOS,
  "/conhecimento/licoes": ROLES_TODOS,
  "/cadastros/produtos": ROLES_TODOS,
  "/cadastros/ncm": ROLES_TODOS,
  "/cadastros/parceiros": ROLES_TODOS,
  "/cadastros/empresas": ROLES_DIRECAO,
  "/cadastros/tradings": ROLES_VALORES,
  "/cadastros/locais": ROLES_TODOS,
  "/cadastros/tabelas": ROLES_ADMIN,
  "/cadastros/fiscal": ROLES_FISCAL,
  "/relatorios": ROLES_TODOS,
  "/config/kanban": ROLES_CONFIG,
  "/config/alertas": ROLES_CONFIG,
  "/config/documentos": ROLES_CONFIG,
  "/config/custos": ROLES_FISCAL,
  "/config/verificacoes": ROLES_CONFIG,
  "/config/usuarios": ROLES_ADMIN,
  "/config/integracoes": ROLES_ADMIN,
  "/config/auditoria": ROLES_DIRECAO,
  "/config/sistema": ROLES_ADMIN,
  "/perfil": ROLES_TODOS,
};

/** Rotas que abrem sem sessão (as sete do contrato). */
export const ROTAS_PUBLICAS: ReadonlyArray<string> = [
  "/entrar",
  "/recuperar-senha",
  "/definir-senha",
  "/publico/cotacao/:token",
  "/publico/pedido/:token",
  "/publico/processo/:token",
  "/publico/despesa/:token",
];

/** Rota que exige sessão, mas não papel: conta autenticada ainda sem papel. */
export const ROTAS_SO_SESSAO: ReadonlyArray<string> = ["/sem-acesso"];
