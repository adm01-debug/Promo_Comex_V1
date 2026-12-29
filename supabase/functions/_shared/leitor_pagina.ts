/**
 * Leitor de página pública de marketplace de venda (E268).
 *
 * A leitura é a de um comprador: uma requisição por vez, espera entre elas,
 * `robots.txt` respeitado, sem cookie de conta e sem contorno de bloqueio. O que
 * o site serve é o que se lê; seletor quebrado, captcha e 403/429 são situações
 * distintas e nenhuma vira erro genérico.
 *
 * Nenhum seletor mora aqui: tudo vem de `marketplace_catalogo.seletores`.
 * Nenhuma leitura sai daqui sem passar por `buscar` — é ele que aplica o teto de
 * bytes, o tempo e a regra de não seguir redirecionamento para outro domínio, e é
 * ele que o teste troca para provar que rodar sem rede funciona.
 */

export const LIMITE_BYTES = 3 * 1024 * 1024;
export const LIMITE_MS = 20_000;
export const ROBOTS_VALIDADE_MS = 24 * 60 * 60 * 1000;
export const ESPERA_MAXIMA_MS = 60_000;

/** Cabeçalhos que qualquer navegador manda. Nada de `cookie`, nada de conta. */
export const CABECALHOS_PADRAO: Record<string, string> = {
  "accept": "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8",
  "accept-language": "en-US,en;q=0.9,zh-CN;q=0.8,pt-BR;q=0.7",
  "user-agent":
    "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
};

// ---------------------------------------------------------------------------
// Erros tipados

/** O site recusou por excesso de requisições: parar a busca e esperar. */
export class LimiteDoSite extends Error {
  readonly status: number;
  readonly esperarMs: number;
  constructor(motivo: string, status = 429, esperarMs = ESPERA_MAXIMA_MS) {
    super(motivo);
    this.name = "LimiteDoSite";
    this.status = status;
    this.esperarMs = esperarMs;
  }
}

/** `robots.txt` veda o endereço: a leitura não acontece. */
export class VedaPeloRobots extends Error {
  readonly url: string;
  constructor(url: string) {
    super("vedado_pelo_robots");
    this.name = "VedaPeloRobots";
    this.url = url;
  }
}

/** A página veio, mas o site não serve a leitura (captcha, 403, desafio). */
export class BloqueioDoSite extends Error {
  readonly status: number;
  readonly detalhe: string;
  constructor(detalhe: string, status = 200) {
    super("bloqueio_do_site");
    this.name = "BloqueioDoSite";
    this.status = status;
    this.detalhe = detalhe;
  }
}

/** A página veio sem os itens: endereço errado, sítio mudado ou carregado por script. */
export class ForaDoPadrao extends Error {
  readonly detalhe: string;
  constructor(detalhe: string) {
    super("fora_do_padrao");
    this.name = "ForaDoPadrao";
    this.detalhe = detalhe;
  }
}

/** Falha de transporte que não é 403, 429 nem 5xx tratado. */
export class FalhaDeLeitura extends Error {
  readonly status: number;
  constructor(motivo: string, status = 0) {
    super(motivo);
    this.name = "FalhaDeLeitura";
    this.status = status;
  }
}

// ---------------------------------------------------------------------------
// O que vem do catálogo

/** Só o que o leitor usa de `marketplace_catalogo`. */
export interface CatalogoLeitura {
  plataforma: string;
  url_base: string;
  intervalo_ms: number;
  paginas_por_busca: number;
  respeita_robots: boolean;
  parametros?: Record<string, unknown> | null;
  seletores?: Record<string, unknown> | null;
  url_busca_padrao?: string | null;
}

/** Um item da lista de resultados: o que o site declarou, sem dedução. */
export interface ItemLido {
  nome: string;
  url_perfil: string;
  preco: string | null;
  moeda: string | null;
  pedido_minimo: string | null;
  cidade: string | null;
  selos: string[];
}

