import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /recebimentos/:id — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function RecebimentoDetalhe() {
  return <PaginaProvisoria rota="/recebimentos/:id" />;
}
