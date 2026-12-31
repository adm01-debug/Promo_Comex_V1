import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /processos/:id/financeiro — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function AbaFinanceiro() {
  return <PaginaProvisoria rota="/processos/:id/financeiro" />;
}
