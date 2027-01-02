-- G19/G22: policies e grants de alerta e exposicao_cambial alinhados a matriz
-- (E151/E164). alerta: leitura todos da empresa, escrita so por funcao.
-- exposicao_cambial: le e escreve so financeiro e administrador; ninguem apaga.
begin;

create extension if not exists pgtap with schema extensions;

select plan(44);

-- ---------------------------------------------------------------------------
-- 1. Estrutura das policies e grants
-- ---------------------------------------------------------------------------
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='alerta'
                  and policyname='alerta_leitura' and cmd='SELECT'),
  '1 alerta tem policy de leitura');
select is((select count(*)::int from pg_policies where schemaname='public' and tablename='alerta'
            and permissive='PERMISSIVE' and cmd in ('INSERT','UPDATE','DELETE','ALL')), 0,
  '2 alerta nao tem policy de escrita direta');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='alerta'
                  and policyname='tenant_isolation_alerta' and permissive='RESTRICTIVE'),
  '3 alerta mantem a restritiva de empresa');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='exposicao_cambial'
                  and policyname='exposicao_cambial_leitura' and cmd='SELECT'),
  '4 exposicao_cambial tem policy de leitura');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='exposicao_cambial'
                  and policyname='exposicao_cambial_insercao' and cmd='INSERT'),
  '5 exposicao_cambial tem policy de insercao');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='exposicao_cambial'
                  and policyname='exposicao_cambial_alteracao' and cmd='UPDATE'),
  '6 exposicao_cambial tem policy de alteracao');
select is((select count(*)::int from pg_policies where schemaname='public' and tablename='exposicao_cambial'
            and permissive='PERMISSIVE' and cmd='ALL'), 0, '7 exposicao_cambial nao tem policy FOR ALL');
select is((select count(*)::int from pg_policies where schemaname='public' and tablename='exposicao_cambial'
            and permissive='PERMISSIVE' and cmd='DELETE'), 0, '8 exposicao_cambial nao tem policy de DELETE');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='exposicao_cambial'
                  and policyname='tenant_isolation_exposicao_cambial' and permissive='RESTRICTIVE'),
  '9 exposicao_cambial mantem a restritiva de empresa');

select ok(has_table_privilege('authenticated', 'public.alerta', 'select'), '10 authenticated le alerta');
select ok(not has_table_privilege('authenticated', 'public.alerta', 'insert'), '11 authenticated nao insere em alerta');
select ok(not has_table_privilege('authenticated', 'public.alerta', 'update'), '12 authenticated nao altera alerta');
select ok(not has_table_privilege('authenticated', 'public.alerta', 'delete'), '13 authenticated nao apaga alerta');
select ok(has_table_privilege('service_role', 'public.alerta', 'insert'), '14 service_role escreve em alerta');
select ok(not has_table_privilege('anon', 'public.alerta', 'select'), '15 anon nao le alerta');
select ok(has_table_privilege('authenticated', 'public.exposicao_cambial', 'select'), '16 authenticated le exposicao_cambial');
select ok(has_table_privilege('authenticated', 'public.exposicao_cambial', 'insert'), '17 authenticated insere exposicao_cambial');
select ok(has_table_privilege('authenticated', 'public.exposicao_cambial', 'update'), '18 authenticated altera exposicao_cambial');
select ok(not has_table_privilege('authenticated', 'public.exposicao_cambial', 'delete'), '19 authenticated nao apaga exposicao_cambial');
select ok(has_table_privilege('service_role', 'public.exposicao_cambial', 'delete'), '20 service_role apaga exposicao_cambial');
select ok(not has_table_privilege('anon', 'public.exposicao_cambial', 'select'), '21 anon nao le exposicao_cambial');

-- ---------------------------------------------------------------------------
-- 2. Fixtures
-- ---------------------------------------------------------------------------
select testes.criar_empresa('Grupo G19G22 Base') as emp_base \gset
select testes.criar_empresa('Grupo G19G22 Outro') as emp_outro \gset
select set_config('testes.g19g22_emp', :'emp_base', false);

select testes.criar_usuario('admin@g19g22.test', 'admin', :'emp_base') as u_admin \gset
select testes.criar_usuario('coord@g19g22.test', 'coordinator', :'emp_base') as u_coord \gset
select testes.criar_usuario('buyer@g19g22.test', 'buyer', :'emp_base') as u_buyer \gset
select testes.criar_usuario('finance@g19g22.test', 'finance', :'emp_base') as u_fin \gset
select testes.criar_usuario('diretor@g19g22.test', 'diretor', :'emp_base') as u_dir \gset
select testes.criar_usuario('assistente@g19g22.test', 'assistente', :'emp_base') as u_assist \gset
select testes.criar_usuario('viewer@g19g22.test', 'viewer', :'emp_base') as u_viewer \gset
select testes.criar_usuario('admin@g19g22.outro.test', 'admin', :'emp_outro') as u_outro \gset

