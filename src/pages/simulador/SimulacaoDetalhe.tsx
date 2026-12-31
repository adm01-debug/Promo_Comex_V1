import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /simulador/:id — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function SimulacaoDetalhe() {
  return <PaginaProvisoria rota="/simulador/:id" />;
}
