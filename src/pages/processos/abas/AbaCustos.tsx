import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /processos/:id/custos — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function AbaCustos() {
  return <PaginaProvisoria rota="/processos/:id/custos" />;
}
