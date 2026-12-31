import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /publico/processo/:token — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function ProcessoPublico() {
  return <PaginaProvisoria rota="/publico/processo/:token" />;
}