insert into public.uf (codigo_ibge, sigla, nome, regiao)
values ('98', 'XY', 'Estado G19G22', 'Sudeste') on conflict (codigo_ibge) do nothing;
insert into public.moeda (codigo, nome)
values ('ZZZ', 'Moeda G19G22') on conflict (codigo) do nothing;
insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime, uf_id, cidade)
select :'emp_base'::uuid, :'emp_base'::uuid, 'Importadora G19G22 Ltda', '11222333000181',
       'lucro_real', u.id, 'Sao Paulo'
  from public.uf u where u.codigo_ibge = '98'
   and not exists (select 1 from public.empresa e where e.tenant_id = :'emp_base'::uuid);
select id as empresa_id from public.empresa where tenant_id = :'emp_base'::uuid limit 1 \gset
select id as moeda_id from public.moeda where codigo = 'ZZZ' \gset

insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
values ('ZY', 'ZYY', 'Pais G19G22', 'Country G19G22') on conflict (codigo_iso2) do nothing;
insert into public.incoterm (codigo, nome, frete_por_conta, seguro_por_conta, desembaraco_exportacao, transferencia_risco)
values ('ZYZ', 'Incoterm G19G22', 'vendedor', 'nenhum_obrigado', 'comprador', 'Na fabrica do vendedor')
on conflict (codigo) do nothing;
insert into public.kanban_etapa (tenant_id, codigo, nome, macrofase, ordem)
values (:'emp_base'::uuid, 'g19g22_etapa', 'Etapa G19G22', 'planejar', 98);
insert into public.processo_importacao (tenant_id, codigo, titulo, empresa_id, modalidade, pais_origem_id,
  modal, incoterm_id, etapa_id, moeda_id, responsavel_id, status)
select :'emp_base'::uuid, 'IMP-G19G22-0001', 'Processo G19G22', :'empresa_id'::uuid, 'direta', p.id, 'aereo',
       i.id, k.id, :'moeda_id'::uuid, :'u_coord'::uuid, 'ativo'
  from public.pais p, public.incoterm i, public.kanban_etapa k
 where p.codigo_iso2 = 'ZY' and i.codigo = 'ZYZ' and k.tenant_id = :'emp_base'::uuid and k.codigo = 'g19g22_etapa';
select id as proc_id from public.processo_importacao
 where tenant_id = :'emp_base'::uuid and codigo = 'IMP-G19G22-0001' \gset

insert into public.regra_alerta (tenant_id, codigo, nome, descricao_md, tipo, gatilho, severidade, ativo)
values (:'emp_base'::uuid, 'G19G22_TESTE_ALERTA', 'Regra G19G22', 'Teste', 'permanencia_em_etapa', 'agendado', 'media', true);

select public.abrir_alerta('G19G22_TESTE_ALERTA', 'processo_importacao', :'empresa_id'::uuid,
  :'proc_id'::uuid, 'etapa_g19g22', 'Alerta G22', 'Mensagem', '{}'::jsonb, null, null) as alerta_id \gset
select ok(:'alerta_id'::uuid is not null, '22 abrir_alerta grava alerta como definer');
select is((select count(*)::int from public.alerta where chave_dedup = 'G19G22_TESTE_ALERTA|processo_importacao:' || :'empresa_id' || '|etapa_g19g22'),
  1, '23 alerta visivel ao ser criado pela funcao');

select testes.entrar_como_servico();
insert into public.exposicao_cambial (tenant_id, data, empresa_id, moeda_id, valor_em_aberto, valor_protegido)
values (:'emp_base'::uuid, current_date, :'empresa_id'::uuid, :'moeda_id'::uuid, 1000, 100);
select testes.sair();

-- ---------------------------------------------------------------------------
-- 3. alerta: todos da empresa leem, ninguem escreve direto
-- ---------------------------------------------------------------------------
select testes.entrar_como(:'u_viewer'::uuid);
select is((select count(*)::int from public.alerta where chave_dedup like 'G19G22_TESTE_ALERTA|%'), 1, '24 leitor le o alerta');
select testes.sair();
select testes.entrar_como(:'u_assist'::uuid);
select is((select count(*)::int from public.alerta where chave_dedup like 'G19G22_TESTE_ALERTA|%'), 1, '25 assistente le o alerta');
select testes.sair();
select testes.entrar_como(:'u_buyer'::uuid);
select is((select count(*)::int from public.alerta where chave_dedup like 'G19G22_TESTE_ALERTA|%'), 1, '26 comprador le o alerta');
select testes.sair();
select testes.entrar_como(:'u_outro'::uuid);
select is((select count(*)::int from public.alerta where chave_dedup like 'G19G22_TESTE_ALERTA|%'), 0, '27 outro grupo nao ve o alerta');
select testes.sair();