export interface ResultadoLeitura {
  url: string;
  httpStatus: number;
  duracaoMs: number;
  itens: ItemLido[];
  /** `ok` quando a lista foi lida; `fora_do_padrao` quando veio sem itens. */
  situacao: "ok" | "fora_do_padrao";
  detalhe: string | null;
}

export interface ResultadoRobots {
  /** Caminhos vedados para o nosso agente; vazio quando nada veda. */
  vedados: string[];
  /** Teto de espera pedido pelo site, quando declarado em `crawl-delay`. */
  crawlDelayMs: number;
  lidoEmMs: number;
  urlRobots: string;
}

export interface ConfiguracaoLeitura {
  /** Faz a requisição e devolve o corpo. Trocar no teste é como se prova ler sem rede. */
  buscar?: (url: string, init: RequestInit) => Promise<Response>;
  /** Relógio injetável: o teste não depende de tempo real. */
  agora?: () => number;
  dormir?: (ms: number) => Promise<void>;
  /** Cache de `robots.txt` por domínio, com validade de um dia. */
  cacheRobots?: Map<string, ResultadoRobots>;
}

// ---------------------------------------------------------------------------
// Utilidades

/** Só `http:` e `https:` entram; `file:`, `ftp:` e endereço relativo ficam de fora. */
export function enderecoSeguro(url: string): URL {
  let u: URL;
  try {
    u = new URL(url);
  } catch {
    throw new FalhaDeLeitura("url_invalida");
  }
  if (u.protocol !== "http:" && u.protocol !== "https:") throw new FalhaDeLeitura("url_nao_http");
  return u;
}

/** Mesmo site = mesmo `host`. `www.` conta como o mesmo site; subdomínio não conta. */
export function mesmoSite(a: string, b: string): boolean {
  const semWww = (h: string) => h.toLowerCase().replace(/^www\./, "");
  try {
    return semWww(new URL(a).host) === semWww(new URL(b).host);
  } catch {
    return false;
  }
}

const ENTIDADES: Record<string, string> = {
  "&amp;": "&",
  "&lt;": "<",
  "&gt;": ">",
  "&quot;": '"',
  "&#39;": "'",
  "&apos;": "'",
  "&nbsp;": " ",
};

/** Nomes de etiqueta que não fecham e não abrem escopo: `<br>`, `<img>`. */
const VAZIAS = new Set([
  "br",
  "img",
  "input",
  "hr",
  "meta",
  "link",
  "source",
  "wbr",
  "area",
  "col",
  "embed",
]);

/** Tira só as etiquetas de verdade; `18 < 20` e `>>` em texto ficam. */
function semEtiquetas(html: string): string {
  return html.replace(/<\/?[a-z][a-z0-9]*\b[^>]*>/gi, " ");
}

/** Texto de um trecho de HTML: sem etiqueta, sem entidade, sem espaço dobrado. */
export function texto(html: string): string {
  return semEtiquetas(html)
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Number(n)))
    .replace(/&[a-z]+;|&#39;/gi, (e) => ENTIDADES[e.toLowerCase()] ?? e)
    .replace(/\s+/g, " ")
    .trim();
}

/** Valor de um atributo em uma etiqueta; `null` quando não existe. */
export function atributo(tag: string, nome: string): string | null {
  const re = new RegExp(`\\b${nome}\\s*=\\s*("([^"]*)"|'([^']*)'|([^\\s>]+))`, "i");
  const m = tag.match(re);
  if (!m) return null;
  return m[2] ?? m[3] ?? m[4] ?? null;
}

// ---------------------------------------------------------------------------
// Etiquetas

const RE_ETIQUETA = /<(\/?)([a-z][a-z0-9]*)\b[^>]*>/gi;

interface Etiqueta {
  /** Posição do `<` ou do `</`. */
  inicio: number;
  /** Posição logo depois do `>`. */
  fim: number;
  nome: string;
  fecha: boolean;
  bruta: string;
}

