-- E216/E217: checklist por modal/modalidade/condicao, evidencia do item obrigatorio,
-- dispensar so com motivo, papel sem permissao e sugestao de riscos sem duplicar.
begin;
create extension if not exists pgtap with schema extensions;

select plan(25);

-- cenario: tenant proprio com etapa, empresa, processo e itens
select testes.criar_empresa('Empresa Checklist E216') as emp_ck \gset
-- a validacao da carga roda depois deste teste: limpa os catalogos globais para a carga
-- semear o tenant da matriz (kanban_etapa/marco_tipo tem codigo unico global)
delete from public.kanban_etapa;
delete from public.marco_tipo;
select testes.criar_usuario('comprador@checklist.test', 'buyer', :'emp_ck') as u_comprador \gset
select testes.criar_usuario('curioso@checklist.test', 'viewer', :'emp_ck') as u_viewer \gset
select :'emp_ck'::text as emp_ck_lit \gset

insert into public.uf (codigo_ibge, sigla, nome, regiao)
values ('98', 'XY', 'Estado do Teste E216', 'Sudeste');
insert into public.moeda (codigo, nome) values ('TST', 'Moeda do teste E216');
insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
values ('ZZ', 'ZZZ', 'Pais do Teste E216', 'Test Country E216');
insert into public.incoterm (codigo, nome, frete_por_conta, seguro_por_conta, desembaraco_exportacao, transferencia_risco)
values ('TST', 'Teste', 'vendedor', 'nenhum_obrigado', 'comprador', 'Na fabrica do vendedor');
insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime, uf_id, cidade)
select :'emp_ck'::uuid, :'emp_ck'::uuid, 'Importadora Checklist E216 Ltda', '11222333000262',
       'lucro_real', u.id, 'Sao Paulo'
  from public.uf u where u.codigo_ibge = '98';
insert into public.kanban_etapa (tenant_id, codigo, nome, macrofase, ordem)
values (:'emp_ck'::uuid, 'ck_planejamento', 'Planejamento', 'planejar', 10);
insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, aplica_modais)
select :'emp_ck'::uuid, k.id, 'todos', 1, 'Item geral', 'manual', true, '{}'::text[]
  from public.kanban_etapa k where k.tenant_id = :'emp_ck'::uuid and k.codigo = 'ck_planejamento';
insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, aplica_modais)
select :'emp_ck'::uuid, k.id, 'somente_aereo', 2, 'Item aereo', 'manual', false, '{aereo}'::text[]
  from public.kanban_etapa k where k.tenant_id = :'emp_ck'::uuid and k.codigo = 'ck_planejamento';
insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, aplica_modalidades)
select :'emp_ck'::uuid, k.id, 'somente_encomenda', 3, 'Item encomenda', 'manual', false, '{encomenda}'::text[]
  from public.kanban_etapa k where k.tenant_id = :'emp_ck'::uuid and k.codigo = 'ck_planejamento';
insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, condicao)
select :'emp_ck'::uuid, k.id, 'primeira_compra', 4, 'Item primeira compra', 'manual', false,
       'primeira_compra'::public.condicao_item_checklist
  from public.kanban_etapa k where k.tenant_id = :'emp_ck'::uuid and k.codigo = 'ck_planejamento';
insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio, condicao)
select :'emp_ck'::uuid, k.id, 'recompra', 5, 'Item recompra', 'manual', false,
       'recompra'::public.condicao_item_checklist
  from public.kanban_etapa k where k.tenant_id = :'emp_ck'::uuid and k.codigo = 'ck_planejamento';

insert into public.kanban_etapa_item_modelo (tenant_id, etapa_id, codigo, ordem, titulo, tipo, obrigatorio)
select :'emp_ck'::uuid, k.id, 'geral_opcional', 6, 'Item geral nao obrigatorio', 'manual', false
  from public.kanban_etapa k where k.tenant_id = :'emp_ck'::uuid and k.codigo = 'ck_planejamento';

insert into public.processo_importacao (tenant_id, codigo, titulo, empresa_id, modalidade, pais_origem_id,
  modal, incoterm_id, etapa_id, moeda_id, tipo_compra)
