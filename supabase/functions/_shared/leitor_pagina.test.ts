/**
 * Leitor de página pública de marketplace (E268).
 *
 *   deno test supabase/functions/_shared/leitor_pagina.test.ts
 *
 * Nenhuma leitura sai para a internet: `buscar` é trocado por uma função que
 * devolve a fixture. O teste roda sem `--allow-net`.
 */
import { assertEquals, assertRejects, assertStringIncludes } from "jsr:@std/assert@1";
import {
  BloqueioDoSite,
  CACHE_ROBOTS,
  type CatalogoLeitura,
  enderecoDeBusca,
  enderecoSeguro,
  extrairItens,
  ForaDoPadrao,
  interpretarRobots,
  lerBusca,
  lerPagina,
  lerRobots,
  LIMITE_BYTES,
  LimiteDoSite,
  limparCaches,
  moedaDoPreco,
  robotsVeda,
  seletoresDe,
  VedaPeloRobots,
} from "./leitor_pagina.ts";

const FIX = new URL("./fixtures/", import.meta.url);
const ler = (nome: string) => Deno.readTextFile(new URL(nome, FIX));

/** Catálogo como está em `marketplace_catalogo`: seletores em dado, não em código. */
const catalogos: Record<string, CatalogoLeitura> = {
  alibaba: {
    plataforma: "alibaba",
    url_base: "https://www.alibaba.com",
    intervalo_ms: 3000,
    paginas_por_busca: 5,
    respeita_robots: true,
    parametros: { cabecalho: { "accept-language": "en-US,en;q=0.9" } },
    seletores: {
      lista: ".organic-list-card",
      nome: ".organic-gallery-title-text",
      url_perfil: ".organic-gallery-title",
      preco: ".price",
      moq: ".element-offer-minorder",
      cidade: ".card-supplier-location",
      selos: ".card-verified .verified-badge, .card-verified .badge",
    },
  },
  made_in_china: {
    plataforma: "made_in_china",
    url_base: "https://www.made-in-china.com",
    intervalo_ms: 3000,
    paginas_por_busca: 5,
    respeita_robots: true,
    seletores: {
      lista: ".product-item-wrap",
      nome: ".product-name",
      url_perfil: ".product-name",
      preco: ".price-value",
      moq: ".product-moq",
      cidade: ".company-location",
      selos: ".cert",
    },
  },
  c1688: {
    plataforma: "c1688",
    url_base: "https://www.1688.com",
    intervalo_ms: 3000,
    paginas_por_busca: 5,
    respeita_robots: true,
    seletores: {
      lista: ".offer-item",
      nome: ".offer-title",
      url_perfil: ".offer-title",
      preco: ".price",
      moq: ".moq",
      cidade: ".company-city",
      selos: ".tag",
    },
  },
};

/** Resposta falsa: o leitor só vê status, url e corpo. */
function resposta(
  corpo: string,
  opcoes: { status?: number; url?: string; redirected?: boolean } = {},
) {
  return new Response(corpo, {
    status: opcoes.status ?? 200,
    headers: { "content-type": "text/html; charset=utf-8" },
  }) as Response & { url: string; redirected: boolean };
}

/** Envelope para devolver `url` e `redirected`, que o Response real só ganha pela rede. */
function comEndereco(
  corpo: string,
  url: string,
  extra: { status?: number; redirected?: boolean } = {},
) {
  const r = resposta(corpo, extra);
  Object.defineProperty(r, "url", { value: url });
  Object.defineProperty(r, "redirected", { value: extra.redirected ?? false });
  return r;
}

const semEspera = {
  agora: () => Date.UTC(2026, 11, 29, 10, 0, 0),
  dormir: () => Promise.resolve(),
};

