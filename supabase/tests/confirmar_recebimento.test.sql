-- E179: confirmar_recebimento fecha a conferencia como o contrato pede.
-- Cobre: status do dominio, marco conferido, ocorrencia e reclamacao na divergencia,
-- CX063 na reconferencia, CX064 no recebimento do Estoki, a exigencia da quantidade e o papel.
begin;
create extension if not exists pgtap with schema extensions;

select plan(15);

select testes.criar_empresa('Grupo Recebimento Base') as emp_rb \gset
select testes.criar_usuario('conferente@recebimento.test', 'assistente', :'emp_rb') as u_conferente \gset
select testes.criar_usuario('curioso@recebimento.test', 'viewer', :'emp_rb') as u_curioso \gset
select set_config('testes.recebimento_empresa', :'emp_rb', false);

insert into public.uf (codigo_ibge, sigla, nome, regiao)
values ('99', 'XX', 'Estado do Teste', 'Sudeste');

insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime, uf_id, cidade)
select :'emp_rb'::uuid, :'emp_rb'::uuid, 'Importadora Recebimento Ltda', '11222333000181',
       'lucro_real', u.id, 'Sao Paulo'
  from public.uf u where u.codigo_ibge = '99';

insert into public.moeda (codigo, nome) values ('TST', 'Moeda do teste');
insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
values ('ZZ', 'ZZZ', 'Pais do Teste', 'Test Country');
insert into public.incoterm (codigo, nome, frete_por_conta, seguro_por_conta, desembaraco_exportacao, transferencia_risco)
values ('TST', 'Teste', 'vendedor', 'nenhum_obrigado', 'comprador', 'Na fabrica do vendedor');
insert into public.unidade_medida (codigo, nome, tipo) values ('TST', 'Teste', 'quantidade');
insert into public.ncm (codigo, descricao, capitulo, posicao, subposicao)
values ('99999999', 'NCM do teste', '99', '9999', '999999');
insert into public.kanban_etapa (tenant_id, codigo, nome, macrofase, ordem)
values (:'emp_rb'::uuid, 'recebimento', 'Recebimento', 'entregar', 90);
insert into public.marco_tipo (tenant_id, codigo, nome, nome_en, ordem, etapa_codigo)
values (:'emp_rb'::uuid, 'conferido', 'Conferido', 'Checked', 90, 'recebimento');
insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem)
select :'emp_rb'::uuid, 'FORN-REC-1', 'Fornecedor do Teste', p.id, 'indicacao'
  from public.pais p where p.codigo_iso2 = 'ZZ';

-- processo, pedido e item de pedido do cenario
insert into public.processo_importacao (tenant_id, codigo, titulo, empresa_id, modalidade, pais_origem_id,
  modal, incoterm_id, etapa_id, moeda_id)
select :'emp_rb'::uuid, 'IMP-TESTE-0001', 'Processo do teste', e.id, 'direta', p.id, 'aereo', i.id, k.id, m.id
  from public.empresa e, public.pais p, public.incoterm i, public.kanban_etapa k, public.moeda m
 where e.tenant_id = :'emp_rb'::uuid and p.codigo_iso2 = 'ZZ' and i.codigo = 'TST'
   and k.tenant_id = :'emp_rb'::uuid and m.codigo = 'TST';

insert into public.processo_importacao (tenant_id, codigo, titulo, empresa_id, modalidade, pais_origem_id,
  modal, incoterm_id, etapa_id, moeda_id)
select :'emp_rb'::uuid, 'IMP-TESTE-0002', 'Processo do teste 2', e.id, 'direta', p.id, 'aereo', i.id, k.id, m.id
  from public.empresa e, public.pais p, public.incoterm i, public.kanban_etapa k, public.moeda m
 where e.tenant_id = :'emp_rb'::uuid and p.codigo_iso2 = 'ZZ' and i.codigo = 'TST'
   and k.tenant_id = :'emp_rb'::uuid and m.codigo = 'TST';


insert into public.pedido_exterior (tenant_id, codigo, empresa_id, fornecedor_id, data_pedido, moeda_id,
  incoterm_id, valor_total, prazo_reclamacao_dias)