select testes.entrar_como(:'u_admin'::uuid);
select throws_ok(
  $ins$ insert into public.alerta (tenant_id, regra_id, entidade_tipo, entidade_id, severidade, titulo, mensagem, dados, chave_dedup, status)
        select current_setting('testes.g19g22_emp')::uuid, r.id, 'processo_importacao', gen_random_uuid(), 'media', 'Fraude', 'Msg', '{}'::jsonb, 'G19G22_DIRETO_1', 'aberto'
          from public.regra_alerta r where r.codigo = 'G19G22_TESTE_ALERTA' $ins$,
  '42501', null, '28 authenticated (admin) nao insere alerta direto');
select throws_ok(
  $del$ delete from public.alerta where chave_dedup like 'G19G22_TESTE_ALERTA|%' $del$,
  '42501', null, '29 authenticated (admin) nao apaga alerta direto');
select testes.sair();

select testes.entrar_como_servico();
select lives_ok(
  $ins$ insert into public.alerta (tenant_id, regra_id, entidade_tipo, entidade_id, severidade, titulo, mensagem, dados, chave_dedup, status)
        select current_setting('testes.g19g22_emp')::uuid, r.id, 'processo_importacao', gen_random_uuid(), 'media', 'Servico', 'Msg', '{}'::jsonb, 'G19G22_DIRETO_SERVICO', 'aberto'
          from public.regra_alerta r where r.codigo = 'G19G22_TESTE_ALERTA' $ins$,
  '30 service_role insere alerta direto');
select testes.sair();

-- ---------------------------------------------------------------------------
-- 4. exposicao_cambial: leitura e escrita so financeiro/admin
-- ---------------------------------------------------------------------------
select testes.entrar_como(:'u_viewer'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 0, '31 leitor nao le exposicao_cambial');
select testes.sair();
select testes.entrar_como(:'u_assist'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 0, '32 assistente nao le exposicao_cambial');
select testes.sair();
select testes.entrar_como(:'u_buyer'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 1, '33 comprador le exposicao_cambial');
select testes.sair();
select testes.entrar_como(:'u_coord'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 1, '34 coordenador le exposicao_cambial');
select testes.sair();
select testes.entrar_como(:'u_fin'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 1, '35 financeiro le exposicao_cambial');
select testes.sair();
select testes.entrar_como(:'u_dir'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 1, '36 diretor le exposicao_cambial');
select testes.sair();
select testes.entrar_como(:'u_admin'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 1, '37 administrador le exposicao_cambial');
select testes.sair();
select testes.entrar_como(:'u_outro'::uuid);
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 0, '38 administrador de outro grupo nao le exposicao_cambial');
select testes.sair();

select testes.entrar_como(:'u_buyer'::uuid);
select throws_ok(
  $ins$ insert into public.exposicao_cambial (tenant_id, data, empresa_id, moeda_id, valor_em_aberto, valor_protegido)
        values (current_setting('testes.g19g22_emp')::uuid, current_date + 1,
                (select id from public.empresa where tenant_id = current_setting('testes.g19g22_emp')::uuid limit 1),
                (select id from public.moeda where codigo = 'ZZZ'), 10, 0) $ins$,
  '42501', null, '39 comprador nao insere exposicao_cambial');
select testes.sair();

select testes.entrar_como(:'u_fin'::uuid);
select lives_ok(
  $ins$ insert into public.exposicao_cambial (tenant_id, data, empresa_id, moeda_id, valor_em_aberto, valor_protegido)
        values (current_setting('testes.g19g22_emp')::uuid, current_date + 1, (select id from public.empresa where tenant_id = current_setting('testes.g19g22_emp')::uuid limit 1),
                (select id from public.moeda where codigo = 'ZZZ'), 500, 0) $ins$,
  '40 financeiro insere exposicao_cambial');
select is((select count(*)::int from public.exposicao_cambial where data = current_date + 1), 1, '41 financeiro ve a linha que inseriu');
update public.exposicao_cambial set valor_protegido = 50 where data = current_date + 1;
select is((select valor_protegido from public.exposicao_cambial where data = current_date + 1), 50.00, '42 financeiro altera exposicao_cambial');
select testes.sair();

select testes.entrar_como(:'u_viewer'::uuid);
select throws_ok(
  $del$ delete from public.exposicao_cambial where data = current_date + 1 $del$,
  '42501', null, '43 leitor nao apaga exposicao_cambial');
select testes.sair();

select testes.entrar_como_servico();
select is((select count(*)::int from public.exposicao_cambial where empresa_id = :'empresa_id'::uuid), 2, '44 service_role le todas as linhas de exposicao');
select testes.sair();

select * from finish();
rollback;