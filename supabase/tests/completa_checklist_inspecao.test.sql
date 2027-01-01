-- E170/E181: item avulso, atribuicao, licao vira item, pendencias, condicao e decisao da inspecao.
begin;
create extension if not exists pgtap with schema extensions;

select plan(29);

select testes.criar_empresa('Empresa Completa E170') as emp_cc \gset
delete from public.kanban_etapa;
delete from public.marco_tipo;
select testes.criar_usuario('comprador@completa.test', 'buyer', :'emp_cc') as u_comprador \gset
select testes.criar_usuario('coordenador@completa.test', 'coordinator', :'emp_cc') as u_coord \gset
select testes.criar_usuario('curioso@completa.test', 'viewer', :'emp_cc') as u_viewer \gset
select :'emp_cc'::text as emp_cc_lit \gset

insert into public.uf (codigo_ibge, sigla, nome, regiao)
values ('97', 'XW', 'Estado do Teste E170', 'Sudeste');
insert into public.moeda (codigo, nome) values ('TSW', 'Moeda do teste E170');
insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
values ('ZY', 'ZYY', 'Pais do Teste E170', 'Test Country E170');
insert into public.incoterm (codigo, nome, frete_por_conta, seguro_por_conta, desembaraco_exportacao, transferencia_risco)
values ('TSW', 'Teste', 'vendedor', 'nenhum_obrigado', 'comprador', 'Na fabrica do vendedor');
insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime, uf_id, cidade)
select :'emp_cc'::uuid, :'emp_cc'::uuid, 'Importadora Completa E170 Ltda', '11222333000181',
       'lucro_real', u.id, 'Sao Paulo'
  from public.uf u where u.codigo_ibge = '97';
insert into public.kanban_etapa (tenant_id, codigo, nome, macrofase, ordem)
values (:'emp_cc'::uuid, 'cc_planejamento', 'Planejamento', 'planejar', 10);
insert into public.kanban_etapa (tenant_id, codigo, nome, macrofase, ordem)
values (:'emp_cc'::uuid, 'cc_negociacao', 'Negociacao', 'comprar', 20);

insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, papel_responsavel)
select :'emp_cc'::uuid, k.id, 'cc_item_a', 1, 'Item modelo A', 'manual', true, 'comprador'
  from public.kanban_etapa k where k.tenant_id = :'emp_cc'::uuid and k.codigo = 'cc_planejamento';
insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, condicao)
select :'emp_cc'::uuid, k.id, 'cc_item_cond', 2, 'Item condicional', 'manual', false,
       'primeira_compra'::public.condicao_item_checklist
  from public.kanban_etapa k where k.tenant_id = :'emp_cc'::uuid and k.codigo = 'cc_planejamento';

insert into public.processo_importacao (tenant_id, codigo, titulo, empresa_id, modalidade, pais_origem_id,
  modal, incoterm_id, etapa_id, moeda_id, tipo_compra)
select :'emp_cc'::uuid, 'IMP-CC-0001', 'Processo completa E170', e.id, 'direta', p.id, 'maritimo_fcl', i.id,
       k.id, m.id, 'primeira_compra'
  from public.empresa e, public.pais p, public.incoterm i, public.kanban_etapa k, public.moeda m
 where e.tenant_id = :'emp_cc'::uuid and p.codigo_iso2 = 'ZY' and i.codigo = 'TSW'
   and k.tenant_id = :'emp_cc'::uuid and k.codigo = 'cc_planejamento' and m.codigo = 'TSW';

insert into public.processo_participante (tenant_id, processo_id, usuario_id, papel)
select :'emp_cc'::uuid, p.id, :'u_comprador'::uuid, 'comprador'
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001';

insert into public.licao_aprendida (tenant_id, processo_id, categoria, o_que_aconteceu_md,
       o_que_fazer_diferente_md, registrada_por)
select :'emp_cc'::uuid, p.id, 'logistica_interna', 'Atraso por falta de conferencia na origem',
       'Conferir a embalagem antes do embarque', :'u_coord'::uuid
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001'
 returning id as licao_cc \gset

select set_config('request.jwt.claim.sub', :'u_comprador', false);
select set_config('request.jwt.claim.role', 'authenticated', false);

-- 01-02: adicionar item avulso
select lives_ok(format('select public.adicionar_item_checklist(%L::uuid, %L::uuid, %L::jsonb)',
    p.id::text, (select k.id from public.kanban_etapa k where k.tenant_id = :'emp_cc'::uuid and k.codigo = 'cc_planejamento')::text,
    '{"titulo": "Item avulso do comprador", "obrigatorio": true}'::text),
  '01 comprador adiciona item avulso ao processo')
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001';
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001'
             and i.titulo = 'Item avulso do comprador' and i.modelo_item_id is null),
  1, '02 item avulso fica sem modelo_item_id');