select :'emp_rb'::uuid, 'PED-TESTE-0001', e.id, f.id, current_date, m.id, i.id, 1000, 15
  from public.empresa e, public.fornecedor_exterior f, public.moeda m, public.incoterm i
 where e.tenant_id = :'emp_rb'::uuid and f.tenant_id = :'emp_rb'::uuid and m.codigo = 'TST' and i.codigo = 'TST';

insert into public.pedido_item (tenant_id, pedido_id, ordem, descricao, descricao_en, quantidade,
  unidade_id, preco_unitario, ncm_id)
select :'emp_rb'::uuid, pe.id, 1, 'Brinde do teste', 'Test gift', 10, u.id, 100, n.id
  from public.pedido_exterior pe, public.unidade_medida u, public.ncm n
 where pe.tenant_id = :'emp_rb'::uuid and u.codigo = 'TST' and n.codigo = '99999999';

insert into public.processo_item (tenant_id, processo_id, pedido_item_id, ordem, descricao, ncm_id,
  quantidade, unidade_id, preco_unitario)
select :'emp_rb'::uuid, pr.id, pi.id, 1, 'Brinde do teste', n.id, 10, u.id, 100
  from public.processo_importacao pr, public.pedido_item pi, public.ncm n, public.unidade_medida u
 where pr.tenant_id = :'emp_rb'::uuid and pr.codigo = 'IMP-TESTE-0001' and pi.tenant_id = :'emp_rb'::uuid
   and n.codigo = '99999999' and u.codigo = 'TST';

insert into public.processo_item (tenant_id, processo_id, pedido_item_id, ordem, descricao, ncm_id,
  quantidade, unidade_id, preco_unitario)
select :'emp_rb'::uuid, pr.id, pi.id, 1, 'Brinde do teste 2', n.id, 10, u.id, 100
  from public.processo_importacao pr, public.pedido_item pi, public.ncm n, public.unidade_medida u
 where pr.tenant_id = :'emp_rb'::uuid and pr.codigo = 'IMP-TESTE-0002' and pi.tenant_id = :'emp_rb'::uuid
   and n.codigo = '99999999' and u.codigo = 'TST';


-- recebimento 1: falta de 2 pecas (divergencia)
insert into public.recebimento (tenant_id, processo_id, status, conferente_id)
select :'emp_rb'::uuid, pr.id, 'em_conferencia', :'u_conferente'::uuid
  from public.processo_importacao pr where pr.tenant_id = :'emp_rb'::uuid and pr.codigo = 'IMP-TESTE-0001';

insert into public.recebimento_item (tenant_id, recebimento_id, processo_item_id, quantidade_esperada, quantidade_avariada, quantidade_fora_especificacao)
select :'emp_rb'::uuid, r.id, i.id, 10, 0, 0
  from public.recebimento r join public.processo_item i on i.processo_id = r.processo_id
 where r.tenant_id = :'emp_rb'::uuid
   and r.id = (select id from public.recebimento where tenant_id = :'emp_rb'::uuid and origem = 'manual' order by created_at, id limit 1);

-- recebimento 2: conferencia certa (mesmo processo, outro item recebido depois)
insert into public.recebimento (tenant_id, processo_id, status, conferente_id)
select :'emp_rb'::uuid, pr.id, 'em_conferencia', :'u_conferente'::uuid
  from public.processo_importacao pr where pr.tenant_id = :'emp_rb'::uuid and pr.codigo = 'IMP-TESTE-0002';

insert into public.recebimento_item (tenant_id, recebimento_id, processo_item_id, quantidade_esperada, quantidade_avariada, quantidade_fora_especificacao)
select :'emp_rb'::uuid, r.id, i.id, 10, 0, 0
  from public.recebimento r join public.processo_item i on i.processo_id = r.processo_id
 where r.tenant_id = :'emp_rb'::uuid
   and r.id <> (select id from public.recebimento where tenant_id = :'emp_rb'::uuid and origem = 'manual' order by created_at, id limit 1)
   and i.processo_id = (select id from public.processo_importacao where tenant_id = :'emp_rb'::uuid and codigo = 'IMP-TESTE-0002');