select :'emp_ck'::uuid, 'IMP-CK-0001', 'Processo checklist E216', e.id, 'direta', p.id, 'maritimo_fcl', i.id,
       k.id, m.id, 'primeira_compra'
  from public.empresa e, public.pais p, public.incoterm i, public.kanban_etapa k, public.moeda m
 where e.tenant_id = :'emp_ck'::uuid and p.codigo_iso2 = 'ZZ' and i.codigo = 'TST'
   and k.tenant_id = :'emp_ck'::uuid and k.codigo = 'ck_planejamento' and m.codigo = 'TST';

-- riscos do catalogo do tenant de teste
insert into public.risco_catalogo (tenant_id, codigo, categoria, titulo, como_acontece_md, sinal_de_alerta_md,
  mitigacao_md, probabilidade_padrao, impacto_padrao, aplica_quando)
values
  (:'emp_ck'::uuid, 'RSC-CK-1', 'fornecedor', 'Risco de primeira compra', 'acontece', 'sinal', 'mitigar', 4, 4,
   '{"primeira_compra": true}'::jsonb),
  (:'emp_ck'::uuid, 'RSC-CK-2', 'contrato', 'Risco sem auditoria', 'acontece', 'sinal', 'mitigar', 3, 3,
   '{"sem_auditoria": true}'::jsonb),
  (:'emp_ck'::uuid, 'RSC-CK-3', 'documentos', 'Risco chave desconhecida', 'acontece', 'sinal', 'mitigar', 3, 3,
   '{"chave_desconhecida": true}'::jsonb);

select set_config('request.jwt.claim.sub', :'u_comprador', false);
select set_config('request.jwt.claim.role', 'authenticated', false);

-- 01: instancia o checklist da etapa e devolve quantos criou
select is(public.instanciar_checklist_etapa(p.id, p.etapa_id), 3, '01 instanciar cria so os itens aplicaveis ao modal e a condicao')
  from public.processo_importacao p where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001';
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos'),
  1, '02 item geral aplica ao processo maritimo_fcl');
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'somente_aereo'),
  0, '03 item de outro modal nao e copiado');
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'somente_encomenda'),
  0, '04 item de outra modalidade nao e copiado');
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'primeira_compra'),
  1, '05 item com condicao primeira_compra e copiado');
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'recompra'),
  0, '06 item com condicao recompra nao e copiado na primeira compra');
select is(public.instanciar_checklist_etapa(p.id, p.etapa_id), 0,
  '07 instanciar de novo nao duplica')
  from public.processo_importacao p where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001';