/** Todas as etiquetas do trecho, na ordem em que aparecem. */
function etiquetasDe(html: string): Etiqueta[] {
  const saida: Etiqueta[] = [];
  for (const m of html.matchAll(RE_ETIQUETA)) {
    saida.push({
      inicio: m.index ?? 0,
      fim: (m.index ?? 0) + m[0].length,
      nome: (m[2] ?? "").toLowerCase(),
      fecha: m[1] === "/",
      bruta: m[0],
    });
  }
  return saida;
}

/**
 * Corpo de uma etiqueta: da abertura até o `</nome>` que fecha esta mesma etiqueta.
 *
 * A varredura é sobre a lista de etiquetas do documento, contando só o nome pedido:
 * as marcadas como vazias (`br`, `img`) e as que não fecham nunca mudam a contagem.
 */
function corpoDaTag(html: string, inicio: number, nome: string): string {
  const alvo = nome.toLowerCase();
  if (VAZIAS.has(alvo)) {
    const fim = html.indexOf(">", inicio);
    return html.slice(inicio, fim < 0 ? html.length : fim + 1);
  }
  let nivel = 0;
  for (const e of etiquetasDe(html)) {
    if (e.inicio < inicio || e.nome !== alvo) continue;
    if (e.fecha) {
      nivel--;
      if (nivel <= 0) return html.slice(inicio, e.fim);
    } else {
      nivel++;
    }
  }
  return html.slice(inicio);
}

/** Uma parte do seletor casou com a etiqueta? */
function casouParte(e: Etiqueta, parte: string): boolean {
  const pedaco = parte.trim().replace(/^[a-z][a-z0-9]*/i, "");
  const classe = pedaco.match(/^\.([\w-]+)$/);
  if (classe) {
    const re = new RegExp(
      `\\bclass\\s*=\\s*(["'])[^"']*(?<![\\w-])${classe[1]}(?![\\w-])[^"']*\\1`,
    );
    return re.test(e.bruta);
  }
  const dado = pedaco.match(/^\[([\w-]+)(?:=["']?([^"'\]]*)["']?)?\]$/);
  if (dado) {
    const valor = atributo(e.bruta, dado[1]);
    return valor !== null && (dado[2] === undefined || valor === dado[2]);
  }
  const etiqueta = parte.trim().match(/^([a-z][a-z0-9]*)$/i);
  return etiqueta ? e.nome === etiqueta[1].toLowerCase() : false;
}

const PILHAS = new Map<string, Set<string>[]>();

/** Quais etiquetas estão abertas em cada etiqueta do documento, na ordem. */
function pilhasPorEtiqueta(html: string, etiquetas: Etiqueta[]): Set<string>[] {
  const guardado = PILHAS.get(html);
  if (guardado && guardado.length === etiquetas.length) return guardado;
  const pilha: string[] = [];
  const saida: Set<string>[] = [];
  for (const e of etiquetas) {
    saida.push(new Set(pilha));
    if (VAZIAS.has(e.nome)) continue;
    if (e.fecha) {
      const i = pilha.lastIndexOf(e.nome);
      if (i >= 0) pilha.length = i;
    } else {
      pilha.push(e.nome);
    }
  }
  if (PILHAS.size > 8) PILHAS.clear();
  PILHAS.set(html, saida);
  return saida;
}

/** Divide o seletor composto, sem deixar `undefined` na lista. */
function partesDoSeletor(seletor: string): string[] {
  const partes: string[] = [];
  for (const pedaco of seletor.trim().split(/\s*(>)\s*|\s+/)) {
    if (pedaco === ">") partes.push(">");
    else if (typeof pedaco === "string" && pedaco.trim() !== "") partes.push(pedaco.trim());
  }
  return partes;
}