-- recebimento 3: espelho do Estoki
insert into public.recebimento (tenant_id, processo_id, status, origem, conferente_id)
select :'emp_rb'::uuid, pr.id, 'em_conferencia', 'estoki', :'u_conferente'::uuid
  from public.processo_importacao pr where pr.tenant_id = :'emp_rb'::uuid and pr.codigo = 'IMP-TESTE-0001';

-- o harness local le request.jwt.claim.sub (o do Supabase guarda claim.claims); sem ele auth.uid() volta nulo
select set_config('request.jwt.claim.sub', :'u_conferente', false);
select set_config('request.jwt.claim.role', 'authenticated', false);

-- 01 e 02: so a assinatura nova e o anon barrado
select has_function('public', 'confirmar_recebimento', array['uuid','jsonb','text'],
  '01 confirmar_recebimento tem a assinatura do contrato');
select is(has_function_privilege('anon', 'public.confirmar_recebimento(uuid,jsonb,text)', 'execute'),
  false, '02 anon nao executa confirmar_recebimento');

-- 03: papel sem permissao
select testes.entrar_como(:'u_curioso'::uuid);
select throws_ok(
  format('select public.confirmar_recebimento(%L::uuid, %L::jsonb)',
         (select id from public.recebimento
           where tenant_id = :'emp_rb'::uuid and origem = 'manual'
           order by created_at, id limit 1), '[]'),
  '42501', null, '03 papel sem permissao e recusado');

-- 04: item sem quantidade recebida. Usa um 4o recebimento (fim da fila) para a
-- recusa nao sujar os recebimentos 1 e 2, que ficam para as assercoes 05 a 15.
insert into public.recebimento (tenant_id, processo_id, status, conferente_id)
select :'emp_rb'::uuid, pr.id, 'em_conferencia', :'u_conferente'::uuid
  from public.processo_importacao pr where pr.tenant_id = :'emp_rb'::uuid and pr.codigo = 'IMP-TESTE-0001';
insert into public.recebimento_item (tenant_id, recebimento_id, processo_item_id, quantidade_esperada,
  quantidade_avariada, quantidade_fora_especificacao)
select :'emp_rb'::uuid, r.id, i.id, 10, 0, 0
  from public.recebimento r, public.processo_item i
 where r.tenant_id = :'emp_rb'::uuid and r.origem = 'manual'
   and r.id = (select id from public.recebimento where tenant_id = :'emp_rb'::uuid and origem = 'manual'
                order by created_at desc, id desc limit 1)
   and i.processo_id = r.processo_id;

select testes.entrar_como(:'u_conferente'::uuid);
select throws_ok(
  format('select public.confirmar_recebimento(%L::uuid, %L::jsonb)',
         (select id from public.recebimento where tenant_id = :'emp_rb'::uuid and origem = 'manual'
           order by created_at desc, id desc limit 1), '[]'),
  'P0001', null, '04 conferencia sem a quantidade de cada item e recusada');

-- 05 a 08: falta abre divergencia, marco, ocorrencia e reclamacao (recebimento 1)
select set_config('testes.rec_falta', (
  select id::text from public.recebimento
   where tenant_id = :'emp_rb'::uuid and origem = 'manual'
     and id <> (select id from public.recebimento where tenant_id = :'emp_rb'::uuid and origem = 'manual'
                 order by created_at desc, id desc limit 1)
   order by created_at, id limit 1), false);
select lives_ok(
  format('select public.confirmar_recebimento(%L::uuid, %L::jsonb)',
         current_setting('testes.rec_falta'),
         (select jsonb_agg(jsonb_build_object('id', k.id, 'quantidade_recebida', 8))::text
            from public.recebimento_item k
           where k.recebimento_id = current_setting('testes.rec_falta')::uuid)),
  '05 conferencia com falta grava sem violar o dominio');
