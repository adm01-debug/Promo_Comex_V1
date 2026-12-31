import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /pedidos/:id — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function PedidoDetalhe() {
  return <PaginaProvisoria rota="/pedidos/:id" />;
}
