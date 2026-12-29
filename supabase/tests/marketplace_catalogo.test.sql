begin;

create extension if not exists pgtap with schema extensions;

select plan(24);

-- 1. Domínio com os treze valores do contrato.
select is(
  (select count(*) from unnest(enum_range(null::public.plataforma_fornecedor))),
  13::bigint, '01 o dominio plataforma_fornecedor tem treze valores');

select is(
  (select count(*) from unnest(enum_range(null::public.plataforma_fornecedor)) as e(valor)
    where e.valor::text in ('dhgate', 'hktdc', 'sourcing_hktdc', 'chinagoods')),
  4::bigint, '02 dhgate, hktdc, sourcing_hktdc e chinagoods existem no dominio');

select is(
  (select count(*) from unnest(enum_range(null::public.plataforma_fornecedor)) as e(valor)
    where e.valor::text in ('alibaba', 'made_in_china', 'global_sources', 'c1688')),
  4::bigint, '03 alibaba, made_in_china, global_sources e c1688 mantem o nome do plano');

-- 2. O catálogo nasce vazio: ninguém é lido sem decisão.
select is((select count(*) from public.marketplace_catalogo), 0::bigint,
  '04 marketplace_catalogo nasce vazia');

-- 3. Valor fora da lista do domínio é recusado.
select throws_ok(
  $insert$ insert into public.marketplace_catalogo (plataforma, nome, url_base)
            values ('mercado_livre', 'Mercado Livre', 'https://mercadolivre.com.br') $insert$,
  '22P02', null,
  '05 plataforma fora do dominio falha com 22P02');

-- 4. Teto de segurança no ritmo da leitura.
select throws_ok(
  $insert$ insert into public.marketplace_catalogo (plataforma, nome, url_base, paginas_por_busca)
            values ('alibaba', 'Alibaba', 'https://www.alibaba.com', 99) $insert$,
  '23514', null, '06 mais de vinte paginas por busca e recusado');

select throws_ok(
  $insert$ insert into public.marketplace_catalogo (plataforma, nome, url_base, intervalo_ms)
            values ('c1688', '1688', 'https://www.1688.com', 10) $insert$,
  '23514', null, '07 intervalo abaixo de um segundo e recusado');

-- 5. Modo fora da lista e liberação sem nota são recusados.
select throws_ok(
  $insert$ insert into public.marketplace_catalogo (plataforma, nome, url_base, modo)
            values ('dhgate', 'DHgate', 'https://www.dhgate.com', 'livre') $insert$,
  '23514', null, '08 modo fora da lista e recusado');

select throws_ok(
  $insert$ insert into public.marketplace_catalogo
            (plataforma, nome, url_base, modo, liberado_por_id, liberado_em)
          values ('chinagoods', 'China Goods', 'https://en.chinagoods.com',
                  'leitura_publica', gen_random_uuid(), now()) $insert$,
  '23514', null, '09 leitura publica sem nota de liberacao e recusada');

select throws_ok(
  $insert$ insert into public.marketplace_catalogo (plataforma, nome, url_base, modo)
            values ('hktdc', 'HKTDC', 'https://sourcing.hktdc.com', 'api_parceiro') $insert$,
  '23514', null, '10 api de parceiro sem endereco e sem variavel de segredo e recusada');

select throws_ok(
  $insert$ insert into public.marketplace_catalogo (plataforma, nome, url_base, url_busca_padrao)
            values ('made_in_china', 'Made-in-China', 'https://www.made-in-china.com',
                    'https://www.made-in-china.com/products-search/hot-china-products/mochila.html')
  $insert$,
  '23514', null, '11 molde de busca sem {termo} e recusado');

-- 6. O modo nasce manual e o estado de conferência nasce nao_verificado.
insert into public.marketplace_catalogo (plataforma, nome, url_base, url_busca_padrao)
values ('alibaba', 'Alibaba', 'https://www.alibaba.com',
        'https://www.alibaba.com/trade/search?SearchText={termo}&page={pagina}');

select is(
  (select modo from public.marketplace_catalogo where plataforma = 'alibaba'),
  'manual', '12 o modo nasce manual');

select is(
  (select conferido_estado from public.marketplace_catalogo where plataforma = 'alibaba'),
  'nao_verificado', '13 o estado de conferencia nasce nao_verificado');

select is(
  (select (paginas_por_busca, intervalo_ms, respeita_robots)
     from public.marketplace_catalogo where plataforma = 'alibaba'),
  (5::smallint, 3000, true), '14 paginas 5, intervalo 3000 ms e robots sempre respeitado');

-- 7. Termo normalizado: sem acento, minúsculo, espaço simples.
insert into public.busca_plataforma (plataforma, termo)
values ('alibaba', 'Mochila Escolar');

select is(
  (select termo_normalizado from public.busca_plataforma where termo = 'Mochila Escolar'),
  'mochila escolar', '15 Mochila Escolar vira mochila escolar');

insert into public.busca_plataforma (plataforma, termo, termo_normalizado)
values ('c1688', '  Mochila   DE   Rodinha Ação  ', 'texto inventado');

select is(
  (select termo_normalizado from public.busca_plataforma where termo like '%Rodinha%'),
  'mochila de rodinha acao', '16 acento, maiuscula e espaco repetido somem mesmo quando o cliente manda outro valor');

select matches(
  (select codigo from public.busca_plataforma order by executada_em, codigo limit 1),
  '^BSP-[0-9]{6}$', '17 o codigo da busca nasce no formato BSP-000000');

select is(
  (select count(*) from public.busca_plataforma where estado = 'enfileirada'),
  2::bigint, '18 a busca nasce enfileirada');

select is(
  (select count(distinct codigo) from public.busca_plataforma),
  2::bigint, '19 duas buscas tem codigos diferentes');

-- 8. Passos da busca: etapa e situação presas à lista, ordem única.
select throws_ok(
  $insert$ insert into public.busca_plataforma_passo (busca_id, ordem, etapa)
            select id, 1, 'raspar' from public.busca_plataforma limit 1 $insert$,
  '23514', null, '20 etapa fora da lista e recusada');

insert into public.busca_plataforma_passo (busca_id, ordem, etapa, situacao)
select id, 1, 'abrir', 'bloqueio_do_site' from public.busca_plataforma order by codigo limit 1;

select is(
  (select situacao from public.busca_plataforma_passo where ordem = 1),
  'bloqueio_do_site', '21 bloqueio do site fica registrado no passo');

select throws_ok(
  $insert$ insert into public.busca_plataforma_passo (busca_id, ordem, etapa)
            select id, 1, 'listar' from public.busca_plataforma order by codigo limit 1 $insert$,
  '23505', null, '22 a mesma ordem na mesma busca e recusada');

-- 9. Papéis: RLS ligada, anon fora, authenticated só lê.
select is(
  (select count(*) from pg_class
    where oid in ('public.marketplace_catalogo'::regclass,
                  'public.busca_plataforma'::regclass,
                  'public.busca_plataforma_passo'::regclass)
      and relrowsecurity),
  3::bigint, '23 as tres tabelas tem RLS ligada');

select is(
  (select (has_table_privilege('anon', 'public.busca_plataforma', 'SELECT'),
           has_schema_privilege('anon', 'public', 'usage'),
           has_table_privilege('authenticated', 'public.marketplace_catalogo', 'INSERT'),
           has_table_privilege('service_role', 'public.marketplace_catalogo', 'INSERT'))),
  (false, true, false, true),
  '24 anon sem leitura, authenticated sem escrita, service_role escreve');

select * from finish();

rollback;