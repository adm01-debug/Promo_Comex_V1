import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /publico/despesa/:token — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function DespesaPublica() {
  return <PaginaProvisoria rota="/publico/despesa/:token" />;
}