-- 08-09: item obrigatorio sem evidencia nao vira feito
select format('select public.marcar_checklist_item(%L::uuid, %L::text)', i.id::text, 'feito') as cmd_feito_sem_evid
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos' \gset
select throws_ok(:'cmd_feito_sem_evid', 'P0001', null, '08 item obrigatorio feito sem evidencia e recusado com CX011');
select is((select i.status::text from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos'),
  'pendente', '09 a recusa mantem o item pendente');

-- 10-11: item obrigatorio dispensado sem motivo e recusado
select format('select public.marcar_checklist_item(%L::uuid, %L::text)', i.id::text, 'dispensado') as cmd_disp_sem_motivo
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos' \gset
select throws_ok(:'cmd_disp_sem_motivo', 'P0001', null, '10 item obrigatorio dispensado sem motivo e recusado com CX010');
select lives_ok(format('select public.marcar_checklist_item(%L::uuid, %L::text, %L::text)', i.id::text, 'dispensado'::text,
    'documento ja arquivado na origem'::text),
  '11 item obrigatorio dispensado com motivo e aceito')
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos';

-- 12: item nao obrigatorio aceita feito sem evidencia
select lives_ok(format('select public.marcar_checklist_item(%L::uuid, %L::text)', i.id::text, 'feito'::text),
  '12 item nao obrigatorio feito sem evidencia e aceito')
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'geral_opcional';

-- 13-15: item obrigatorio feito com anexo grava status, data e autor
insert into public.anexo (tenant_id, entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
  tamanho_bytes, hash_sha256)
select :'emp_ck'::uuid, 'processo_importacao', p.id, 'documentos',
       :'emp_ck_lit' || '/checklist-e216/' || p.id || '/evidencia.pdf', 'evidencia.pdf', 'application/pdf', 1234,
       repeat('a', 64)
  from public.processo_importacao p
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001'
 returning id as anexo_ck \gset
select format('select public.marcar_checklist_item(%L::uuid, %L::text, null, %L::uuid)', i.id::text, 'feito',
    :'anexo_ck') as cmd_feito_anexo
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos' \gset
select set_config('request.jwt.claim.sub', :'u_comprador', false);
select lives_ok(:'cmd_feito_anexo', '13 item obrigatorio feito com anexo e aceito');
select is((select i.status::text from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos'),
  'feito', '14 item obrigatorio com anexo fica feito');
select is((select i.feito_em is not null from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'todos'),
  true, '15 feito grava feito_em');

-- 16: viewer nao marca item
select testes.entrar_como(:'u_viewer'::uuid);
select set_config('request.jwt.claim.sub', :'u_viewer', false);
select format('select public.marcar_checklist_item(%L::uuid, %L::text)', i.id::text, 'pendente') as cmd_viewer_marca
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'geral_opcional' \gset
select throws_ok(:'cmd_viewer_marca', '42501', null, '16 viewer nao marca item do checklist');
select testes.entrar_como(:'u_comprador'::uuid);
select set_config('request.jwt.claim.sub', :'u_comprador', false);

-- 17: status invalido e recusado
select format('select public.marcar_checklist_item(%L::uuid, %L::text)', i.id::text, 'invalido') as cmd_status_invalido
  from public.processo_checklist_item i
  join public.processo_importacao p on p.id = i.processo_id
 where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'geral_opcional' \gset
select throws_ok(:'cmd_status_invalido', 'P0001', null, '17 status invalido e recusado com CX010');

-- 18-21: sugestao de riscos sugere o que vale, ignora chave desconhecida e nao duplica
select is(public.sugerir_riscos_processo(p.id), 1, '18 sugere o risco de primeira compra')
  from public.processo_importacao p where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001';
select is((select count(*)::int from public.processo_risco r
            join public.processo_importacao p on p.id = r.processo_id
            join public.risco_catalogo c on c.id = r.risco_catalogo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and c.codigo = 'RSC-CK-1'
             and r.status::text = 'identificado'),
  1, '19 o risco sugerido fica identificado no processo');
select is((select count(*)::int from public.processo_risco r
            join public.processo_importacao p on p.id = r.processo_id
            join public.risco_catalogo c on c.id = r.risco_catalogo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001'
             and c.codigo in ('RSC-CK-2', 'RSC-CK-3')),
  0, '20 risco sem auditoria e chave desconhecida nao sao sugeridos');
select is(public.sugerir_riscos_processo(p.id), 0, '21 sugerir de novo nao duplica o risco')
  from public.processo_importacao p where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001';

-- 22: viewer nao sugere risco
select testes.entrar_como(:'u_viewer'::uuid);
select set_config('request.jwt.claim.sub', :'u_viewer', false);
select format('select public.sugerir_riscos_processo(%L::uuid)', p.id::text) as cmd_viewer_risco
  from public.processo_importacao p where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' \gset
select throws_ok(:'cmd_viewer_risco', '42501', null, '22 viewer nao sugere risco');
select testes.entrar_como(:'u_comprador'::uuid);
select set_config('request.jwt.claim.sub', :'u_comprador', false);

-- 23-24: recompra nao aplica condicao primeira_compra e item pendente que deixa de valer vira nao_se_aplica
update public.processo_importacao set tipo_compra = 'recompra'
 where tenant_id = :'emp_ck'::uuid and codigo = 'IMP-CK-0001';
select is(public.instanciar_checklist_etapa(p.id, p.etapa_id), 1, '23 recompra cria so o item de recompra')
  from public.processo_importacao p where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001';
select is((select i.status::text from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
            where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'primeira_compra'),
  'nao_se_aplica', '24 item pendente cuja condicao deixou de valer vira nao_se_aplica');
select is((select count(*)::int from public.processo_checklist_item i
            join public.processo_importacao p on p.id = i.processo_id
           where p.tenant_id = :'emp_ck'::uuid and p.codigo = 'IMP-CK-0001' and i.codigo = 'recompra' and i.status::text = 'pendente'),
  1, '25 recompra passa a valer e o item de recompra nasce pendente');

select * from finish();
rollback;