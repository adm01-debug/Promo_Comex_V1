import { PaginaProvisoria } from "../PaginaProvisoria";

/** /conhecimento/:slug — página provisória da E308; a etapa da tela troca pelo conteúdo real. */
export default function Artigo() {
  return <PaginaProvisoria rota="/conhecimento/:slug" />;
}