/**
 * O seletor composto casa nesta posição da lista de etiquetas?
 *
 * `A B` exige `A` aberta na hora, `A > B` exige `A` como pai direto. Os seletores
 * são só os que o catálogo declara: `classe`, `[dado]` e `etiqueta`, combinados com
 * espaço e `>`. Como é conferido no atributo da etiqueta, `.price` não casa no
 * `<div class="gallery-offer-price">` que o contém.
 */
function casouSeletor(
  html: string,
  etiquetas: Etiqueta[],
  indice: number,
  seletor: string,
): boolean {
  const partes = partesDoSeletor(seletor);
  if (partes.length === 0 || partes[partes.length - 1] === ">") return false;
  if (!casouParte(etiquetas[indice], partes[partes.length - 1])) return false;
  if (partes.length === 1) return true;

  let i = partes.length - 2;
  while (i >= 0) {
    const parte = partes[i];
    if (parte === ">") {
      i--;
      if (i < 0) return true;
      let pai: Etiqueta | undefined;
      for (let j = indice - 1; j >= 0; j--) {
        if (etiquetas[j].fecha || VAZIAS.has(etiquetas[j].nome)) continue;
        pai = etiquetas[j];
        break;
      }
      if (!pai || !casouParte(pai, partes[i])) return false;
    } else {
      const abertas = pilhasPorEtiqueta(html, etiquetas)[indice];
      const temAncestral = etiquetas.some((a, j) =>
        j < indice && !a.fecha && !VAZIAS.has(a.nome) && abertas.has(a.nome) && casouParte(a, parte)
      );
      if (!temAncestral) return false;
    }
    i--;
  }
  return true;
}
/**
 * Posição da primeira etiqueta que casa com o seletor.
 *
 * Um seletor do catálogo pode listar várias partes com `,`: vale a que aparece
 * primeiro no documento.
 */
function posicaoDe(
  html: string,
  seletor: string,
  aPartirDe = 0,
): { inicio: number; nome: string; abertura: string } | null {
  const partes = seletor.split(",").map((s) => s.trim()).filter((s) => s.length > 0);
  if (partes.length === 0) return null;
  const etiquetas = etiquetasDe(html);
  for (let i = 0; i < etiquetas.length; i++) {
    const e = etiquetas[i];
    if (e.fecha || e.inicio < aPartirDe) continue;
    if (partes.some((p) => casouSeletor(html, etiquetas, i, p))) {
      return { inicio: e.inicio, nome: e.nome, abertura: e.bruta };
    }
  }
  return null;
}
/** Todos os valores de um seletor, na ordem em que aparecem: o texto de cada um. */
function valoresDe(html: string, seletor: string): string[] {
  const saida: string[] = [];
  for (const alvo of seletor.split(",").map((s) => s.trim()).filter((s) => s.length > 0)) {
    let de = 0;
    for (;;) {
      const pos = posicaoDe(html, alvo, de);
      if (!pos) break;
      const limpo = texto(corpoDaTag(html, pos.inicio, pos.nome));
      if (limpo.length > 0 && !saida.includes(limpo)) saida.push(limpo);
      de = pos.inicio + Math.max(pos.abertura.length, 1);
    }
  }
  return saida;
}

/** Primeiro valor de um sub-seletor dentro de um item: o texto, ou o atributo pedido. */
export function primeiro(bloco: string, seletor: string | undefined, attr?: string): string | null {
  if (!seletor) return null;
  const pos = posicaoDe(bloco, seletor);
  if (!pos) return null;
  if (attr) {
    const valor = atributo(pos.abertura, attr);
    return valor === null ? null : valor.trim();
  }
  const limpo = texto(corpoDaTag(bloco, pos.inicio, pos.nome));
  return limpo.length > 0 ? limpo : null;
}

/** Todos os textos de um sub-seletor: os selos aparecem como lista, sem repetir. */
function todos(bloco: string, seletor: string | undefined): string[] {
  if (!seletor) return [];
  return valoresDe(bloco, seletor);
}

