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
  'accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
  'accept-language': 'en-US,en;q=0.9,zh-CN;q=0.8,pt-BR;q=0.7',
  'user-agent':
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36',
};

// ---------------------------------------------------------------------------
// Erros tipados

/** O site recusou por excesso de requisições: parar a busca e esperar. */
export class LimiteDoSite extends Error {
  readonly status: number;
  readonly esperarMs: number;
  constructor(motivo: string, status = 429, esperarMs = ESPERA_MAXIMA_MS) {
    super(motivo);
    this.name = 'LimiteDoSite';
    this.status = status;
    this.esperarMs = esperarMs;
  }
}

/** `robots.txt` veda o endereço: a leitura não acontece. */
export class VedaPeloRobots extends Error {
  readonly url: string;
  constructor(url: string) {
    super('vedado_pelo_robots');
    this.name = 'VedaPeloRobots';
    this.url = url;
  }
}

/** A página veio, mas o site não serve a leitura (captcha, 403, desafio). */
export class BloqueioDoSite extends Error {
  readonly status: number;
  readonly detalhe: string;
  constructor(detalhe: string, status = 200) {
    super('bloqueio_do_site');
    this.name = 'BloqueioDoSite';
    this.status = status;
    this.detalhe = detalhe;
  }
}

/** A página veio sem os itens: endereço errado, sítio mudado ou carregado por script. */
export class ForaDoPadrao extends Error {
  readonly detalhe: string;
  constructor(detalhe: string) {
    super('fora_do_padrao');
    this.name = 'ForaDoPadrao';
    this.detalhe = detalhe;
  }
}

/** Falha de transporte que não é 403, 429 nem 5xx tratado. */
export class FalhaDeLeitura extends Error {
  readonly status: number;
  constructor(motivo: string, status = 0) {
    super(motivo);
    this.name = 'FalhaDeLeitura';
    this.status = status;
  }
}

// ---------------------------------------------------------------------------
// O que vem do catálogo/** Só o que o leitor usa de `marketplace_catalogo`. */
export interface CatalogoLeitura {
  plataforma: string;
  url_base: string;
  intervalo_ms: number;
  paginas_por_busca: number;
  respeita_robots: boolean;
  parametros?: Record<string, unknown> | null;
  seletores?: Record<string, unknown> | null;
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
  situacao: 'ok' | 'fora_do_padrao';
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
    throw new FalhaDeLeitura('url_invalida');
  }
  if (u.protocol !== 'http:' && u.protocol !== 'https:') throw new FalhaDeLeitura('url_nao_http');
  return u;
}

/** Mesmo site = mesmo `host`. `www.` conta como o mesmo site; subdomínio não conta. */
export function mesmoSite(a: string, b: string): boolean {
  const semWww = (h: string) => h.toLowerCase().replace(/^www\./, '');
  try {
    return semWww(new URL(a).host) === semWww(new URL(b).host);
  } catch {
    return false;
  }
}

const ENTIDADES: Record<string, string> = {
  '&amp;': '&',
  '&lt;': '<',
  '&gt;': '>',
  '&quot;': '"',
  '&#39;': "'",
  '&apos;': "'",
  '&nbsp;': ' ',
};

/**
 * Nomes de etiqueta que não fecham: sem contá-los, o corpo do `span` engoliria
 * o `img`/`br` e o texto sairia errado.
 */
const VAZIAS = new Set(['br', 'img', 'input', 'hr', 'meta', 'link', 'source', 'wbr', 'area', 'col', 'embed']);

/** Tira só as etiquetas de verdade; `18 < 20` e `>>` em texto ficam. */
function semEtiquetas(html: string): string {
  return html.replace(/<\/?[a-z][a-z0-9]*\b[^>]*>/gi, ' ');
}

