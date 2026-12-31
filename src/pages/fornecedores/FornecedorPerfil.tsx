import { PaginaProvisoria } from "../PaginaProvisoria";

/** /fornecedores/:id — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function FornecedorPerfil() {
  return <PaginaProvisoria rota="/fornecedores/:id" />;
}
