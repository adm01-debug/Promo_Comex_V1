import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /processos/:id/pedidos — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function AbaPedidos() {
  return <PaginaProvisoria rota="/processos/:id/pedidos" />;
}