/** Texto de um trecho de HTML: sem etiqueta, sem entidade, sem espaço dobrado. */
export function texto(html: string): string {
  return semEtiquetas(html)
    .replace(/&#(\d+);/g, (_, n) => String.fromCodePoint(Number(n)))
    .replace(/&[a-z]+;|&#39;/gi, (e) => ENTIDADES[e.toLowerCase()] ?? e)
    .replace(/\s+/g, ' ')
    .trim();
}
/** Valor de um atributo em uma etiqueta; `null` quando não existe. */
export function atributo(tag: string, nome: string): string | null {
  const re = new RegExp(`\\b${nome}\\s*=\\s*("([^"]*)"|'([^']*)'|([^\\s>]+))`, 'i');
  const m = tag.match(re);
  if (!m) return null;
  return m[2] ?? m[3] ?? m[4] ?? null;
}

/**
 * Regex de uma parte do seletor: classe (`.x`), dado (`[x]`, `[x="y"]`) ou etiqueta (`div`).
 * A parte que descreve a etiqueta sempre vem presa ao nome dela, senão `[^>]*` recua
 * dentro da etiqueta e o `class=`/`data-` de uma etiqueta anterior casa no lugar errado
 * (`<div class="p"><span class="price">`: o seletor `.price` não pode casar no `<div`).
 */
function regexDe(parte: string, comAbertura: boolean): RegExp | null {
  const classe = parte.match(/^\.([\w-]+)$/);
  const dado = parte.match(/^\[([\w-]+)(?:=["']?([^"'\]]*)["']?)?\]$/);
  const etiqueta = parte.match(/^([a-z][a-z0-9]*)$/i);
  const nome = comAbertura ? '(<[a-z][a-z0-9]*)\\b' : '<[a-z][a-z0-9]*\\b';
  let condicao: string | null = null;
  if (classe) condicao = `\\bclass\\s*=\\s*["'][^"']*\\b${classe[1]}\\b[^"']*["']`;
  else if (dado) {
    const valor = dado[2] === undefined
      ? `=["']?[^"'>\\s]*`
      : `=["']?${dado[2].replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}["']?`;
    condicao = `\\b${dado[1]}${valor}`;
  } else if (etiqueta) {
    return new RegExp(comAbertura ? `<(${etiqueta[1]})\\b[^>]*>` : `<${etiqueta[1]}\\b`, 'gi');
  }
  if (condicao === null) return null;
  // etiqueta + condição presa ao nome, com o resto da etiqueta livre até o `>`
  const prefixo = comAbertura ? "(<[a-z][a-z0-9]*)\\b" : "<[a-z][a-z0-9]*\\b";
  return new RegExp(prefixo + "[^>]*?" + condicao + "[^>]*>", "gis");
}

/** Trechos (a etiqueta de abertura inteira) que casam com o seletor. */
function trechosCom(html: string, seletor: string): string[] {
  const saida: string[] = [];
  for (const alvo of seletor.split(',').map((s) => s.trim()).filter((s) => s.length > 0)) {
    const re = regexDe(alvo, true);
    if (!re) continue;
    for (const m of html.matchAll(re)) if (m[0]) saida.push(m[0]);
  }
  return saida;
}
/**
 * Corpo de uma etiqueta: da abertura até o `</nome>` que fecha esta mesma etiqueta.
 *
 * A contagem de aninhadas é feita por varredura de marcas em ordem (`<nome` seguido
 * de `\s`, `/` ou `>`, e `</nome>`), nunca por `lastIndex` com `g` — a última marca
 * falha deixa o `lastIndex` em zero e a contagem reinicia sozinha.
 */
function corpoDaTag(html: string, inicio: number, nome: string): string {
  const alvo = nome.toLowerCase();
  const corte = html.indexOf('>', inicio);
  if (corte < 0) return html.slice(inicio);
  if (VAZIAS.has(alvo)) return html.slice(inicio, corte + 1);
  const marcas = new RegExp(`<(?<fecha>/)?(?<nome>[a-z][a-z0-9]*)`, 'gi');
  let nivel = 0;
  for (const m of html.slice(corte + 1).matchAll(marcas)) {
    if (m.groups?.nome?.toLowerCase() !== alvo) continue;
    const fecha = m.groups?.fecha === '/';
    if (!fecha) nivel++;
    else nivel--;
    if (nivel <= 0) {
      const fim = html.indexOf('>', corte + 1 + (m.index ?? 0));
      return html.slice(inicio, fim < 0 ? html.length : fim + 1);
    }
  }
  return html.slice(inicio);
}
/** Todos os blocos de item de um seletor, com o HTML completo de cada item. */
export function blocosDeItem(html: string, seletor: string): string[] {
  const saida: string[] = [];
  const alvo = seletor.split(',').map((s) => s.trim()).filter((s) => s.length > 0)[0];
  if (!alvo) return saida;
  const re = regexDe(alvo, true);
  if (!re) return saida;
  let consumido = 0;
  for (const m of html.matchAll(re)) {
    if (m.index === undefined || m.index < consumido) continue; // já está dentro do bloco anterior
    const nome = (m[0].match(/^<([a-z][a-z0-9]*)/i)?.[1] ?? 'div').toLowerCase();
    const bloco = corpoDaTag(html, m.index, nome);
    consumido = m.index + bloco.length;
    saida.push(bloco);
  }
  return saida;
}

/**
 * Primeiro valor de um sub-seletor dentro de um item: o texto, ou o atributo pedido.
 * A posição vem do próprio casamento: `indexOf` acha a mesma marca antes, dentro de
 * outra etiqueta, e aí o corpo lido seria de outra coisa.
 */
export function primeiro(bloco: string, seletor: string | undefined, attr?: string): string | null {
  if (!seletor) return null;
  const pos = posicaoDe(bloco, seletor);
  if (!pos) return null;
  if (attr) {
    const valor = atributo(bloco.slice(pos.inicio), attr);
    return valor === null ? null : valor.trim();
  }
  let saida = corpoDaTag(bloco, pos.inicio, pos.nome);
  if (saida.startsWith(pos.abertura)) saida = saida.slice(pos.abertura.length);
  const limpo = texto(saida);
  return limpo.length > 0 ? limpo : null;
}

/** Todos os textos de um sub-seletor: os selos aparecem como lista, sem repetir. */
function todos(bloco: string, seletor: string | undefined): string[] {
  if (!seletor) return [];
  const saida: string[] = [];
  for (const alvo of seletor.split(',').map((s) => s.trim()).filter((s) => s.length > 0)) {
    const re = regexDe(alvo, true);
    if (!re) continue;
    for (const m of bloco.matchAll(re)) {
      if (m.index === undefined || !m[0]) continue;
      const nome = (m[0].match(/^<([a-z][a-z0-9]*)/i)?.[1] ?? 'span').toLowerCase();
      const limpo = texto(corpoDaTag(bloco, m.index, nome).replace(m[0], ''));
      if (limpo.length > 0 && !saida.includes(limpo)) saida.push(limpo);
    }
  }
  return saida;
}

/** Onde o primeiro casamento do seletor começa, com o nome da etiqueta e a abertura. */
function posicaoDe(bloco: string, seletor: string): { inicio: number; nome: string; abertura: string } | null {
  for (const alvo of seletor.split(',').map((s) => s.trim()).filter((s) => s.length > 0)) {
    const re = regexDe(alvo, true);
    if (!re) continue;
    for (const m of bloco.matchAll(re)) {
      if (m.index === undefined || !m[0]) continue;
      const nome = (m[0].match(/^<([a-z][a-z0-9]*)/i)?.[1] ?? 'div').toLowerCase();
      return { inicio: m.index, nome, abertura: m[0] };
    }
  }
  return null;
}
/** Moeda declarada no preço (`US$`, `CNY`, `R$`); `null` quando o site não diz. */
export function moedaDoPreco(preco: string | null): string | null {
  if (!preco) return null;
  const u = preco.match(/\b(CNY|RMB|USD|US\$|EUR|BRL|R\$|JPY)\b/i);
  if (!u) return null;
  const m = u[1].toUpperCase();
  if (m === 'RMB') return 'CNY';
  if (m === 'US$') return 'USD';
  if (m === 'R$') return 'BRL';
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
  const ler = (k: string): string | undefined => (typeof s[k] === 'string' && s[k] !== '' ? s[k] as string : undefined);
  return {
    lista: ler('lista'),
    item: ler('item') ?? ler('lista'),
    nome: ler('nome'),
    url_perfil: ler('url_perfil'),
    preco: ler('preco'),
    moq: ler('moq'),
    cidade: ler('cidade'),
    selos: ler('selos'),
    bloqueio: ler('bloqueio'),
  };
}

/** Aplica os seletores do catálogo e devolve os itens, sem deduzir campo vazio. */
export function extrairItens(html: string, seletores: Seletores | Record<string, unknown>): ItemLido[] {
  const s: Seletores = 'item' in seletores || 'lista' in seletores
    ? seletores as Seletores
    : seletoresDe({ seletores: seletores as Record<string, unknown> } as CatalogoLeitura);
  const base = s.lista ?? s.item;
  if (!base) return [];
  const itens: ItemLido[] = [];
  for (const bloco of blocosDeItem(html, base)) {
    const nome = primeiro(bloco, s.nome);
    const url = primeiro(bloco, s.url_perfil, 'href');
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
  const linhas = txt.split(/\r?\n/).map((l) => l.replace(/#.*$/, '').trim()).filter((l) => l !== '');
  const grupos: { agentes: string[]; regras: { tipo: 'allow' | 'disallow'; caminho: string }[]; delay: number }[] = [];
  let atual: { agentes: string[]; regras: { tipo: 'allow' | 'disallow'; caminho: string }[]; delay: number } | null =
    null;
  let ultimoFoiAgente = false;
  for (const linha of linhas) {
    const [campoBruto, ...resto] = linha.split(':');
    const campo = campoBruto.trim().toLowerCase();
    const valor = resto.join(':').trim();
    if (campo === 'user-agent') {
      if (!atual || !ultimoFoiAgente) {
        atual = { agentes: [], regras: [], delay: 0 };
        grupos.push(atual);
      }
      atual.agentes.push(valor.toLowerCase());
      ultimoFoiAgente = true;
      continue;
    }
    if (!atual) continue;
    ultimoFoiAgente = false;
    if (campo === 'disallow' && valor !== '') atual.regras.push({ tipo: 'disallow', caminho: valor });
    if (campo === 'allow' && valor !== '') atual.regras.push({ tipo: 'allow', caminho: valor });
    if (campo === 'crawl-delay') {
      const segundos = Number(valor);
      if (Number.isFinite(segundos) && segundos >= 0) atual.delay = Math.min(segundos * 1000, ESPERA_MAXIMA_MS);
    }
  }
  const meus = grupos.filter((g) => g.agentes.some((a) => a === '*' || a === 'promobot'));
  const regras = meus.flatMap((g) => g.regras);
  const delay = meus.reduce((max, g) => Math.max(max, g.delay), 0);
  // `Allow` mais longo vence `Disallow` mais longo; o sinal `!` guarda o tipo.
  const caminhos = regras.filter((r) => r.tipo === "disallow").map((r) => r.caminho);
  const permitidos = regras.filter((r) => r.tipo === "allow").map((r) => `!${r.caminho}`);
  return { vedados: [...caminhos, ...permitidos], crawlDelayMs: delay };
}

/** `robots.txt` veda este endereço? `Allow` mais longo ganha de `Disallow` mais longo. */
export function robotsVeda(vedados: string[], caminho: string): boolean {
  let melhor: { tamanho: number; permite: boolean } | null = null;
  for (const regra of vedados) {
    const limpo = regra.replace(/[*$]/g, '');
    if (limpo === '' || !caminho.startsWith(limpo)) continue;
    // `Allow` entra como caminho negativo: só o mais longo decide.
    const permite = regra.startsWith('!');
    const tamanho = limpo.length;
    if (!melhor || tamanho > melhor.tamanho) melhor = { tamanho, permite };
  }
  return melhor === null ? false : !melhor.permite;
}

/**
 * Devolve as regras do domínio, do cache quando lido nas últimas 24 horas.
 * Falha de rede em `robots.txt` não veda nada: a busca segue e fica registrada.
 */
export async function lerRobots(
  url: string,
  cfg: ConfiguracaoLeitura = {},
): Promise<ResultadoRobots> {
  const agora = cfg.agora ?? (() => Date.now());
  const buscar = cfg.buscar ?? ((u: string, init: RequestInit) => fetch(u, init));
  const cache = cfg.cacheRobots ?? CACHE_ROBOTS;
  const u = enderecoSeguro(url);
  const urlRobots = `${u.protocol}//${u.host}/robots.txt`;
  const guardado = cache.get(u.host);
  if (guardado && agora() - guardado.lidoEmMs < ROBOTS_VALIDADE_MS) return guardado;
  const resultado: ResultadoRobots = { vedados: [], crawlDelayMs: 0, lidoEmMs: agora(), urlRobots };
  try {
    const resposta = await buscar(urlRobots, { method: 'GET', headers: CABECALHOS_PADRAO, redirect: 'follow' });
    if (resposta.status === 200) {
      const lido = interpretarRobots(await resposta.text());
      resultado.vedados = lido.vedados;
      resultado.crawlDelayMs = lido.crawlDelayMs;
    }
    // 404, 403 e 5xx: sem `robots.txt` legível, nada é vedado.
  } catch {
    // rede fora: segue sem vedação, como a web pública manda
  }
  cache.set(u.host, resultado);
  return resultado;
}

/** Cache de `robots.txt` compartilhado pela execução da borda (um pôr domínio). */
export const CACHE_ROBOTS = new Map<string, ResultadoRobots>();

/** Última requisição por domínio: o `intervalo_ms` conta a partir dela. */
const ULTIMA_REQUISICAO = new Map<string, number>();

/** Zera o cache entre testes e entre buscas quando o processo é reaproveitado. */
export function limparCaches(): void {
  CACHE_ROBOTS.clear();
  ULTIMA_REQUISICAO.clear();
}

const dormirPadrao = (ms: number): Promise<void> => new Promise((r) => setTimeout(r, ms));

// ---------------------------------------------------------------------------
// Leitura da página

const SINAL_DE_BLOQUEIO =
  /captcha|are you a robot|unusual traffic|verify (?:that )?you are (?:a )?human|access denied|请完成验证|滑动验证|人机验证|访问受限/i;

/** A resposta é bloqueio, não conteúdo? 403, 429, 503 de desafio e captcha no corpo. */
export function bloqueioDaResposta(status: number, corpo: string): BloqueioDoSite | LimiteDoSite | null {
  if (status === 429) return new LimiteDoSite('resposta_429', 429);
  if (status === 403) return new BloqueioDoSite('resposta_403', 403);
  if (status === 503 && /challenge|checkpoint|captcha/i.test(corpo)) return new BloqueioDoSite('desafio_503', 503);
  if (SINAL_DE_BLOQUEIO.test(corpo.slice(0, 20_000))) return new BloqueioDoSite('sinal_de_verificacao', status);
  return null;
}

export interface OpcoesLeitura {
  /** Seletor de bloqueio vindo do catálogo; some com o `SINAL_DE_BLOQUEIO`. */
  seletorBloqueio?: string;
  /** Página da busca, para o teste provar que uma página de lista não é captcha. */
  exigirItens?: boolean;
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
  if (doCatalogo.cabecalho && typeof doCatalogo.cabecalho === 'object') {
    for (const [k, v] of Object.entries(doCatalogo.cabecalho as Record<string, unknown>)) {
      if (typeof v !== 'string' || k.toLowerCase() === 'cookie' || k.toLowerCase() === 'authorization') continue;
      cabecalhos[k.toLowerCase()] = v;
    }
  }

  const controle = new AbortController();
  const timer = setTimeout(() => controle.abort(), LIMITE_MS);
  let resposta: Response;
  try {
    resposta = await buscar(url, {
      method: 'GET',
      headers: cabecalhos,
      redirect: 'follow',
      signal: controle.signal,
    });
  } catch (e) {
    clearTimeout(timer);
    if (e instanceof LimiteDoSite || e instanceof BloqueioDoSite) throw e;
    throw new FalhaDeLeitura('falha_de_rede');
  } finally {
    clearTimeout(timer);
  }

  const final = resposta.url || url;
  if (resposta.redirected && !mesmoSite(url, final)) throw new ForaDoPadrao('redirecionou_para_outro_dominio');

  const bruto = await resposta.text();
  if (bruto.length > LIMITE_BYTES) throw new ForaDoPadrao('pagina_acima_de_3mb');

  const bloqueio = bloqueioDaResposta(resposta.status, bruto);
  if (bloqueio) throw bloqueio;
  if (resposta.status >= 400) throw new FalhaDeLeitura(`resposta_${resposta.status}`, resposta.status);

  if (opcoes.seletorBloqueio && trechosCom(bruto, opcoes.seletorBloqueio).length > 0) {
    throw new BloqueioDoSite('seletor_de_bloqueio', resposta.status);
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
    throw new ForaDoPadrao(`sem_itens_no_seletor_${seletores.lista ?? 'ausente'}`);
  }
  return { url: urlBusca, httpStatus: 200, duracaoMs, itens, situacao: 'ok', detalhe: null };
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
  if (typeof (catalogo as { url_busca_padrao?: unknown }).url_busca_padrao === 'string') {
    const molde = (catalogo as unknown as { url_busca_padrao: string }).url_busca_padrao;
    return molde.replaceAll('{termo}', t).replaceAll('{pagina}', String(pagina)).replaceAll('{filtros}', f);
  }
  const u = new URL(catalogo.url_base);
  u.searchParams.set('q', termo.trim());
  if (pagina > 1) u.searchParams.set('page', String(pagina));
  return u.toString();
}