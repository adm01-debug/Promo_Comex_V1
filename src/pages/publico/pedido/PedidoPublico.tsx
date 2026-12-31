import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /publico/pedido/:token — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function PedidoPublico() {
  return <PaginaProvisoria rota="/publico/pedido/:token" />;
}
