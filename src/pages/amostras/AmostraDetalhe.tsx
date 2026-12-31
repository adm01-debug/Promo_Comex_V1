import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /amostras/:id — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function AmostraDetalhe() {
  return <PaginaProvisoria rota="/amostras/:id" />;
}
