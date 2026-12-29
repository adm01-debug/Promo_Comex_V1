-- E097 — normalizar_nome_empresa(nome text) -> text
--
-- Leva a razao social de qualquer pais para a forma comparavel: sem acento, em
-- maiusculas, sem a cidade entre parenteses, sem os sufixos societarios e sem
-- a expressao de importacao/exportacao. Assim "Yiwu Higift Import and Export
-- Co Ltd" e "YIWU HIGIFT IMPORT & EXPORT CO., LTD." cai na mesma chave e a
-- deduplicacao de fornecedor (E098 a E100) compara o que importa.
--
-- E IMMUTABLE de proposito: entra em indice e em gatilho. Por isso `unaccent`
-- e chamado com o dicionario qualificado (`search_path` vazio). Mudar qualquer
-- das listas exige nova migracao com REINDEX dos indices que usam a funcao e
-- novo calculo de `nome_normalizado` e de `hash_dedup`.

create or replace function public.normalizar_nome_empresa(nome text)
returns text
language sql
immutable
strict
parallel safe
set search_path = ''
as $f$
  with a as (
    -- A: sem acento, em maiusculas.
    select upper(extensions.unaccent('extensions.unaccent'::regdictionary, nome)) as t
  ), b as (
    -- B: cidade entre parenteses (do sistema de escrita latino ou ideografico),
    -- a forma I/E e o & viram a conjuncao AND.
    select regexp_replace(
             regexp_replace(
               regexp_replace(t, '[(（][^)）]*[)）]', ' ', 'g'),
               '\mI\s*/\s*E\M', ' ', 'g'),
             '&', ' AND ', 'g') as t
    from a
  ), c as (
    -- C: tudo o que nao e letra nem digito vira um espaco.
    select btrim(regexp_replace(t, '[^[:alnum:]]+', ' ', 'g')) as t from b
  ), d as (
    -- D: letras isoladas seguidas voltam a ser sigla (H. W. J -> HWJ, X. B. Z
    -- -> XBZ). So letra de uma posicao junta, para nao colar palavra curta
    -- (E, A) na proxima.
    select regexp_replace(t, '\m([[:alnum:]]) (?=[[:alnum:]]\M)', '\1', 'g') as t from c
  ), e as (
    -- E: lista 1, em qualquer posicao.
    select btrim(regexp_replace(
             regexp_replace(
               t,
               '\m(LTDA|SA|EIRELI|ME|CO|COMPANY|LTD|LIMITED|INC|CORP|CORPORATION|LLC|GMBH|CITY)\M',
               ' ', 'g'),
             '\s+', ' ', 'g')) as t
    from d
  ), f as (
    -- E: a expressao de importar e exportar, que so existe depois do passo D
    -- ("S A" ja virou "SA").
    select btrim(regexp_replace(
             regexp_replace(
               t,
               '\m(IMPORT|IMP) AND (EXPORT|EXP)\M',
               ' ', 'g'),
             '\s+', ' ', 'g')) as t
    from e
  ), g as (
    -- F: lista 2, so no fim do nome, porque no meio pode ser parte dele
    -- ("Comercio Importacao e Exportacao Ltda" fica "COMERCIO").
    select btrim(regexp_replace(
             t,
             '( (LIMITADA|EPP|MEI|INCORPORATED|LLP|PLC|PTE|PVT|PRIVATE|IMPORTACAO E EXPORTACAO|IMPORTADORA E EXPORTADORA|IMP E EXP|IMPORT EXPORT|IMP EXP))+$',
             '')) as t
    from f
  )
  select t from g;
$f$;

comment on function public.normalizar_nome_empresa(text) is
  'Razao social comparavel: sem acento, em maiusculas, sem cidade entre parenteses, sem sufixo societario (lista 1 em qualquer posicao, lista 2 so no fim) e sem import and export. IMMUTABLE STRICT; nome nulo devolve nulo e nome so de pontuacao ou so de sufixo devolve vazio, que quem usa recusa.';

revoke all on function public.normalizar_nome_empresa(text) from public;
revoke all on function public.normalizar_nome_empresa(text) from anon;
grant execute on function public.normalizar_nome_empresa(text) to authenticated, service_role;

