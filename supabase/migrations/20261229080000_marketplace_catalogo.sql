-- E267 — Catálogo de leitura das plataformas chinesas de venda.
-- Contrato: plano/contrato/dados_05_sourcing.md (domínio plataforma_fornecedor,
-- tabelas busca_plataforma, busca_plataforma_passo e marketplace_catalogo).
--
-- Divergências registradas no PROGRESSO.md:
--   D-18 — o domínio nasce aqui com os treze valores do contrato, porque a E030
--          (que o plano aponta como origem) ainda não rodou. Os nomes alibaba,
--          made_in_china, global_sources e c1688 já são os do plano, então a E030
--          encontra o valor e não o renomeia.
--   D-19 — marketplace_catalogo e busca_plataforma não têm tenant_id: são
--          configuração e registro de leitura do grupo inteiro, e a leitura da
--          plataforma é a mesma para qualquer empresa. O contrato não lista as
--          três colunas de empresa.
--   D-20 — busca_plataforma.lista_id e execucao_id ficam sem chave estrangeira
--          porque lista_sourcing (E080) e fonte_execucao (E221) ainda não existem;
--          a chave entra na E080, com nota.
--   D-21 — busca_plataforma é criada com id bigint identity: é a única tabela do
--          Comex com id numérico, e por um motivo: o código visível (BSP-000123)
--          sai do próprio id no gatilho, sem depender de função de código que só
--          chega na E094. A chave estrangeira de busca_plataforma_passo continua.
-- 1. Domínio plataforma_fornecedor com os treze valores do contrato.
do $dominio$
declare
  v_tipo oid := to_regtype('public.plataforma_fornecedor');
begin
  if v_tipo is null then
    create type public.plataforma_fornecedor as enum (
      'alibaba', 'made_in_china', 'global_sources', 'dhgate', 'hktdc',
      'sourcing_hktdc', 'c1688', 'chinagoods', 'indiamart', 'tradeindia',
      'site_proprio', 'linkedin', 'outro'
    );
    return;
  end if;
end
$dominio$;

-- Se o tipo já existir (E030 rodou antes), acrescenta só o que faltar.
do $dominio$
declare
  v_valor text;
begin
  foreach v_valor in array array['alibaba', 'made_in_china', 'global_sources', 'dhgate', 'hktdc',
                                 'sourcing_hktdc', 'c1688', 'chinagoods', 'indiamart', 'tradeindia',
                                 'site_proprio', 'linkedin', 'outro'] loop
    if not exists (
      select 1 from pg_enum e where e.enumtypid = 'public.plataforma_fornecedor'::regtype
        and e.enumlabel = v_valor
    ) then
      execute format('alter type public.plataforma_fornecedor add value %L', v_valor);
    end if;
  end loop;
end
$dominio$;

comment on type public.plataforma_fornecedor is
  'Plataforma em que o fornecedor aparece. hktdc e sourcing_hktdc são duas portas do conselho de Hong Kong.';

-- 2. marketplace_catalogo: como cada site se lê, em dado e não em código.
create table if not exists public.marketplace_catalogo (
  id uuid not null default gen_random_uuid() primary key,
  plataforma public.plataforma_fornecedor not null unique,
  nome text not null,
  pais text not null default 'CN',
  url_base text not null,
  idiomas text[] not null default array['en'],
  url_busca_padrao text,
  parametros jsonb not null default '{}'::jsonb,
  seletores jsonb not null default '{}'::jsonb,
  paginas_por_busca smallint not null default 5,
  intervalo_ms integer not null default 3000,
  respeita_robots boolean not null default true,
  termos_uso_md text,
  modo text not null default 'manual',
  api_url text,
  api_variavel_segredo text,
  liberado_por_id uuid,
  liberado_em timestamptz,
  nota_liberacao_md text,
  conferido_em date,
  conferido_estado text default 'nao_verificado',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint marketplace_catalogo_modo_check
    check (modo in ('manual', 'leitura_publica', 'api_parceiro', 'nao_liberado')),
  constraint marketplace_catalogo_conferido_estado_check
    check (conferido_estado in ('ok', 'seletor_quebrado', 'bloqueio', 'nao_verificado')),
  constraint marketplace_catalogo_url_busca_termo_check
    check (url_busca_padrao is null or url_busca_padrao like '%{termo}%'),
  constraint marketplace_catalogo_paginas_check
    check (paginas_por_busca between 1 and 20),
  constraint marketplace_catalogo_intervalo_check
    check (intervalo_ms between 1000 and 60000),
  constraint marketplace_catalogo_liberacao_check
    check (modo = 'manual' or (liberado_por_id is not null and liberado_em is not null
                               and btrim(coalesce(nota_liberacao_md, '')) <> '')),
  constraint marketplace_catalogo_api_check
    check (modo <> 'api_parceiro' or (api_url is not null and api_variavel_segredo is not null))
);

