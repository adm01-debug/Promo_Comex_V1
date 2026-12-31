import { PaginaProvisoria } from "../../_provisoria/PaginaProvisoria";

/** /fornecedores/listas/:id — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function ListaItens() {
  return <PaginaProvisoria rota="/fornecedores/listas/:id" />;
}
