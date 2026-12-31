import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /processos/:id/documentos — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function AbaDocumentos() {
  return <PaginaProvisoria rota="/processos/:id/documentos" />;
}