comment on table public.marketplace_catalogo is
  'Catálogo de leitura de cada plataforma: endereço, seletores, ritmo e até onde ela está liberada. É configuração, não código.';
comment on column public.marketplace_catalogo.plataforma is 'Plataforma do catálogo; uma linha por plataforma.';
comment on column public.marketplace_catalogo.nome is 'Nome mostrado na tela.';
comment on column public.marketplace_catalogo.pais is 'País de origem da plataforma.';
comment on column public.marketplace_catalogo.url_base is 'Endereço raiz do site.';
comment on column public.marketplace_catalogo.idiomas is 'Idiomas em que a plataforma é lida.';
comment on column public.marketplace_catalogo.url_busca_padrao is
  'Molde do endereço de busca, com {termo}, {pagina} e {filtros}.';
comment on column public.marketplace_catalogo.parametros is
  'Parâmetros fixos por plataforma: categoria, auditoria, ordenação, itens por página.';
comment on column public.marketplace_catalogo.seletores is
  'Seletores de leitura da página: lista, item, nome, url_perfil, preco, moq. Quebrou o site, conserta em dado.';
comment on column public.marketplace_catalogo.paginas_por_busca is
  'Teto de páginas por busca: a leitura tem que parecer comprador, não varredura.';
comment on column public.marketplace_catalogo.intervalo_ms is 'Espera entre requisições, em milissegundos.';
comment on column public.marketplace_catalogo.respeita_robots is
  'Sempre verdadeiro; só migração com nota desliga, e nenhuma tela pode.';
comment on column public.marketplace_catalogo.termos_uso_md is 'O que os termos da plataforma permitem ler.';
comment on column public.marketplace_catalogo.modo is
  'manual (só endereço para abrir), leitura_publica, api_parceiro ou nao_liberado.';
comment on column public.marketplace_catalogo.api_url is 'Endereço da API de parceiro, quando existir e o dono liberar.';
comment on column public.marketplace_catalogo.api_variavel_segredo is
  'Nome da variável que guarda a chave da API; o valor nunca fica no banco.';
comment on column public.marketplace_catalogo.liberado_por_id is 'Quem liberou o modo, decisão registrada.';
comment on column public.marketplace_catalogo.liberado_em is 'Quando o modo foi liberado.';
comment on column public.marketplace_catalogo.nota_liberacao_md is 'Motivo e base da liberação.';
comment on column public.marketplace_catalogo.conferido_em is 'Último teste de leitura da página.';
comment on column public.marketplace_catalogo.conferido_estado is
  'ok, seletor_quebrado, bloqueio ou nao_verificado.';

-- 3. busca_plataforma: o que já buscamos, quando, onde e o que achamos.
create table if not exists public.busca_plataforma (
  id bigint generated by default as identity primary key,
  codigo text unique,
  plataforma public.plataforma_fornecedor not null,
  termo text not null,
  termo_normalizado text not null,
  filtros jsonb not null default '{}'::jsonb,
  url_busca text,
  estado text not null default 'enfileirada',
  execucao_id uuid,
  buscado_por_id uuid,
  lista_id uuid,
  itens_encontrados integer not null default 0,
  itens_lidos integer not null default 0,
  duracao_ms integer,
  motivo_falha_md text,
  termos_uso_md text,
  executada_em timestamptz not null default now(),
  concluida_em timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid default auth.uid(),
  updated_by uuid,
  constraint busca_plataforma_estado_check
    check (estado in ('enfileirada', 'buscando', 'lendo', 'concluida', 'concluida_com_avisos',
                      'falhou', 'bloqueada_por_termos', 'cancelada')),
  constraint busca_plataforma_termo_check check (btrim(termo) <> ''),
  constraint busca_plataforma_normalizado_check check (btrim(termo_normalizado) <> '')
);

