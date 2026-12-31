import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /publico/cotacao/:token — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function CotacaoPublica() {
  return <PaginaProvisoria rota="/publico/cotacao/:token" />;
}