-- 03-05: atribuir responsavel e prazo
select lives_ok(format('select public.atribuir_item_checklist(%L::uuid, %L::uuid, %L::date)', i.id::text,
    :'u_comprador'::text, (current_date + 5)::text),
  '03 atribuir responsavel e prazo ao item avulso')
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and i.titulo = 'Item avulso do comprador';
select is((select i.responsavel_id from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and i.titulo = 'Item avulso do comprador'),
  :'u_comprador'::uuid, '04 atribuir grava o responsavel');
select is((select i.prazo from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and i.titulo = 'Item avulso do comprador'),
  current_date + 5, '05 atribuir grava o prazo');

-- 06-09: despensar, contar pendencias e instanciar
select throws_ok(format('select public.marcar_checklist_item(%L::uuid, %L::text)', i.id::text, 'dispensado'::text),
  'P0001', null, '06 item obrigatorio dispensado sem motivo e recusado com CX010')
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and i.titulo = 'Item avulso do comprador';
select is((select i.status::text from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and i.titulo = 'Item avulso do comprador'),
  'pendente', '07 item obrigatorio sem motivo continua pendente');
select is(public.instanciar_checklist_etapa(p.id, p.etapa_id), 2, '08 instanciar cria os itens modelo aplicaveis')
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001';
select is(public.contar_pendencias_processo(p.id), 2, '09 contar pendencias soma os 2 obrigatorios em aberto')
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001';

-- 10-11: condicao avaliada e pendencia recalculada
select is(public.avaliar_condicao_item(p.id, 'primeira_compra'::public.condicao_item_checklist), true,
  '10 avaliar_condicao_item diz que primeira_compra vale')
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001';
select is(public.avaliar_condicao_item(p.id, 'recompra'::public.condicao_item_checklist), false,
  '11 avaliar_condicao_item diz que recompra nao vale')
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001';

-- 12-15: licao vira item de checklist
select testes.entrar_como(:'u_coord'::uuid);
select set_config('request.jwt.claim.sub', :'u_coord', false);
select lives_ok(format('select public.licao_virar_item(%L::uuid, %L::uuid, %L::jsonb)',
    :'licao_cc'::text,
    (select k.id from public.kanban_etapa k where k.tenant_id = :'emp_cc'::uuid and k.codigo = 'cc_planejamento')::text,
    '{"titulo": "Conferir embalagem antes do embarque", "obrigatorio": false}'::text),
  '12 coordenador transforma licao em item de checklist');
select is((select l.virou_item_de_checklist from public.licao_aprendida l where l.id = :'licao_cc'::uuid),
  true, '13 licao fica marcada como virou item');
select is((select count(*)::int from public.kanban_etapa_item_modelo m
            join public.kanban_etapa k on k.id = m.etapa_id
           where k.tenant_id = :'emp_cc'::uuid and k.codigo = 'cc_planejamento'
             and m.titulo = 'Conferir embalagem antes do embarque'),
  1, '14 item novo entra no modelo da etapa');
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001'
             and i.titulo = 'Conferir embalagem antes do embarque'),
  1, '15 o processo de origem ja recebe o item da licao');

-- 16: viewer nao transforma licao
select testes.entrar_como(:'u_viewer'::uuid);
select set_config('request.jwt.claim.sub', :'u_viewer', false);
select throws_ok(format('select public.licao_virar_item(%L::uuid, %L::uuid, %L::jsonb)',
    :'licao_cc'::text,
    (select k.id from public.kanban_etapa k where k.tenant_id = :'emp_cc'::uuid and k.codigo = 'cc_planejamento')::text,
    '{"titulo": "Nao pode"}'::text),
  '42501', null, '16 viewer nao transforma licao em item');
select testes.entrar_como(:'u_coord'::uuid);
select set_config('request.jwt.claim.sub', :'u_coord', false);

-- 17-20: inspecao - barrar, ocorrencia e alerta
insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem)
select :'emp_cc'::uuid, 'FORN-CC-E170', 'Fornecedor Completa E170 Ltd', p.id, 'busca_web'
  from public.pais p where p.codigo_iso2 = 'ZY'
 returning id as forn_cc \gset

insert into public.inspecao (tenant_id, processo_id, fornecedor_id, codigo, tipo, status)
select :'emp_cc'::uuid, p.id, :'forn_cc'::uuid, 'INS-CC-0001', 'pre_embarque', 'realizada'
  from public.processo_importacao p where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001'
 returning id as insp_cc \gset