comment on table public.busca_plataforma is
  'Cada busca de fornecedor feita pelo sistema em uma plataforma, com o resultado de cada passo.';
comment on column public.busca_plataforma.codigo is 'Código visível da busca.';
comment on column public.busca_plataforma.plataforma is 'Onde a busca foi feita.';
comment on column public.busca_plataforma.termo is 'O termo como foi digitado.';
comment on column public.busca_plataforma.termo_normalizado is
  'Sem acento e minúsculo, gerado por gatilho; é a chave para reaproveitar a busca do mesmo termo.';
comment on column public.busca_plataforma.filtros is 'Categoria, auditoria, faixa de preço, pedido mínimo.';
comment on column public.busca_plataforma.url_busca is 'Endereço aberto para a pessoa completar o que não foi possível ler.';
comment on column public.busca_plataforma.estado is 'Andamento da busca.';
comment on column public.busca_plataforma.lista_id is
  'Lista de candidatos gerada por esta busca (chave entra na E080).';
comment on column public.busca_plataforma.itens_encontrados is 'Itens que a página mostrou.';
comment on column public.busca_plataforma.itens_lidos is 'Itens que a leitura conseguiu guardar.';
comment on column public.busca_plataforma.motivo_falha_md is 'Por que a busca terminou sem resultado.';
comment on column public.busca_plataforma.termos_uso_md is 'O que os termos da plataforma permitiam na data.';

create index if not exists busca_plataforma_plataforma_termo_idx
  on public.busca_plataforma (plataforma, termo_normalizado);
create index if not exists busca_plataforma_executada_em_idx
  on public.busca_plataforma (executada_em desc);

-- 4. busca_plataforma_passo: "não achou" é diferente de "não conseguiu ler".
create table if not exists public.busca_plataforma_passo (
  id uuid not null default gen_random_uuid() primary key,
  busca_id bigint not null references public.busca_plataforma(id) on delete cascade,
  ordem smallint not null,
  etapa text not null,
  url text,
  situacao text not null default 'ok',
  http_status smallint,
  itens_vistos integer not null default 0,
  duracao_ms integer,
  detalhe_md text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint busca_plataforma_passo_etapa_check
    check (etapa in ('abrir', 'buscar', 'listar', 'paginar', 'ler_perfil', 'encerrar')),
  constraint busca_plataforma_passo_situacao_check
    check (situacao in ('ok', 'nao_encontrado', 'bloqueio_do_site', 'fora_do_padrao', 'erro')),
  constraint busca_plataforma_passo_ordem_check check (ordem > 0),
  constraint busca_plataforma_passo_unica unique (busca_id, ordem)
);

comment on table public.busca_plataforma_passo is
  'Um passo da busca: abrir a página, ler a lista, abrir o perfil; guarda o que deu errado em cada um.';
comment on column public.busca_plataforma_passo.etapa is 'abrir, buscar, listar, paginar, ler_perfil ou encerrar.';
comment on column public.busca_plataforma_passo.situacao is
  'ok, nao_encontrado, bloqueio_do_site, fora_do_padrao ou erro.';
comment on column public.busca_plataforma_passo.detalhe_md is
  'O que a leitura viu: seletor quebrado, captcha, página vazia.';

create index if not exists busca_plataforma_passo_busca_ordem_idx
  on public.busca_plataforma_passo (busca_id, ordem);

-- 5. Normalização do termo e código da busca.
create or replace function public.comex_normalizar_termo_busca(p_termo text)
returns text
language sql
immutable
set search_path = public, pg_temp
as $$
  select btrim(regexp_replace(
           lower(extensions.unaccent(coalesce(p_termo, ''))),
           '\s+', ' ', 'g'));
$$;

comment on function public.comex_normalizar_termo_busca(text) is
  'Tira acento e maiúscula do termo de busca, e reduz espaço repetido a um.';

revoke all on function public.comex_normalizar_termo_busca(text) from public, anon;
grant execute on function public.comex_normalizar_termo_busca(text) to authenticated, service_role;

create or replace function public.busca_plataforma_antes_gravar()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  -- O termo normalizado é sempre derivado do termo digitado: o cliente não
  -- decide, e acento ou maiúscula enviada à mão não fica gravada.
  new.termo_normalizado := public.comex_normalizar_termo_busca(new.termo);

  -- O código visível sai do id: é uma regra de dado, não um efeito colateral
  -- do default, que roda antes do gatilho.
  new.codigo := 'BSP-' || lpad(new.id::text, 6, '0');

  return new;
