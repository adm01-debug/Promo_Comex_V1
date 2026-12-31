import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /inspecoes/:id — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function InspecaoDetalhe() {
  return <PaginaProvisoria rota="/inspecoes/:id" />;
}