insert into public.anexo (tenant_id, entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
  tamanho_bytes, hash_sha256)
values (:'emp_cc'::uuid, 'inspecao', :'insp_cc'::uuid, 'documentos',
        :'emp_cc_lit' || '/inspecao/' || :'insp_cc' || '/relatorio.pdf', 'relatorio.pdf', 'application/pdf', 1000,
        repeat('b', 64))
 returning id as anexo_id \gset
update public.inspecao set relatorio_anexo_id = :'anexo_id'::uuid where id = :'insp_cc'::uuid;

select format('select public.decidir_inspecao(%L::uuid, %L::text, %L::text)', :'insp_cc'::text, 'barrar'::text,
    'Produto fora da especificacao'::text) as cmd_barrar \gset
select lives_ok(:'cmd_barrar', '17 coordenador barra a inspecao');
select is((select i.status from public.inspecao i where i.id = :'insp_cc'::uuid), 'reprovada',
  '18 inspecao barrada fica reprovada');
select is((select count(*)::int from public.ocorrencia o
            join public.processo_importacao p on p.id = o.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and o.tipo = 'reprovacao_qualidade'),
  1, '19 barrar gera ocorrencia de reprovacao');
select is((select count(*)::int from public.alerta a
            join public.processo_importacao p on p.id = a.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and a.entidade_tipo = 'inspecao'),
  1, '20 barrar gera alerta da inspecao');

-- 21-22: comprador nao libera inspecao reprovada
select testes.entrar_como(:'u_comprador'::uuid);
select set_config('request.jwt.claim.sub', :'u_comprador', false);
select format('select public.decidir_inspecao(%L::uuid, %L::text, %L::text)', :'insp_cc'::text, 'liberar'::text,
    'tentativa'::text) as cmd_libera_comprador \gset
select throws_ok(:'cmd_libera_comprador', '42501', null, '21 comprador nao libera inspecao reprovada (CX072)');
select is((select i.status from public.inspecao i where i.id = :'insp_cc'::uuid), 'reprovada',
  '22 a recusa mantem a inspecao reprovada');

-- 23-25: coordenador libera com ressalva exigindo parecer
select testes.entrar_como(:'u_coord'::uuid);
select set_config('request.jwt.claim.sub', :'u_coord', false);
select format('select public.decidir_inspecao(%L::uuid, %L::text)', :'insp_cc'::text, 'liberar_com_ressalva'::text)
  as cmd_ressalva_sem_parecer \gset
select throws_ok(:'cmd_ressalva_sem_parecer', '42501', null, '23 liberar com ressalva sem parecer e recusado (CX072)');
select format('select public.decidir_inspecao(%L::uuid, %L::text, %L::text)', :'insp_cc'::text,
    'liberar_com_ressalva'::text, 'Aceito com ressalva e reinspecao'::text) as cmd_ressalva \gset
select lives_ok(:'cmd_ressalva', '24 coordenador libera com ressalva e parecer');
select is((select i.status from public.inspecao i where i.id = :'insp_cc'::uuid), 'aprovada_condicional',
  '25 inspecao liberada com ressalva fica aprovada_condicional');

-- 26-28: decisao invalida e inspecao sem relatorio
select format('select public.decidir_inspecao(%L::uuid, %L::text, %L::text)', :'insp_cc'::text,
    'talvez'::text, 'x'::text) as cmd_decisao_invalida \gset
select throws_ok(:'cmd_decisao_invalida', 'P0001', null, '26 decisao invalida e recusada (CX010)');
-- inspecao clonada sem relatorio para exercitar o CX071
update public.inspecao set relatorio_anexo_id = null where id = :'insp_cc'::uuid;
select format('select public.decidir_inspecao(%L::uuid, %L::text, %L::text)', :'insp_cc'::text, 'barrar'::text,
    'sem relatorio'::text) as cmd_sem_relatorio \gset
select throws_ok(:'cmd_sem_relatorio', 'P0001', null, '27 inspecao sem relatorio anexado e recusada (CX071)');

-- 29-30: item automatico nao aceita feito e viewer nao marca
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and i.status::text = 'pendente'),
  4, '28 itens pendentes continuam pendentes apos barrar');
select testes.entrar_como(:'u_viewer'::uuid);
select set_config('request.jwt.claim.sub', :'u_viewer', false);
select format('select public.marcar_checklist_item(%L::uuid, %L::text)', i.id::text, 'feito'::text) as cmd_viewer_marca
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_cc'::uuid and p.codigo = 'IMP-CC-0001' and i.titulo = 'Item avulso do comprador' \gset
select throws_ok(:'cmd_viewer_marca', '42501', null, '29 viewer nao marca item do checklist');

select * from finish();
rollback;