end;
$$;

comment on function public.busca_plataforma_antes_gravar() is
  'Gatilho de before insert/update: normaliza o termo e gera o código da busca.';

revoke all on function public.busca_plataforma_antes_gravar() from public, anon, authenticated;

drop trigger if exists busca_plataforma_antes_gravar on public.busca_plataforma;
create trigger busca_plataforma_antes_gravar
  before insert or update on public.busca_plataforma
  for each row execute function public.busca_plataforma_antes_gravar();

drop trigger if exists busca_plataforma_marcar_atualizacao on public.busca_plataforma;
create trigger busca_plataforma_marcar_atualizacao
  before update on public.busca_plataforma
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists busca_plataforma_passo_marcar_atualizacao on public.busca_plataforma_passo;
create trigger busca_plataforma_passo_marcar_atualizacao
  before update on public.busca_plataforma_passo
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists marketplace_catalogo_marcar_atualizacao on public.marketplace_catalogo;
create trigger marketplace_catalogo_marcar_atualizacao
  before update on public.marketplace_catalogo
  for each row execute function public.comex_marcar_atualizacao();

-- 6. RLS: o grupo G07 lê; quem escreve é a função de borda, com service_role.
alter table public.marketplace_catalogo enable row level security;
alter table public.busca_plataforma enable row level security;
alter table public.busca_plataforma_passo enable row level security;

drop policy if exists marketplace_catalogo_g07_le on public.marketplace_catalogo;
create policy marketplace_catalogo_g07_le
on public.marketplace_catalogo for select to authenticated
using (
  public.comex_papel_em(
    array['buyer', 'coordinator', 'admin', 'diretor', 'assistente']::public.app_role[]
  )
);

drop policy if exists busca_plataforma_g07_le on public.busca_plataforma;
create policy busca_plataforma_g07_le
on public.busca_plataforma for select to authenticated
using (
  public.comex_papel_em(
    array['buyer', 'coordinator', 'admin', 'diretor', 'assistente']::public.app_role[]
  )
);

drop policy if exists busca_plataforma_passo_g07_le on public.busca_plataforma_passo;
create policy busca_plataforma_passo_g07_le
on public.busca_plataforma_passo for select to authenticated
using (
  exists (select 1 from public.busca_plataforma b where b.id = busca_id)
);

-- 7. Grants: anon não chega; authenticated só lê; a escrita é do service_role.
revoke all on public.marketplace_catalogo from public, anon, authenticated;
revoke all on public.busca_plataforma from public, anon, authenticated;
revoke all on public.busca_plataforma_passo from public, anon, authenticated;

grant select on public.marketplace_catalogo to authenticated;
grant select on public.busca_plataforma to authenticated;
grant select on public.busca_plataforma_passo to authenticated;

grant all on public.marketplace_catalogo to service_role;
grant all on public.busca_plataforma to service_role;
grant all on public.busca_plataforma_passo to service_role;

-- 8. Prova dentro da migração: o que esta etapa prometeu está de pé.
do $prova$
declare
  v_faltando text;
begin
  select string_agg(v.valor, ', ') into v_faltando
    from unnest(array['dhgate', 'hktdc', 'sourcing_hktdc', 'chinagoods',
                      'alibaba', 'made_in_china', 'global_sources', 'c1688']) as v(valor)
   where not exists (
     select 1 from pg_enum e
      where e.enumtypid = 'public.plataforma_fornecedor'::regtype and e.enumlabel = v.valor);
  if v_faltando is not null then
    raise exception 'E267: faltam valores no dominio plataforma_fornecedor: %', v_faltando;
  end if;

  if exists (select 1 from public.marketplace_catalogo) then
    raise exception 'E267: marketplace_catalogo deveria nascer vazia';
  end if;

  if not (select relrowsecurity from pg_class where oid = 'public.busca_plataforma'::regclass) then
    raise exception 'E267: busca_plataforma sem RLS';
  end if;

  if has_table_privilege('anon', 'public.busca_plataforma', 'SELECT') then
    raise exception 'E267: anon nao pode ler busca_plataforma';
  end if;

  if has_table_privilege('authenticated', 'public.marketplace_catalogo', 'INSERT') then
    raise exception 'E267: authenticated nao pode escrever no catalogo';
  end if;
end
$prova$;