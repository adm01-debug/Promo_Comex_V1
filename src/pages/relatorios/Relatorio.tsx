import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /relatorios/:codigo — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function Relatorio() {
  return <PaginaProvisoria rota="/relatorios/:codigo" />;
}