select is((select status::text from public.recebimento where id = current_setting('testes.rec_falta')::uuid),
  'conferido_com_divergencia', '06 o recebimento fica conferido com divergencia');
select is((select count(*)::int from public.processo_marco m
            join public.marco_tipo t on t.id = m.marco_tipo_id
           where m.processo_id = (select processo_id from public.recebimento
                                   where id = current_setting('testes.rec_falta')::uuid)
             and t.codigo = 'conferido' and m.realizado_em is not null),
  1, '07 o marco conferido e gravado');
select is((select count(*)::int from public.ocorrencia o
            join public.reclamacao_fornecedor r on r.ocorrencia_id = o.id
           where o.processo_id = (select processo_id from public.recebimento
                                   where id = current_setting('testes.rec_falta')::uuid)
             and o.tipo::text = 'falta' and r.motivo = 'falta'),
  1, '08 falta abre ocorrencia e reclamacao ao fornecedor');

-- 09: reconferir recusa com CX063
select throws_ok(
  format('select public.confirmar_recebimento(%L::uuid, %L::jsonb)',
         current_setting('testes.rec_falta'), '[]'),
  'P0001', null, '09 reconferir recusa com CX063');

-- 10 e 11: recebimento do Estoki recusa a mao de pessoa
select throws_ok(
  format('select public.confirmar_recebimento(%L::uuid, %L::jsonb)',
         (select id from public.recebimento
           where tenant_id = :'emp_rb'::uuid and origem = 'estoki'), '[]'),
  'P0001', null, '10 recebimento do Estoki recusa a conferencia manual');
select lives_ok(
  format('select public.confirmar_recebimento(%L::uuid, %L::jsonb, %L)',
         (select id from public.recebimento
           where tenant_id = :'emp_rb'::uuid and origem = 'estoki'), '[]', 'estoki'),
  '11 o tratador do evento fecha o recebimento do Estoki');

-- 12 a 14: conferencia certa nao abre ocorrencia nem reclama
select lives_ok(
  format('select public.confirmar_recebimento(%L::uuid, %L::jsonb)',
         (select id from public.recebimento r
           where r.tenant_id = :'emp_rb'::uuid and r.origem = 'manual'
             and r.status = 'em_conferencia'
             and r.id <> (select id from public.recebimento
                           where tenant_id = :'emp_rb'::uuid and origem = 'manual'
                           order by created_at, id limit 1)),
         (select jsonb_agg(jsonb_build_object('id', k.id, 'quantidade_recebida', 10))::text
            from public.recebimento_item k
           where k.recebimento_id = (select id from public.recebimento r
                                       where r.tenant_id = :'emp_rb'::uuid and r.origem = 'manual'
                                         and r.status = 'em_conferencia'
                                         and r.id <> (select id from public.recebimento
                                                       where tenant_id = :'emp_rb'::uuid and origem = 'manual'
                                                       order by created_at, id limit 1)))),
  '12 conferencia sem divergencia fecha');
select is((select count(*)::int from public.ocorrencia
           where processo_id = (select processo_id from public.recebimento
                                 where tenant_id = :'emp_rb'::uuid and origem = 'manual'
                                 order by created_at, id limit 1)),
  1, '13 conferencia certa nao abre outra ocorrencia');
select is((select string_agg(status::text, ',' order by status::text) from public.recebimento
            where tenant_id = :'emp_rb'::uuid and origem = 'manual'
              and id <> (select id from public.recebimento
                          where tenant_id = :'emp_rb'::uuid and origem = 'manual'
                          order by created_at, id limit 1)),
  'conferido', '14 conferencia certa fica conferido');

-- 15: o marco conferido nao duplica na segunda conferencia
select is((select count(*)::int from public.processo_marco m
            join public.marco_tipo t on t.id = m.marco_tipo_id
           where m.processo_id = (select processo_id from public.recebimento
                                   where tenant_id = :'emp_rb'::uuid and origem = 'manual'
                                   order by created_at, id limit 1)
             and t.codigo = 'conferido'),
  1, '15 o marco conferido nao duplica na segunda conferencia');

select testes.sair();
select * from finish();
rollback;