/** Todos os blocos de item de um seletor, com o HTML completo de cada item. */
export function blocosDeItem(html: string, seletor: string): string[] {
  const saida: string[] = [];
  let de = 0;
  for (;;) {
    const pos = posicaoDe(html, seletor, de);
    if (!pos) break;
    const bloco = corpoDaTag(html, pos.inicio, pos.nome);
    if (bloco.length === 0) break;
    saida.push(bloco);
    de = pos.inicio + Math.max(bloco.length, 1);
  }
  return saida;
}

/** Moeda declarada no preço (`US$`, `CNY`, `R$`); `null` quando o site não diz. */
export function moedaDoPreco(preco: string | null): string | null {
  if (!preco) return null;
  const u = preco.match(/(CNY|RMB|USD|US\$|EUR|BRL|R\$|JPY)\b/i);
  if (!u) return null;
  const m = u[1].toUpperCase();
  if (m === "RMB") return "CNY";
  if (m === "US$") return "USD";
  if (m === "R$") return "BRL";
  return m;
}

/** Os seletores que o leitor usa, já normalizados. */
export interface Seletores {
  lista?: string;
  item?: string;
  nome?: string;
  url_perfil?: string;
  preco?: string;
  moq?: string;
  cidade?: string;
  selos?: string;
  /** Sinal de que a página pediu verificação em vez de servir a lista. */
  bloqueio?: string;
}

export function seletoresDe(catalogo: CatalogoLeitura): Seletores {
  const s = (catalogo.seletores ?? {}) as Record<string, unknown>;
  const txt = (v: unknown) => (typeof v === "string" && v.trim().length > 0 ? v.trim() : undefined);
  return {
    lista: txt(s.lista),
    item: txt(s.item),
    nome: txt(s.nome),
    url_perfil: txt(s.url_perfil),
    preco: txt(s.preco),
    moq: txt(s.moq),
    cidade: txt(s.cidade),
    selos: txt(s.selos),
    bloqueio: txt(s.bloqueio),
  };
}

/** Lê os itens da página de busca: o que o site declarou, item por item. */
export function extrairItens(
  html: string,
  seletores: Seletores | Record<string, unknown>,
): ItemLido[] {
  const s: Seletores = "lista" in seletores || "item" in seletores
    ? (seletores as Seletores)
    : seletoresDe({ seletores: seletores as Record<string, unknown> } as CatalogoLeitura);
  const base = s.lista ?? s.item;
  if (!base) return [];
  const itens: ItemLido[] = [];
  for (const bloco of blocosDeItem(html, base)) {
    const nome = primeiro(bloco, s.nome);
    const url = primeiro(bloco, s.url_perfil, "href");
    if (!nome || !url) continue; // item sem nome ou sem endereço não é item
    const preco = primeiro(bloco, s.preco);
    itens.push({
      nome,
      url_perfil: url,
      preco,
      moeda: moedaDoPreco(preco),
      pedido_minimo: primeiro(bloco, s.moq),
      cidade: primeiro(bloco, s.cidade),
      selos: todos(bloco, s.selos),
    });
  }
  return itens;
}

// ---------------------------------------------------------------------------
// robots.txt

/**
 * Lê o `robots.txt` do domínio e diz o que ele veda para o nosso agente.
 *
 * Só as regras que valem para `*` e para o nosso nome (`promoBot`) são lidas;
 * `Allow` mais longo vence `Disallow` mais longo, como o padrão manda. Sem
 * `robots.txt` (404) nada é vedado — é assim que a web funciona.
 */
