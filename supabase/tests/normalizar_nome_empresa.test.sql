-- E097 — normalizar_nome_empresa: a tabela de pares da etapa é a especificação.
begin;
select plan(41);

select ok(exists (select 1 from pg_proc p where p.oid = 'public.normalizar_nome_empresa(text)'::regprocedure),
          'normalizar_nome_empresa(text) existe');

select is(
  (select array_agg(p.provolatile::text || '|' || p.proisstrict::text || '|' || p.proparallel::text
                    order by p.oid)
     from pg_proc p where p.oid = 'public.normalizar_nome_empresa(text)'::regprocedure),
  array['i|true|s'],
  'é IMMUTABLE, STRICT e PARALLEL SAFE');

select is(
  (select count(*) from pg_proc p
    where p.oid = 'public.normalizar_nome_empresa(text)'::regprocedure
      and p.proconfig = array['search_path=""']),
  1::bigint,
  'search_path vazio no corpo');

-- Permissões
select ok(has_function_privilege('authenticated', 'public.normalizar_nome_empresa(text)', 'execute'),
          'authenticated executa');
select ok(has_function_privilege('service_role', 'public.normalizar_nome_empresa(text)', 'execute'),
          'service_role executa');
select ok(not has_function_privilege('anon', 'public.normalizar_nome_empresa(text)', 'execute'),
          'anon não executa');

-- A tabela de pares da etapa.
select is(public.normalizar_nome_empresa('Yiwu Higift Import and Export Co Ltd'), 'YIWU HIGIFT',
          'Yiwu Higift Import and Export Co Ltd');
select is(public.normalizar_nome_empresa('YIWU HIGIFT IMPORT & EXPORT CO., LTD.'), 'YIWU HIGIFT',
          'YIWU HIGIFT IMPORT & EXPORT CO., LTD.');
select is(public.normalizar_nome_empresa('LIU JIAPEI PRESENTES LTDA'), 'LIU JIAPEI PRESENTES',
          'LIU JIAPEI PRESENTES LTDA');
select is(public.normalizar_nome_empresa('Liu Jiapei Presentes Ltda.'), 'LIU JIAPEI PRESENTES',
          'Liu Jiapei Presentes Ltda.');
select is(public.normalizar_nome_empresa('Lishui Qingtian Action Import & Export Co Ltd'), 'LISHUI QINGTIAN ACTION',
          'Lishui Qingtian Action Import & Export Co Ltd');
select is(public.normalizar_nome_empresa('Zhejiang Paiqile Imp and Exp Co Ltd'), 'ZHEJIANG PAIQILE',
          'Zhejiang Paiqile Imp and Exp Co Ltd');
select is(public.normalizar_nome_empresa('Zhejiang Paiqile Import and Export Co., Ltd.'), 'ZHEJIANG PAIQILE',
          'Zhejiang Paiqile Import and Export Co., Ltd.');
select is(public.normalizar_nome_empresa('Dongguan Chuangyizhe Technology Co., Ltd.'), 'DONGGUAN CHUANGYIZHE TECHNOLOGY',
          'Dongguan Chuangyizhe Technology Co., Ltd. (TECHNOLOGY fica)');
select is(public.normalizar_nome_empresa('Fengnian Lixin Industrial Co Ltd'), 'FENGNIAN LIXIN INDUSTRIAL',
          'Fengnian Lixin Industrial Co Ltd (INDUSTRIAL fica)');
select is(public.normalizar_nome_empresa('Yiwu City Defa Trading Co. Ltd.'), 'YIWU DEFA TRADING',
          'Yiwu City Defa Trading Co. Ltd. (CITY sai, TRADING fica)');
select is(public.normalizar_nome_empresa('Dongguan City Tiansheng Outdoor Products Co., Ltd'), 'DONGGUAN TIANSHENG OUTDOOR PRODUCTS',
          'Dongguan City Tiansheng Outdoor Products Co., Ltd');
select is(public.normalizar_nome_empresa('Hanqi (Guangdong) International Trade Co., Ltd.'), 'HANQI INTERNATIONAL TRADE',
          'Hanqi (Guangdong) International Trade Co., Ltd. (cidade entre parênteses sai)');
select is(public.normalizar_nome_empresa('LITAI(QUANZHOU)BAGS CORP., LIMITED'), 'LITAI BAGS',
          'LITAI(QUANZHOU)BAGS CORP., LIMITED (sem espaço antes do parêntese)');