-- Prova: a tabela de pares da etapa E097 e a especificacao.
do $prova$
declare
  v_caso record;
  v_falhas text := '';
begin
  for v_caso in
    select * from (values
      ('Yiwu Higift Import and Export Co Ltd', 'YIWU HIGIFT'),
      ('YIWU HIGIFT IMPORT & EXPORT CO., LTD.', 'YIWU HIGIFT'),
      ('LIU JIAPEI PRESENTES LTDA', 'LIU JIAPEI PRESENTES'),
      ('Liu Jiapei Presentes Ltda.', 'LIU JIAPEI PRESENTES'),
      ('Lishui Qingtian Action Import & Export Co Ltd', 'LISHUI QINGTIAN ACTION'),
      ('Zhejiang Paiqile Imp and Exp Co Ltd', 'ZHEJIANG PAIQILE'),
      ('Zhejiang Paiqile Import and Export Co., Ltd.', 'ZHEJIANG PAIQILE'),
      ('Dongguan Chuangyizhe Technology Co., Ltd.', 'DONGGUAN CHUANGYIZHE TECHNOLOGY'),
      ('Fengnian Lixin Industrial Co Ltd', 'FENGNIAN LIXIN INDUSTRIAL'),
      ('Yiwu City Defa Trading Co. Ltd.', 'YIWU DEFA TRADING'),
      ('Dongguan City Tiansheng Outdoor Products Co., Ltd', 'DONGGUAN TIANSHENG OUTDOOR PRODUCTS'),
      ('Hanqi (Guangdong) International Trade Co., Ltd.', 'HANQI INTERNATIONAL TRADE'),
      ('LITAI(QUANZHOU)BAGS CORP., LIMITED', 'LITAI BAGS'),
      ('Firstar Healthcare Company Limited (Guangzhou)', 'FIRSTAR HEALTHCARE'),
      ('Cheng Yi Creation Company Ltd', 'CHENG YI CREATION'),
      ('Hebei Beautex Trading Co Ltd', 'HEBEI BEAUTEX TRADING'),
      ('Baitaixing Supply Chain Co. Ltd.', 'BAITAIXING SUPPLY CHAIN'),
      ('Xiamen Real Supply Chain Management Co., Ltd.', 'XIAMEN REAL SUPPLY CHAIN MANAGEMENT'),
      ('Pacific Trade Group Ltd', 'PACIFIC TRADE GROUP'),
      ('Hangzhou Initi Imp&Exp', 'HANGZHOU INITI'),
      ('Changrun Bag & Case Manufacture Co., Ltd.', 'CHANGRUN BAG AND CASE MANUFACTURE'),
      ('Remo Sports', 'REMO SPORTS'),
      ('Paul Stricker Comércio de Mercadorias em Geral S.A.', 'PAUL STRICKER COMERCIO DE MERCADORIAS EM GERAL'),
      ('Asia Import Comércio de Brindes Ltda', 'ASIA IMPORT COMERCIO DE BRINDES'),
      ('88 Brindes Ltda.', '88 BRINDES'),
      ('Clemir João Schein Ltda', 'CLEMIR JOAO SCHEIN'),
      ('H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda', 'HWJ COMERCIO E IMPORTACAO E EXPORTACAO DE VESTUARIOS E PRESENTES'),
      ('Brilhantina Comércio Importação e Exportação Ltda', 'BRILHANTINA COMERCIO'),
      ('X.B.Z Presentes', 'XBZ PRESENTES'),
      ('Stricker S/A', 'STRICKER'),
      ('  yiwu   higift  import and export co.,ltd  ', 'YIWU HIGIFT')
    ) as t(entrada, esperado)
  loop
    if public.normalizar_nome_empresa(v_caso.entrada) is distinct from v_caso.esperado then
      v_falhas := v_falhas || format(' [%s -> %s, esperado %s]',
        v_caso.entrada, public.normalizar_nome_empresa(v_caso.entrada), v_caso.esperado);
    end if;
  end loop;

  if public.normalizar_nome_empresa(null::text) is not null then
    v_falhas := v_falhas || ' [nome nulo deveria devolver nulo]';
  end if;

  if v_falhas <> '' then
    raise exception 'normalizar_nome_empresa falhou em:%', v_falhas;
  end if;
end
$prova$;