export function interpretarRobots(txt: string): { vedados: string[]; crawlDelayMs: number } {
  const linhas = txt.split(/\r?\n/).map((l) => l.replace(/#.*$/, "").trim()).filter((l) =>
    l !== ""
  );
  const grupos: {
    agentes: string[];
    regras: { tipo: "allow" | "disallow"; caminho: string }[];
    delay: number;
  }[] = [];
  let atual: {
    agentes: string[];
    regras: { tipo: "allow" | "disallow"; caminho: string }[];
    delay: number;
  } | null = null;
  let ultimoFoiAgente = false;
  for (const linha of linhas) {
    const [campoBruto, ...resto] = linha.split(":");
    const campo = campoBruto.trim().toLowerCase();
    const valor = resto.join(":").trim();
    if (campo === "user-agent") {
      if (!atual || !ultimoFoiAgente) {
        atual = { agentes: [], regras: [], delay: 0 };
        grupos.push(atual);
      }
      atual.agentes.push(valor.toLowerCase());
      ultimoFoiAgente = true;
      continue;
    }
    ultimoFoiAgente = false;
    if (!atual) continue;
    if (campo === "disallow" && valor !== "") {
      atual.regras.push({ tipo: "disallow", caminho: valor });
    } else if (campo === "allow" && valor !== "") {
      atual.regras.push({ tipo: "allow", caminho: valor });
    } else if (campo === "crawl-delay") {
      const n = Number(valor);
      if (Number.isFinite(n) && n > 0) atual.delay = Math.min(n * 1000, ESPERA_MAXIMA_MS);
    }
  }
  const nossos = grupos.filter((g) => g.agentes.some((a) => a === "*" || a.includes("promo")));
  const vedados: string[] = [];
  let crawlDelayMs = 0;
  for (const g of nossos) {
    crawlDelayMs = Math.max(crawlDelayMs, g.delay);
    for (const r of g.regras) vedados.push(r.tipo === "allow" ? `!${r.caminho}` : r.caminho);
  }
  return { vedados, crawlDelayMs };
}

/**
 * O caminho está vedado? `Allow` mais longo vence `Disallow` mais longo; o `Allow`
 * de um caminho exato não abre o que vem embaixo dele (`/search/company` libera
 * `/search/company` e `?termo=`, não `/search/company/abc`).
 */
/** O caminho da regra casa com o caminho pedido? `Disallow` casa por prefixo; `Allow` sem barra final casa o próprio caminho. */
export function casouCaminho(regra: string, caminho: string): boolean {
  if (caminho === regra) return true;
  const resto = caminho.slice(regra.length);
  if (resto.length === 0 || !caminho.startsWith(regra)) return false;
  return regra.endsWith("/") || resto.startsWith("?");
}

export function robotsVeda(vedados: string[], caminho: string): boolean {
  let melhorPermitido = -1;
  let melhorVedado = -1;
  for (const r of vedados) {
    const liberando = r.startsWith("!");
    const p = liberando ? r.slice(1) : r;
    const casa = casouCaminho(p, caminho);
    if (!casa) continue;
    if (liberando) melhorPermitido = Math.max(melhorPermitido, p.length);
    else melhorVedado = Math.max(melhorVedado, p.length);
  }
  return melhorVedado > melhorPermitido;
}
// ---------------------------------------------------------------------------
// Leitura

export const CACHE_ROBOTS = new Map<string, ResultadoRobots>();
const ULTIMA_REQUISICAO = new Map<string, number>();

/** Zera o cache de `robots.txt` e a marca de última requisição (usado no teste). */
export function limparCaches(): void {
  CACHE_ROBOTS.clear();
  ULTIMA_REQUISICAO.clear();
}

const dormirPadrao = (ms: number): Promise<void> => new Promise((r) => setTimeout(r, ms));

const SINAL_DE_BLOQUEIO =
  /captcha|验证码|verify (?:that )?you are (?:a )?human|access denied|请完成验证|滑动验证|人机验证|访问受限/i;

/** A resposta é bloqueio, não conteúdo? 403, 429, 503 de desafio e captcha no corpo. */
export function bloqueioDaResposta(
  status: number,
  corpo: string,
): BloqueioDoSite | LimiteDoSite | null {
  if (status === 429) return new LimiteDoSite("resposta_429", 429);
  if (status === 403) return new BloqueioDoSite("resposta_403", 403);
  if (status === 503 && /challenge|checkpoint|captcha/i.test(corpo)) {
    return new BloqueioDoSite("desafio_503", 503);
  }
  if (SINAL_DE_BLOQUEIO.test(corpo.slice(0, 20_000))) {
    return new BloqueioDoSite("sinal_de_verificacao", status);
  }
  return null;
}

export interface OpcoesLeitura {
  /** Seletor de bloqueio vindo do catálogo; some com o `SINAL_DE_BLOQUEIO`. */
  seletorBloqueio?: string;
}

export async function lerRobots(
  urlPagina: string,
  cfg: ConfiguracaoLeitura,
): Promise<ResultadoRobots> {
  const alvo = enderecoSeguro(urlPagina);
  const urlRobots = `${alvo.protocol}//${alvo.host}/robots.txt`;
  const cache = cfg.cacheRobots ?? CACHE_ROBOTS;
  const agora = cfg.agora ?? (() => Date.now());
  const guardado = cache.get(alvo.host);
  if (guardado && agora() - guardado.lidoEmMs < ROBOTS_VALIDADE_MS) return guardado;

  const buscar = cfg.buscar ?? ((u: string, init: RequestInit) => fetch(u, init));
  const vazio: ResultadoRobots = { vedados: [], crawlDelayMs: 0, lidoEmMs: agora(), urlRobots };
  let lido = vazio;
  try {
    const resposta = await buscar(urlRobots, {
      method: "GET",
      headers: { ...CABECALHOS_PADRAO, accept: "text/plain,*/*" },
      redirect: "follow",
    });
    if (resposta.ok) {
      const bruto = await resposta.text();
      const regras = interpretarRobots(bruto);
      lido = {
        vedados: regras.vedados,
        crawlDelayMs: regras.crawlDelayMs,
        lidoEmMs: agora(),
        urlRobots,
      };
    } else if (resposta.status === 429) {
      throw new LimiteDoSite("robots_429", 429);
    }
  } catch (e) {
    if (e instanceof LimiteDoSite) throw e;
    // robots.txt inacessível: sem regra conhecida, a leitura segue com o intervalo do catálogo
    lido = vazio;
  }
  cache.set(alvo.host, lido);
  return lido;
}

/**
 * Abre a página e devolve o HTML, ou um dos erros tipados.
 *
 * Ordem: endereço válido → `robots.txt` → espera do intervalo → requisição com
 * teto de tempo → teto de bytes → mesmo domínio → bloqueio → conteúdo.
 */
export async function lerPagina(
  url: string,
  catalogo: CatalogoLeitura,
  cfg: ConfiguracaoLeitura = {},
  opcoes: OpcoesLeitura = {},
): Promise<string> {
  const agora = cfg.agora ?? (() => Date.now());
  const dormir = cfg.dormir ?? dormirPadrao;
  const buscar = cfg.buscar ?? ((u: string, init: RequestInit) => fetch(u, init));
  const alvo = enderecoSeguro(url);

  let intervalo = catalogo.intervalo_ms;
  if (catalogo.respeita_robots) {
    const regras = await lerRobots(url, cfg);
    if (robotsVeda(regras.vedados, alvo.pathname + alvo.search)) throw new VedaPeloRobots(url);
    intervalo = Math.max(intervalo, regras.crawlDelayMs);
  }
  await esperarVez(alvo.host, intervalo, agora, dormir);
  const cabecalhos: Record<string, string> = { ...CABECALHOS_PADRAO };
  const doCatalogo = (catalogo.parametros ?? {}) as Record<string, unknown>;
  if (doCatalogo.cabecalho && typeof doCatalogo.cabecalho === "object") {
    for (const [k, v] of Object.entries(doCatalogo.cabecalho as Record<string, unknown>)) {
      const nome = k.toLowerCase();
      if (typeof v !== "string" || nome === "cookie" || nome === "authorization") continue;
      cabecalhos[nome] = v;
    }
  }

  const controle = new AbortController();
  const timer = setTimeout(() => controle.abort(), LIMITE_MS);
  let resposta: Response;
  try {
    resposta = await buscar(url, {
      method: "GET",
      headers: cabecalhos,
      redirect: "follow",
      signal: controle.signal,
    });
  } catch (e) {
    if (e instanceof LimiteDoSite || e instanceof BloqueioDoSite) throw e;
    throw new FalhaDeLeitura("falha_de_rede");
  } finally {
    clearTimeout(timer);
  }

  const final = resposta.url || url;
  if (resposta.redirected && !mesmoSite(url, final)) {
    throw new ForaDoPadrao("redirecionou_para_outro_dominio");
  }

  const bruto = await resposta.text();
  if (bruto.length > LIMITE_BYTES) throw new ForaDoPadrao("pagina_acima_de_3mb");

  const bloqueio = bloqueioDaResposta(resposta.status, bruto);
  if (bloqueio) throw bloqueio;
  if (resposta.status >= 400) {
    throw new FalhaDeLeitura(`resposta_${resposta.status}`, resposta.status);
  }

  if (opcoes.seletorBloqueio && posicaoDe(bruto, opcoes.seletorBloqueio)) {
    throw new BloqueioDoSite("seletor_de_bloqueio", resposta.status);
  }
  return bruto;
}

async function esperarVez(
  host: string,
  intervaloMs: number,
  agora: () => number,
  dormir: (ms: number) => Promise<void>,
): Promise<void> {
  const ultima = ULTIMA_REQUISICAO.get(host);
  if (ultima !== undefined) {
    const falta = ultima + intervaloMs - agora();
    if (falta > 0) await dormir(Math.min(falta, ESPERA_MAXIMA_MS));
  }
  ULTIMA_REQUISICAO.set(host, agora());
}

/**
 * Lê uma página de busca e devolve os itens, com o passo registrável.
 * Página sem item nenhum é `fora_do_padrao`: "não achou" é diferente de "não conseguiu ler".
 */
export async function lerBusca(
  urlBusca: string,
  catalogo: CatalogoLeitura,
  cfg: ConfiguracaoLeitura = {},
): Promise<ResultadoLeitura> {
  const agora = cfg.agora ?? (() => Date.now());
  const inicio = agora();
  const seletores = seletoresDe(catalogo);
  const html = await lerPagina(urlBusca, catalogo, cfg, { seletorBloqueio: seletores.bloqueio });
  const itens = extrairItens(html, seletores);
  const duracaoMs = agora() - inicio;
  if (itens.length === 0) {
    throw new ForaDoPadrao(`sem_itens_no_seletor_${seletores.lista ?? "ausente"}`);
  }
  return { url: urlBusca, httpStatus: 200, duracaoMs, itens, situacao: "ok", detalhe: null };
}

/**
 * Preenche o molde de busca do catálogo: `{termo}`, `{pagina}` e `{filtros}`.
 * Sem molde, devolve o endereço base com o termo na consulta `?q=`.
 */
export function enderecoDeBusca(
  catalogo: CatalogoLeitura,
  termo: string,
  pagina = 1,
  filtros: Record<string, string> = {},
): string {
  const t = encodeURIComponent(termo.trim());
  const f = encodeURIComponent(new URLSearchParams(filtros).toString());
  if (typeof catalogo.url_busca_padrao === "string" && catalogo.url_busca_padrao.length > 0) {
    return catalogo.url_busca_padrao.replaceAll("{termo}", t).replaceAll("{pagina}", String(pagina))
      .replaceAll(
        "{filtros}",
        f,
      );
  }
  const u = new URL(catalogo.url_base);
  u.searchParams.set("q", termo.trim());
  if (pagina > 1) u.searchParams.set("page", String(pagina));
  return u.toString();
}