select is(public.normalizar_nome_empresa('Firstar Healthcare Company Limited (Guangzhou)'), 'FIRSTAR HEALTHCARE',
          'Firstar Healthcare Company Limited (Guangzhou) (parênteses no fim)');
select is(public.normalizar_nome_empresa('Cheng Yi Creation Company Ltd'), 'CHENG YI CREATION',
          'Cheng Yi Creation Company Ltd (Yi não vira YI colado)');
select is(public.normalizar_nome_empresa('Hebei Beautex Trading Co Ltd'), 'HEBEI BEAUTEX TRADING',
          'Hebei Beautex Trading Co Ltd');
select is(public.normalizar_nome_empresa('Baitaixing Supply Chain Co. Ltd.'), 'BAITAIXING SUPPLY CHAIN',
          'Baitaixing Supply Chain Co. Ltd. (SUPPLY CHAIN fica)');
select is(public.normalizar_nome_empresa('Xiamen Real Supply Chain Management Co., Ltd.'), 'XIAMEN REAL SUPPLY CHAIN MANAGEMENT',
          'Xiamen Real Supply Chain Management Co., Ltd.');
select is(public.normalizar_nome_empresa('Pacific Trade Group Ltd'), 'PACIFIC TRADE GROUP',
          'Pacific Trade Group Ltd (GROUP fica)');
select is(public.normalizar_nome_empresa('Hangzhou Initi Imp&Exp'), 'HANGZHOU INITI',
          'Hangzhou Initi Imp&Exp (sem espaço no &)');
select is(public.normalizar_nome_empresa('Changrun Bag & Case Manufacture Co., Ltd.'), 'CHANGRUN BAG AND CASE MANUFACTURE',
          'Changrun Bag & Case Manufacture Co., Ltd. (& vira AND)');
select is(public.normalizar_nome_empresa('Remo Sports'), 'REMO SPORTS',
          'Remo Sports (sem sufixo, fica igual em maiúsculas)');
select is(public.normalizar_nome_empresa('Paul Stricker Comércio de Mercadorias em Geral S.A.'), 'PAUL STRICKER COMERCIO DE MERCADORIAS EM GERAL',
          'Paul Stricker Comércio de Mercadorias em Geral S.A. (S.A. sai, acento sai)');
select is(public.normalizar_nome_empresa('Asia Import Comércio de Brindes Ltda'), 'ASIA IMPORT COMERCIO DE BRINDES',
          'Asia Import Comércio de Brindes Ltda (IMPORT no meio não é sufixo)');
select is(public.normalizar_nome_empresa('88 Brindes Ltda.'), '88 BRINDES',
          '88 Brindes Ltda. (dígito no começo)');
select is(public.normalizar_nome_empresa('Clemir João Schein Ltda'), 'CLEMIR JOAO SCHEIN',
          'Clemir João Schein Ltda (til sai)');
select is(public.normalizar_nome_empresa('H. W. J Comércio e Importação e Exportação de Vestuários e Presentes Ltda'),
          'HWJ COMERCIO E IMPORTACAO E EXPORTACAO DE VESTUARIOS E PRESENTES',
          'H. W. J Comércio... (sigla com ponto volta a ser sigla)');
select is(public.normalizar_nome_empresa('Brilhantina Comércio Importação e Exportação Ltda'), 'BRILHANTINA COMERCIO',
          'Brilhantina Comércio Importação e Exportação Ltda (lista 2 sai só no fim)');
select is(public.normalizar_nome_empresa('X.B.Z Presentes'), 'XBZ PRESENTES',
          'X.B.Z Presentes (sigla sem espaço)');
select is(public.normalizar_nome_empresa('Stricker S/A'), 'STRICKER',
          'Stricker S/A (S/A depois do passo D)');
select is(public.normalizar_nome_empresa('  yiwu   higift  import and export co.,ltd  '), 'YIWU HIGIFT',
          'espaços sobrando no começo, no meio e no fim');

-- Bordas
select is(public.normalizar_nome_empresa(null::text), null::text,
          'nome nulo devolve nulo (STRICT)');
select is(public.normalizar_nome_empresa('   ...   '), '',
          'só pontuação devolve vazio');
select is(public.normalizar_nome_empresa('Import and Export Ltda'), '',
          'só sufixo devolve vazio, que quem usa recusa');
select is(public.normalizar_nome_empresa('义乌市高礼赠品有限公司'), '义乌市高礼赠品有限公司',
          'nome em chinês é preservado');

select * from finish();
rollback;