Deno.test("as três páginas de busca geram ao menos três itens com nome e endereço", async () => {
  const casos: [string, string][] = [
    ["alibaba", "alibaba_busca.html"],
    ["made_in_china", "made_in_china_busca.html"],
    ["c1688", "1688_busca.html"],
  ];
  for (const [plataforma, arquivo] of casos) {
    const html = await ler(arquivo);
    limparCaches();
    const resultado = await lerBusca(
      `${catalogos[plataforma].url_base}/busca?q=mochila`,
      catalogos[plataforma],
      {
        ...semEspera,
        buscar: () =>
          Promise.resolve(comEndereco(html, "https://exemplo/busca") as unknown as Response),
      },
    );
    assertEquals(resultado.situacao, "ok", plataforma);
    assertEquals(resultado.itens.length, 4, `${plataforma}: quatro itens na lista`);
    for (const item of resultado.itens) {
      assertEquals(item.nome.length > 10, true, `${plataforma}: nome lido`);
      assertEquals(/^https:\/\//.test(item.url_perfil), true, `${plataforma}: endereço do perfil`);
    }
  }
});

Deno.test("o que o site declarou é lido inteiro, e só o que ele declarou", async () => {
  const html = await ler("alibaba_busca.html");
  const [primeiro, segundo] = extrairItens(html, seletoresDe(catalogos.alibaba));
  assertEquals(primeiro.nome, "Waterproof School Backpack Outdoor Travel Laptop Bag");
  assertEquals(primeiro.preco, "US$3.20-4.50");
  assertEquals(primeiro.moeda, "USD");
  assertEquals(primeiro.pedido_minimo, "Min. order: 100 pieces");
  assertEquals(primeiro.cidade, "Fujian, China");
  assertEquals(primeiro.selos, ["Verified Supplier", "On-time delivery"]);
  assertEquals(
    primeiro.url_perfil,
    "https://www.alibaba.com/product-detail/Waterproof-School-Backpack_1600123456789.html",
  );
  assertEquals(segundo.selos, ["Verified Supplier"]);
  const terceiro = extrairItens(html, seletoresDe(catalogos.alibaba))[2];
  assertEquals(terceiro.cidade, "Guangdong, China");
});
Deno.test("sem seletor de lista não sai item nenhum, em vez de sair lixo", () => {
  assertEquals(extrairItens('<div class="x"><a href="/a">Nome</a></div>', {}), []);
  assertEquals(
    extrairItens('<div class="x"></div>', { lista: ".x", nome: ".n", url_perfil: "a" }),
    [],
  );
});

Deno.test("preço em CNY guarda o valor bruto e a moeda, sem converter", async () => {
  const html = await ler("1688_busca.html");
  const itens = extrairItens(html, seletoresDe(catalogos.c1688));
  assertEquals(itens[0].preco, "¥32.50-45.00");
  assertEquals(itens[0].moeda, null); // o site publica ¥ sem dizer a moeda
  assertEquals(itens[0].pedido_minimo, "2件起批");
  assertEquals(itens[0].cidade, "浙江 义乌");
  assertEquals(moedaDoPreco("CNY 18.80"), "CNY");
  assertEquals(moedaDoPreco("RMB 18.80"), "CNY");
  assertEquals(moedaDoPreco("18.80"), null);
});

Deno.test("página com aviso de verificação é bloqueio_do_site e zero itens, sem exceção solta", async () => {
  const html = await ler("bloqueio_captcha.html");
  limparCaches();
  const erro = await assertRejects(
    () =>
      lerBusca("https://www.made-in-china.com/x", catalogos.made_in_china, {
        ...semEspera,
        buscar: () =>
          Promise.resolve(
            comEndereco(html, "https://www.made-in-china.com/x") as unknown as Response,
          ),
      }),
    BloqueioDoSite,
  );
  assertEquals(erro.name, "BloqueioDoSite");
  assertEquals(erro.detalhe, "sinal_de_verificacao");
  assertEquals(erro.message, "bloqueio_do_site");
});

Deno.test("403 também é bloqueio; 429 é LimiteDoSite com espera antes da próxima", async () => {
  limparCaches();
  await assertRejects(
    () =>
      lerPagina("https://www.alibaba.com/busca", catalogos.alibaba, {
        ...semEspera,
        buscar: () =>
          Promise.resolve(
            comEndereco("", "https://www.alibaba.com/busca", {
              status: 403,
            }) as unknown as Response,
          ),
      }),
    BloqueioDoSite,
  );
  limparCaches();
  const erro = await assertRejects(
    () =>
      lerPagina("https://www.alibaba.com/busca", catalogos.alibaba, {
        ...semEspera,
        buscar: () =>
          Promise.resolve(
            comEndereco("", "https://www.alibaba.com/busca", {
              status: 429,
            }) as unknown as Response,
          ),
      }),
    LimiteDoSite,
  );
  assertEquals(erro.status, 429);
  assertEquals(erro.esperarMs >= 30_000, true);
});

Deno.test("robots.txt que veda o endereço de busca impede a requisição", async () => {
  const robots = await ler("robots_busca.txt");
  const pedidos: string[] = [];
  limparCaches();
  const erro = await assertRejects(
    () =>
      lerPagina(
        "https://www.made-in-china.com/product/search?word=mochila",
        catalogos.made_in_china,
        {
          ...semEspera,
          buscar: (url) => {
            pedidos.push(url);
            return Promise.resolve(comEndereco(robots, url) as unknown as Response);
          },
        },
      ),
    VedaPeloRobots,
  );
  assertEquals(erro.url, "https://www.made-in-china.com/product/search?word=mochila");
  assertEquals(pedidos, ["https://www.made-in-china.com/robots.txt"]); // só o robots saiu
});

Deno.test("robots: Allow mais longo vence Disallow mais longo e crawl-delay é lido", async () => {
  const regras = interpretarRobots(await ler("robots_busca.txt"));
  assertEquals(regras.crawlDelayMs, 5000);
  assertEquals(robotsVeda(regras.vedados, "/product/search?word=x"), true);
  assertEquals(robotsVeda(regras.vedados, "/product/search/company/abc"), false); // o Allow só abre o caminho exato
  assertEquals(robotsVeda(regras.vedados, "/product/search/company?page=2"), false);
  assertEquals(robotsVeda(regras.vedados, "/product/search/busca"), false); // /product/search sem barra nao cobre subpasta
  assertEquals(robotsVeda(regras.vedados, "/product/detail/1.html"), false);
  assertEquals(
    robotsVeda(interpretarRobots("User-agent: *\nDisallow: /").vedados, "/qualquer"),
    true,
  );
  assertEquals(interpretarRobots("").vedados, []);
});

Deno.test("robots fica em cache por um dia: a segunda leitura do mesmo domínio não pede de novo", async () => {
  const robots = await ler("robots_busca.txt");
  let relogio = Date.UTC(2026, 11, 29, 10);
  let pedidos = 0;
  CACHE_ROBOTS.clear();
  const cfg = {
    agora: () => relogio,
    buscar: () => {
      pedidos++;
      return Promise.resolve(comEndereco(robots, "https://x/robots.txt") as unknown as Response);
    },
    cacheRobots: CACHE_ROBOTS,
  };
  await lerRobots("https://www.alibaba.com/a", cfg);
  await lerRobots("https://www.alibaba.com/b", cfg);
  assertEquals(pedidos, 1);
  relogio += 24 * 60 * 60 * 1000 + 1;
  await lerRobots("https://www.alibaba.com/c", cfg);
  assertEquals(pedidos, 2);
  limparCaches();
});

Deno.test("espera o intervalo entre requisições: a segunda página não sai antes da hora", async () => {
  const html = await ler("alibaba_busca.html");
  let relogio = 0;
  const esperas: number[] = [];
  limparCaches();
  const cfg = {
    agora: () => relogio,
    dormir: (ms: number) => {
      esperas.push(ms);
      relogio += ms;
      return Promise.resolve();
    },
    buscar: () =>
      Promise.resolve(comEndereco(html, "https://www.alibaba.com/b") as unknown as Response),
  };
  await lerPagina("https://www.alibaba.com/buscar?p=1", catalogos.alibaba, cfg);
  assertEquals(esperas.length, 0); // primeira requisição do domínio não espera
  await lerPagina("https://www.alibaba.com/buscar?p=2", catalogos.alibaba, cfg);
  assertEquals(esperas.length, 1);
  assertEquals(esperas[0], 3000);
  limparCaches();
});

Deno.test("crawl-delay do robots manda quando é maior que o intervalo do catálogo", async () => {
  const robots = await ler("robots_busca.txt");
  const html = await ler("alibaba_busca.html");
  let relogio = 0;
  const esperas: number[] = [];
  limparCaches();
  CACHE_ROBOTS.set("www.alibaba.com", {
    vedados: interpretarRobots(robots).vedados,
    crawlDelayMs: 5000,
    lidoEmMs: 0,
    urlRobots: "https://www.alibaba.com/robots.txt",
  });
  const cfg = {
    agora: () => relogio,
    dormir: (ms: number) => {
      esperas.push(ms);
      relogio += ms;
      return Promise.resolve();
    },
    buscar: () =>
      Promise.resolve(comEndereco(html, "https://www.alibaba.com/b") as unknown as Response),
  };
  await lerPagina("https://www.alibaba.com/item/1", catalogos.alibaba, cfg);
  assertEquals(esperas, []); // primeira leitura do domínio não espera
  const marca = relogio;
  await lerPagina("https://www.alibaba.com/item/2", catalogos.alibaba, cfg);
  // A segunda espera os 5 s do robots, que são maiores que os 3 s do catálogo.
  assertEquals(esperas, [5000]);
  assertEquals(relogio - marca, 5000);
  limparCaches();
});

Deno.test("redirecionamento para outro domínio não é seguido", async () => {
  limparCaches();
  await assertRejects(
    () =>
      lerPagina("https://www.alibaba.com/busca", catalogos.alibaba, {
        ...semEspera,
        buscar: () =>
          Promise.resolve(
            comEndereco("<html></html>", "https://outro-site.example/x", {
              redirected: true,
            }) as unknown as Response,
          ),
      }),
    ForaDoPadrao,
  );
});

Deno.test("corpo acima de 3 MB é recusado, e nenhum cookie entra na requisição", async () => {
  limparCaches();
  const grande = "x".repeat(LIMITE_BYTES + 1);
  await assertRejects(
    () =>
      lerPagina("https://www.alibaba.com/busca", catalogos.alibaba, {
        ...semEspera,
        buscar: () =>
          Promise.resolve(
            comEndereco(grande, "https://www.alibaba.com/busca") as unknown as Response,
          ),
      }),
    ForaDoPadrao,
  );
  limparCaches();
  let vistos: Headers | null = null;
  await lerPagina("https://www.alibaba.com/busca", {
    ...catalogos.alibaba,
    parametros: {
      cabecalho: { "x-teste": "ok", "cookie": "sessao=minha", "authorization": "Bearer x" },
    },
  }, {
    ...semEspera,
    buscar: (_u, init) => {
      vistos = new Headers(init.headers as Record<string, string>);
      return Promise.resolve(
        comEndereco("<html></html>", "https://www.alibaba.com/busca") as unknown as Response,
      );
    },
  });
  const cabec = vistos as unknown as Headers;
  assertEquals(cabec.get("x-teste"), "ok");
  assertEquals(cabec.get("cookie"), null);
  assertEquals(cabec.get("authorization"), null);
  assertEquals(cabec.get("accept-language"), "en-US,en;q=0.9,zh-CN;q=0.8,pt-BR;q=0.7"); // o catálogo não troca o que o leitor manda
});

Deno.test('página que chega sem os itens é fora_do_padrao, não "não achei"', async () => {
  limparCaches();
  const erro = await assertRejects(
    () =>
      lerBusca("https://www.1688.com/s?q=mochila", catalogos.c1688, {
        ...semEspera,
        buscar: () =>
          Promise.resolve(
            comEndereco(
              '<html><body><div id="app"></div></body></html>',
              "https://www.1688.com/s?q=mochila",
            ) as unknown as Response,
          ),
      }),
    ForaDoPadrao,
  );
  assertStringIncludes(erro.detalhe, "sem_itens");
});

Deno.test("endereço de busca: molde do catálogo e termo codificado", () => {
  const comMolde = {
    ...catalogos.alibaba,
    url_busca_padrao:
      "https://www.alibaba.com/trade/search?SearchText={termo}&page={pagina}&cat={filtros}",
  } as CatalogoLeitura;
  assertEquals(
    enderecoDeBusca(comMolde, "Mochila Escolar", 2, { cat: "1503" }),
    "https://www.alibaba.com/trade/search?SearchText=Mochila%20Escolar&page=2&cat=cat%3D1503",
  );
  assertEquals(enderecoDeBusca(catalogos.alibaba, "mochila"), "https://www.alibaba.com/?q=mochila");
  assertEquals(
    enderecoDeBusca(catalogos.alibaba, "mochila", 3),
    "https://www.alibaba.com/?q=mochila&page=3",
  );
});

Deno.test("só http e https entram; file e endereço quebrado ficam de fora", () => {
  assertEquals(enderecoSeguro("https://www.alibaba.com/x").host, "www.alibaba.com");
  let falhou = 0;
  for (const ruim of ["file:///etc/passwd", "ftp://x/y", "nao-e-endereco"]) {
    try {
      enderecoSeguro(ruim);
    } catch {
      falhou++;
    }
  }
  assertEquals(falhou, 3);
});
