-- E191 (fatia): abrir_alerta, ciclo de vida do alerta (reconhecer, resolver,
-- atribuir, adiar, converter em ocorrencia), rotina_atualizar_exposicao_cambial
-- e rotina_limpar_infra.
--
-- Nao cobre avaliar_regra_alerta, rotina_avaliar_alertas, testar_regra_alerta,
-- os gatilhos de evento nem a fila de notificacoes (fora desta fatia).
begin;

create extension if not exists pgtap with schema extensions;

select plan(89);

-- ---------------------------------------------------------------------------
-- 1. Fixtures basicas (empresa, empresa de outro grupo, catalogo)
-- ---------------------------------------------------------------------------
select testes.criar_empresa('Grupo E191 Base') as emp_base \gset
select testes.criar_empresa('Grupo E191 Outro') as emp_outro \gset
select set_config('testes.e191_emp', :'emp_base', false);

select testes.criar_usuario('admin@e191.test', 'admin', :'emp_base') as u_admin \gset
select testes.criar_usuario('coord@e191.test', 'coordinator', :'emp_base') as u_coord \gset
select testes.criar_usuario('buyer@e191.test', 'buyer', :'emp_base') as u_buyer \gset
select testes.criar_usuario('finance@e191.test', 'finance', :'emp_base') as u_fin \gset
select testes.criar_usuario('diretor@e191.test', 'diretor', :'emp_base') as u_dir \gset
select testes.criar_usuario('viewer@e191.test', 'viewer', :'emp_base') as u_viewer \gset
select testes.criar_usuario('outro@e191.test', 'admin', :'emp_outro') as u_outro \gset

-- catalogo global pode ja existir (banco local acumula execucoes); so cria se faltar.
insert into public.uf (codigo_ibge, sigla, nome, regiao)
values ('99', 'XX', 'Estado do Teste', 'Sudeste')
on conflict (codigo_ibge) do nothing;

insert into public.moeda (codigo, nome)
values ('TST', 'Moeda do teste')
on conflict (codigo) do nothing;

insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
values ('ZZ', 'ZZZ', 'Pais do Teste', 'Test Country')
on conflict (codigo_iso2) do nothing;

insert into public.incoterm (codigo, nome, frete_por_conta, seguro_por_conta, desembaraco_exportacao, transferencia_risco)
values ('TST', 'Teste', 'vendedor', 'nenhum_obrigado', 'comprador', 'Na fabrica do vendedor')
on conflict (codigo) do nothing;

insert into public.empresa (tenant_id, empresa_tenant_id, razao_social, cnpj, regime, uf_id, cidade)
select :'emp_base'::uuid, :'emp_base'::uuid, 'Importadora E191 Ltda', '11222333000181',
       'lucro_real', u.id, 'Sao Paulo'
  from public.uf u where u.codigo_ibge = '99'
   and not exists (select 1 from public.empresa e where e.tenant_id = :'emp_base'::uuid);

insert into public.kanban_etapa (tenant_id, codigo, nome, macrofase, ordem)
values (:'emp_base'::uuid, 'e191_etapa_' || substr(:'emp_base', 1, 8), 'Etapa E191', 'planejar', 99);

insert into public.processo_importacao (tenant_id, codigo, titulo, empresa_id, modalidade, pais_origem_id,
  modal, incoterm_id, etapa_id, moeda_id, responsavel_id, status)
select :'emp_base'::uuid, 'IMP-E191-0001', 'Processo E191', e.id, 'direta', p.id, 'aereo', i.id, k.id, m.id,
       :'u_coord'::uuid, 'ativo'
  from public.empresa e, public.pais p, public.incoterm i, public.kanban_etapa k, public.moeda m
 where e.tenant_id = :'emp_base'::uuid and p.codigo_iso2 = 'ZZ' and i.codigo = 'TST'
   and k.tenant_id = :'emp_base'::uuid and m.codigo = 'TST';
select id as proc_id, empresa_id as emp_id_emp from public.processo_importacao
 where tenant_id = :'emp_base'::uuid and codigo = 'IMP-E191-0001' \gset

-- regras proprias (codigo e unico global): nao colidem com o seed da E217.
insert into public.regra_alerta (tenant_id, codigo, nome, descricao_md, tipo, gatilho, severidade, ativo)
values
  (:'emp_base'::uuid, 'E191_TESTE_ABERTO', 'Regra teste E191', 'Teste', 'permanencia_em_etapa', 'agendado', 'media', true);
insert into public.regra_alerta (tenant_id, codigo, nome, descricao_md, tipo, gatilho, severidade, ativo, cria_ocorrencia)
values
  (:'emp_base'::uuid, 'E191_TESTE_OCORRENCIA', 'Regra teste com ocorrencia', 'Teste', 'permanencia_em_etapa', 'agendado', 'alta', true, true);
insert into public.regra_alerta (tenant_id, codigo, nome, descricao_md, tipo, gatilho, severidade, ativo)
values
  (:'emp_base'::uuid, 'E191_DADO_BANCARIO', 'Conta alterada', 'Teste', 'conformidade', 'evento', 'alta', true);

-- ---------------------------------------------------------------------------
-- 2. Grants: abrir_alerta e rotinas so por servico
-- ---------------------------------------------------------------------------
select ok(not has_function_privilege('authenticated', 'public.abrir_alerta(text,text,uuid,uuid,text,text,text,jsonb,timestamptz,text)', 'execute'),
  '2 abrir_alerta nao e executavel por authenticated');
select ok(has_function_privilege('service_role', 'public.abrir_alerta(text,text,uuid,uuid,text,text,text,jsonb,timestamptz,text)', 'execute'),
  '3 abrir_alerta e executavel por service_role');
select ok(not has_function_privilege('anon', 'public.reconhecer_alerta(uuid)', 'execute'), '4 anon nao reconhece');
select ok(not has_function_privilege('authenticated', 'public.rotina_limpar_infra()', 'execute'), '5 authenticated nao roda limpeza de infra');
select ok(not has_function_privilege('authenticated', 'public.rotina_atualizar_exposicao_cambial()', 'execute'), '6 authenticated nao roda exposicao cambial');
select ok(has_function_privilege('service_role', 'public.rotina_atualizar_exposicao_cambial()', 'execute'), '7 service_role roda exposicao cambial');

-- ---------------------------------------------------------------------------
-- 3. abrir_alerta
-- ---------------------------------------------------------------------------
select is(public.abrir_alerta('NAO_EXISTE_E191', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, null, null, null, null, null, null),
  null::uuid, '8 abrir_alerta sem regra devolve nulo');

select public.abrir_alerta('E191_TESTE_ABERTO', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, 'etapa', 'Titulo alerta', 'Mensagem', '{}'::jsonb, now() + interval '2 days', null) as alerta_aberto_id \gset
select is(:'alerta_aberto_id'::uuid,
  (select id from public.alerta where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa'),
  '9 abrir_alerta cria o alerta e devolve o id');

select is((select count(*)::int from public.alerta where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa'),
  1, '10 alerta gravado uma vez');
select is((select status::text from public.alerta where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa'),
  'aberto', '11 alerta nasce aberto');
select is((select severidade::text from public.alerta where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa'),
  'media', '12 sem severidade informada usa a da regra');
select is((select responsavel_id from public.alerta where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa'),
  :'u_coord'::uuid, '13 alerta herda o responsavel do processo');
select is((select count(*)::int from public.ocorrencia where processo_id = :'proc_id'::uuid),
  0, '14 regra sem cria_ocorrencia nao abre ocorrencia');

select public.abrir_alerta('E191_TESTE_ABERTO', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, 'etapa', 'Titulo alerta', 'Mensagem', '{}'::jsonb, null, null) as alerta_aberto_repetido \gset
select is(:'alerta_aberto_repetido'::uuid,
  (select id from public.alerta where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa'),
  '15 chamada repetida devolve o mesmo alerta');
select is((select count(*)::int from public.alerta where chave_dedup like 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '%'),
  1, '16 chamada repetida nao duplica');
select public.abrir_alerta('E191_TESTE_ABERTO', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, 'etapa2', 'Outro limiar', 'Msg', '{}'::jsonb, null, null) as alerta_etapa2 \gset
select isnt(:'alerta_etapa2'::uuid,
  (select id from public.alerta where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa'),
  '17 limiar diferente cria outro alerta');

select public.abrir_alerta('E191_TESTE_OCORRENCIA', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, 'limiar_a', 'Alerta com ocorrencia', 'Descricao', '{}'::jsonb, null, null) as alerta_ocorr_id \gset
select is(:'alerta_ocorr_id'::uuid,
  (select id from public.alerta where chave_dedup = 'E191_TESTE_OCORRENCIA|processo_importacao:' || :'proc_id' || '|limiar_a'),
  '18 alerta de regra com cria_ocorrencia e criado');
select is((select count(*)::int from public.ocorrencia where processo_id = :'proc_id'::uuid and detectada_por = 'regra'),
  1, '19 regra com cria_ocorrencia abre uma ocorrencia');
select is((select o.tipo::text from public.alerta a join public.ocorrencia o on o.id = a.ocorrencia_id
            where a.chave_dedup = 'E191_TESTE_OCORRENCIA|processo_importacao:' || :'proc_id' || '|limiar_a'),
  'outro', '20 codigo sem mapeamento vira ocorrencia outro');
select is((select o.severidade::text from public.alerta a join public.ocorrencia o on o.id = a.ocorrencia_id
            where a.chave_dedup = 'E191_TESTE_OCORRENCIA|processo_importacao:' || :'proc_id' || '|limiar_a'),
  'alta', '21 ocorrencia herda a severidade do alerta');
select matches((select o.codigo from public.alerta a join public.ocorrencia o on o.id = a.ocorrencia_id
              where a.chave_dedup = 'E191_TESTE_OCORRENCIA|processo_importacao:' || :'proc_id' || '|limiar_a'),
  '^OCO-', '22 ocorrencia recebe codigo gerado');
select is((select a.ocorrencia_id from public.alerta a where a.chave_dedup = 'E191_TESTE_OCORRENCIA|processo_importacao:' || :'proc_id' || '|limiar_a'),
  (select id from public.ocorrencia where processo_id = :'proc_id'::uuid and detectada_por = 'regra'),
  '23 alerta fica ligado a ocorrencia');

select public.abrir_alerta('E191_TESTE_OCORRENCIA', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, 'limiar_a', 'Alerta com ocorrencia', 'Descricao', '{}'::jsonb, null, null) as alerta_ocorr_repetido \gset
select is(:'alerta_ocorr_repetido'::uuid,
  (select id from public.alerta where chave_dedup = 'E191_TESTE_OCORRENCIA|processo_importacao:' || :'proc_id' || '|limiar_a'),
  '24 repeticao do alerta com ocorrencia devolve o mesmo');
select is((select count(*)::int from public.ocorrencia where processo_id = :'proc_id'::uuid and detectada_por = 'regra'),
  1, '25 repeticao nao cria segunda ocorrencia');

select is((select public.comex_tipo_ocorrencia_do_alerta('CANAL_NAO_VERDE', 'vermelho')::text),
  'canal_vermelho', '26 tipo de ocorrencia mapeia canal vermelho');
select is((select public.comex_tipo_ocorrencia_do_alerta('FREE_TIME_VENCIDO', null)::text),
  'demurrage', '27 tipo de ocorrencia mapeia free time vencido');

-- ---------------------------------------------------------------------------
-- 4. Ciclo de vida: reconhecer, atribuir, adiar, resolver
-- ---------------------------------------------------------------------------
select id as alerta_aberto from public.alerta
 where chave_dedup = 'E191_TESTE_ABERTO|processo_importacao:' || :'proc_id' || '|etapa' \gset

select testes.entrar_como(:'u_viewer'::uuid);
select throws_ok(format('select public.reconhecer_alerta(%L::uuid)', :'alerta_aberto'),
  '42501', null, '28 leitor nao reconhece alerta');
select testes.sair();

select testes.entrar_como(:'u_buyer'::uuid);
select lives_ok(format('select public.reconhecer_alerta(%L::uuid)', :'alerta_aberto'),
  '29 comprador reconhece alerta');
select is((select status::text from public.alerta where id = :'alerta_aberto'::uuid),
  'reconhecido', '30 alerta fica reconhecido');
select is((select reconhecido_por from public.alerta where id = :'alerta_aberto'::uuid),
  :'u_buyer'::uuid, '31 reconhecido_por guarda quem reconheceu');
select ok((select reconhecido_em is not null from public.alerta where id = :'alerta_aberto'::uuid),
  '32 reconhecido_em preenchido');
select lives_ok(format('select public.reconhecer_alerta(%L::uuid)', :'alerta_aberto'),
  '33 reconhecer de novo nao falha');
select is((select reconhecido_por from public.alerta where id = :'alerta_aberto'::uuid),
  :'u_buyer'::uuid, '34 reconhecer de novo nao muda quem reconheceu');
select testes.sair();

select testes.entrar_como(:'u_outro'::uuid);
select throws_ok(format('select public.reconhecer_alerta(%L::uuid)', :'alerta_aberto'),
  'P0001', null, '35 usuario de outro grupo nao ve o alerta');
select testes.sair();

select testes.entrar_como(:'u_coord'::uuid);
select lives_ok(format('select public.atribuir_alerta(%L::uuid, %L::uuid)', :'alerta_aberto', :'u_fin'),
  '36 coordenador atribui responsavel');
select is((select responsavel_id from public.alerta where id = :'alerta_aberto'::uuid),
  :'u_fin'::uuid, '37 responsavel gravado');
select is((select status::text from public.alerta where id = :'alerta_aberto'::uuid),
  'reconhecido', '38 atribuir nao muda o status');
select throws_ok(format('select public.atribuir_alerta(%L::uuid, %L::uuid)', :'alerta_aberto', :'u_outro'),
  'P0001', null, '39 responsavel de outra empresa e recusado');
select testes.sair();

select testes.entrar_como(:'u_buyer'::uuid);
select throws_ok(format('select public.adiar_alerta(%L::uuid, current_date, %L)', :'alerta_aberto', 'motivo'),
  'P0001', null, '40 adiar para hoje e recusado');
select throws_ok(format('select public.adiar_alerta(%L::uuid, current_date + 1, %L)', :'alerta_aberto', '   '),
  'P0001', null, '41 adiar sem motivo e recusado');
select lives_ok(format('select public.adiar_alerta(%L::uuid, current_date + 2, %L)', :'alerta_aberto', 'aguardando retorno'),
  '42 adiar alerta nao critico e aceito');
select is((select adiado_ate from public.alerta where id = :'alerta_aberto'::uuid),
  current_date + 2, '43 adiado_ate gravado');
select is((select motivo_adiamento from public.alerta where id = :'alerta_aberto'::uuid),
  'aguardando retorno', '44 motivo do adiamento gravado');
select testes.sair();

-- alerta critico: comprador nao adia; coordenador ate 3 dias; 4 dias recusado
select testes.entrar_como_servico();
select public.abrir_alerta('E191_TESTE_ABERTO', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, 'critico', 'Alerta critico', 'Msg', '{}'::jsonb, null, 'critica') as alerta_critico \gset
select testes.sair();

select testes.entrar_como(:'u_buyer'::uuid);
select throws_ok(format('select public.adiar_alerta(%L::uuid, current_date + 1, %L)', :'alerta_critico', 'motivo'),
  'P0001', null, '45 comprador nao adia alerta critico');
select testes.sair();

select testes.entrar_como(:'u_coord'::uuid);
select throws_ok(format('select public.adiar_alerta(%L::uuid, current_date + 4, %L)', :'alerta_critico', 'motivo'),
  'P0001', null, '46 critico nao adia mais de 3 dias');
select lives_ok(format('select public.adiar_alerta(%L::uuid, current_date + 3, %L)', :'alerta_critico', 'retorno do banco'),
  '47 coordenador adia critico ate 3 dias');
select testes.sair();

select testes.entrar_como(:'u_dir'::uuid);
select lives_ok(format('select public.adiar_alerta(%L::uuid, current_date + 1, %L)', :'alerta_critico', 'diretoria'),
  '48 diretor adia critico');
select testes.sair();

-- resolver: texto obrigatorio, leitor nao resolve
select testes.entrar_como(:'u_buyer'::uuid);
select throws_ok(format('select public.resolver_alerta(%L::uuid, %L)', :'alerta_aberto', '   '),
  'P0001', null, '49 resolver sem texto e recusado');
select ok((select position('CX110' in coalesce(pg_get_functiondef('public.resolver_alerta(uuid,text)'::regprocedure), '')) > 0),
  '50 CX110 citado em resolver_alerta');
select testes.sair();

select testes.entrar_como(:'u_viewer'::uuid);
select throws_ok(format('select public.resolver_alerta(%L::uuid, %L)', :'alerta_aberto', 'resolvido'),
  '42501', null, '51 leitor nao resolve alerta');
select testes.sair();

select testes.entrar_como(:'u_coord'::uuid);
select lives_ok(format('select public.resolver_alerta(%L::uuid, %L)', :'alerta_aberto', 'cliente confirmou'),
  '52 coordenador resolve alerta reconhecido');
select is((select status::text from public.alerta where id = :'alerta_aberto'::uuid),
  'resolvido', '53 alerta fica resolvido');
select is((select resolucao from public.alerta where id = :'alerta_aberto'::uuid),
  'cliente confirmou', '54 resolucao gravada');
select ok((select resolvido_em is not null from public.alerta where id = :'alerta_aberto'::uuid),
  '55 resolvido_em preenchido');
select lives_ok(format('select public.resolver_alerta(%L::uuid, %L)', :'alerta_aberto', 'de novo'),
  '56 resolver ja resolvido nao falha');
select is((select resolucao from public.alerta where id = :'alerta_aberto'::uuid),
  'cliente confirmou', '57 resolver ja resolvido nao sobrescreve');
select testes.sair();

-- conta bancaria alterada so resolve verificada
select testes.entrar_como_servico();
insert into public.fornecedor_exterior (tenant_id, codigo, nome_en, pais_id, origem)
select :'emp_base'::uuid, 'FORN-E191-1', 'Fornecedor E191', p.id, 'indicacao'
  from public.pais p where p.codigo_iso2 = 'ZZ';
select id as forn_id from public.fornecedor_exterior where tenant_id = :'emp_base'::uuid and codigo = 'FORN-E191-1' \gset
insert into public.fornecedor_dado_bancario (tenant_id, fornecedor_id, beneficiario, beneficiario_confere_razao_social,
  banco, swift, pais_banco_id, conta, conta_iv, conta_algoritmo, conta_hash, moeda_id, verificado, ativo, alterado_por, created_by, updated_by)
select :'emp_base'::uuid, f.id, 'Fornecedor E191', true, 'Banco Teste', 'TESTSWIFT', p.id, '123456',
  'iv-teste-e191', 'aes256', 'hash-teste-e191', m.id, false, true, :'u_admin'::uuid, :'u_admin'::uuid, :'u_admin'::uuid
  from public.fornecedor_exterior f, public.pais p, public.moeda m
 where f.id = :'forn_id'::uuid and p.codigo_iso2 = 'ZZ' and m.codigo = 'TST';
select id as dado_id from public.fornecedor_dado_bancario where tenant_id = :'emp_base'::uuid and fornecedor_id = :'forn_id'::uuid \gset
select public.abrir_alerta('E191_DADO_BANCARIO', 'fornecedor_dado_bancario', :'dado_id'::uuid, null, null, 'Conta mudou', 'Confira', '{}'::jsonb, null, null) as alerta_conta \gset
select testes.sair();

select testes.entrar_como(:'u_coord'::uuid);
select throws_ok(format('select public.resolver_alerta(%L::uuid, %L)', :'alerta_conta', 'conferido'),
  'P0001', null, '58 alerta de conta alterada nao resolve sem verificacao');
select testes.sair();

-- verifica a conta
update public.fornecedor_dado_bancario
   set verificado = true, verificado_por = :'u_fin'::uuid, verificado_em = now(), metodo_verificacao = 'ligacao_numero_conhecido'
 where id = :'dado_id'::uuid;

select testes.entrar_como(:'u_coord'::uuid);
select lives_ok(format('select public.resolver_alerta(%L::uuid, %L)', :'alerta_conta', 'conta verificada por telefone'),
  '59 alerta de conta alterada resolve apos verificacao');
select is((select status::text from public.alerta where id = :'alerta_conta'::uuid),
  'resolvido', '60 alerta de conta alterada fica resolvido');
select testes.sair();

-- alterar a conta com UPDATE: o gatilho registrar_alteracao_dado_bancario() precisa
-- gravar o alerta com severidade do dominio e regra_id resolvido (corrigido no 0a)
update public.fornecedor_dado_bancario
   set conta = '654321', conta_hash = 'hash-teste-e191-2', updated_by = :'u_admin'::uuid
 where id = :'dado_id'::uuid;
select is((select count(*)::int from public.alerta where entidade_tipo = 'fornecedor_dado_bancario'
   and entidade_id = :'dado_id'::uuid and chave_dedup like 'DADO_BANCARIO_ALTERADO:%'), 1,
  '60a alteracao de conta gera exatamente 1 alerta DADO_BANCARIO_ALTERADO');
select is((select a.severidade::text from public.alerta a
   where a.entidade_tipo = 'fornecedor_dado_bancario' and a.entidade_id = :'dado_id'::uuid
     and a.chave_dedup like 'DADO_BANCARIO_ALTERADO:%' limit 1), 'critica',
  '60b alerta de conta alterada usa severidade do dominio (critica da regra)');
select is((select g.codigo from public.alerta a join public.regra_alerta g on g.id = a.regra_id
   where a.entidade_tipo = 'fornecedor_dado_bancario' and a.entidade_id = :'dado_id'::uuid
     and a.chave_dedup like 'DADO_BANCARIO_ALTERADO:%' limit 1), 'DADO_BANCARIO_ALTERADO',
  '60c alerta de conta alterada tem regra_id da regra DADO_BANCARIO_ALTERADO');
select is((select verificado from public.fornecedor_dado_bancario where id = :'dado_id'::uuid), false,
  '60d alteracao de conta desverifica o dado bancario');

-- ---------------------------------------------------------------------------
-- 5. Converter alerta em ocorrencia
-- ---------------------------------------------------------------------------
select testes.entrar_como_servico();
select public.abrir_alerta('E191_TESTE_ABERTO', 'fornecedor_dado_bancario', :'dado_id'::uuid, null, 'sem_proc', 'Sem processo', 'Msg', '{}'::jsonb, null, null) as alerta_sem_proc \gset
select public.abrir_alerta('E191_TESTE_ABERTO', 'processo_importacao', :'proc_id'::uuid, :'proc_id'::uuid, 'converter', 'Converter', 'Msg conversao', '{}'::jsonb, null, null) as alerta_conv \gset
select testes.sair();

select testes.entrar_como(:'u_viewer'::uuid);
select throws_ok(format('select public.converter_alerta_em_ocorrencia(%L::uuid)', :'alerta_conv'),
  '42501', null, '61 leitor nao converte alerta');
select testes.sair();

select testes.entrar_como(:'u_buyer'::uuid);
select throws_ok(format('select public.converter_alerta_em_ocorrencia(%L::uuid)', :'alerta_sem_proc'),
  'P0001', null, '62 alerta sem processo nao vira ocorrencia');
select public.converter_alerta_em_ocorrencia(:'alerta_conv'::uuid) as ocorr_conv_id \gset
select is(:'ocorr_conv_id'::uuid,
  (select ocorrencia_id from public.alerta where id = :'alerta_conv'::uuid),
  '63 conversao devolve o id da ocorrencia ligada');
select is((select status::text from public.alerta where id = :'alerta_conv'::uuid),
  'em_tratamento', '64 alerta convertido passa a em_tratamento');
select is((select o.detectada_por from public.alerta a join public.ocorrencia o on o.id = a.ocorrencia_id
            where a.id = :'alerta_conv'::uuid),
  'regra', '65 ocorrencia convertida registra detectada_por regra');
select public.converter_alerta_em_ocorrencia(:'alerta_conv'::uuid) as ocorr_conv_repetida \gset
select is(:'ocorr_conv_repetida'::uuid,
  (select ocorrencia_id from public.alerta where id = :'alerta_conv'::uuid),
  '66 converter de novo devolve a mesma ocorrencia');
select is((select count(*)::int from public.ocorrencia where processo_id = :'proc_id'::uuid),
  2, '67 converter de novo nao duplica ocorrencia');
select testes.sair();

-- ---------------------------------------------------------------------------
-- 6. rotina_atualizar_exposicao_cambial
-- ---------------------------------------------------------------------------
-- pagamentos do processo: previsto 100 e a_liberar 50 entram; enviado 30 e cancelado 20 ficam fora.
insert into public.pagamento_exterior (tenant_id, processo_id, fornecedor_id, tipo, valor, moeda_id, status)
select :'emp_base'::uuid, :'proc_id'::uuid, f.id, 'parcela', 100, m.id, 'previsto'
  from public.fornecedor_exterior f, public.moeda m
 where f.id = :'forn_id'::uuid and m.codigo = 'TST';

insert into public.pagamento_exterior (tenant_id, processo_id, fornecedor_id, tipo, valor, moeda_id, status)
select :'emp_base'::uuid, :'proc_id'::uuid, f.id, 'parcela', 50, m.id, 'a_liberar'
  from public.fornecedor_exterior f, public.moeda m
 where f.id = :'forn_id'::uuid and m.codigo = 'TST';

insert into public.pagamento_exterior (tenant_id, processo_id, fornecedor_id, tipo, valor, moeda_id, status, segundo_aprovado_em)
select :'emp_base'::uuid, :'proc_id'::uuid, f.id, 'parcela', 30, m.id, 'enviado', now()
  from public.fornecedor_exterior f, public.moeda m
 where f.id = :'forn_id'::uuid and m.codigo = 'TST';

insert into public.pagamento_exterior (tenant_id, processo_id, fornecedor_id, tipo, valor, moeda_id, status)
select :'emp_base'::uuid, :'proc_id'::uuid, f.id, 'parcela', 20, m.id, 'cancelado'
  from public.fornecedor_exterior f, public.moeda m
 where f.id = :'forn_id'::uuid and m.codigo = 'TST';

update public.processo_importacao set taxa_cambio_prevista = 5.20 where id = :'proc_id'::uuid;

-- cotacoes PTAX: dia anterior = 5.00 (fechamento); dia futuro nao conta.
insert into public.cotacao_moeda (moeda_id, data, taxa_compra, taxa_venda, tipo_boletim, fonte)
select m.id, (now() at time zone 'America/Sao_Paulo')::date - 1, 4.99, 5.00, 'fechamento', 'bcb_ptax'
  from public.moeda m where m.codigo = 'TST';
insert into public.cotacao_moeda (moeda_id, data, taxa_compra, taxa_venda, tipo_boletim, fonte)
select m.id, (now() at time zone 'America/Sao_Paulo')::date + 1, 9.99, 10.00, 'fechamento', 'bcb_ptax'
  from public.moeda m where m.codigo = 'TST';

select testes.entrar_como_servico();
select lives_ok($$ select public.rotina_atualizar_exposicao_cambial() $$, '68 rotina de exposicao roda');
select testes.sair();

select is((select valor_em_aberto from public.exposicao_cambial
            where empresa_id = :'emp_id_emp'::uuid
              and moeda_id = (select id from public.moeda where codigo = 'TST')
              and data = (now() at time zone 'America/Sao_Paulo')::date),
  150.00, '69 valor em aberto soma nao enviados nem cancelados (100 + 50)');
select is((select taxa_media_orcada from public.exposicao_cambial
            where empresa_id = :'emp_id_emp'::uuid
              and moeda_id = (select id from public.moeda where codigo = 'TST')
              and data = (now() at time zone 'America/Sao_Paulo')::date),
  5.200000, '70 taxa media orcada = taxa prevista ponderada');
select is((select taxa_do_dia from public.exposicao_cambial
            where empresa_id = :'emp_id_emp'::uuid
              and moeda_id = (select id from public.moeda where codigo = 'TST')
              and data = (now() at time zone 'America/Sao_Paulo')::date),
  5.000000, '71 taxa do dia e a ultima PTAX de fechamento ate hoje');

-- rodar de novo nao duplica (on conflict do update) e atualiza o valor
insert into public.pagamento_exterior (tenant_id, processo_id, fornecedor_id, tipo, valor, moeda_id, status)
select :'emp_base'::uuid, :'proc_id'::uuid, f.id, 'parcela', 25, m.id, 'aguardando_segunda_aprovacao'
  from public.fornecedor_exterior f, public.moeda m
 where f.id = :'forn_id'::uuid and m.codigo = 'TST';

select testes.entrar_como_servico();
select lives_ok($$ select public.rotina_atualizar_exposicao_cambial() $$, '72 rotina de exposicao roda de novo');
select testes.sair();

select is((select count(*)::int from public.exposicao_cambial
            where empresa_id = :'emp_id_emp'::uuid
              and moeda_id = (select id from public.moeda where codigo = 'TST')
              and data = (now() at time zone 'America/Sao_Paulo')::date),
  1, '73 rodar de novo nao duplica a linha do dia');
select is((select valor_em_aberto from public.exposicao_cambial
            where empresa_id = :'emp_id_emp'::uuid
              and moeda_id = (select id from public.moeda where codigo = 'TST')
              and data = (now() at time zone 'America/Sao_Paulo')::date),
  175.00, '74 rodar de novo atualiza o valor em aberto (150 + 25)');

-- ---------------------------------------------------------------------------
-- 7. rotina_limpar_infra
-- ---------------------------------------------------------------------------
select testes.entrar_como_servico();
insert into public.fonte_dados (codigo, nome, categoria, tipo, paga, ativa)
values ('e191_fonte_limpeza', 'Fonte E191 limpeza', 'embarques', 'arquivo', false, true)
  on conflict (codigo) do nothing;
select id as fonte_id from public.fonte_dados where codigo = 'e191_fonte_limpeza' \gset

insert into public.fonte_execucao (tenant_id, fonte_id, gatilho, situacao, concluida_em)
values (:'emp_base'::uuid, :'fonte_id'::uuid, 'manual', 'concluida', now());
select id as exec_id from public.fonte_execucao where tenant_id = :'emp_base'::uuid and fonte_id = :'fonte_id'::uuid order by created_at desc limit 1 \gset

-- itens brutos: grupo 'ext' tem 3 processados antigos (dois > 180d, um < 180d) e 1 nao processado antigo;
-- o mais novo de cada grupo fica sempre. grupo 'unico' tem 1 processado com 200 dias (fica).
insert into public.fonte_item_bruto (organization_id, fonte_id, execucao_id, tipo_item, id_externo, hash_conteudo, payload, recebido_em, processado_em)
select t.organization_id, :'fonte_id'::uuid, :'exec_id'::uuid, 'embarque', 'ext',
       encode(sha256(convert_to('e191-bruto-velho-1', 'UTF8')), 'hex'), '{}'::jsonb,
       now() - interval '400 days', now() - interval '400 days'
  from public.tenants t where t.id = :'emp_base'::uuid;
insert into public.fonte_item_bruto (organization_id, fonte_id, execucao_id, tipo_item, id_externo, hash_conteudo, payload, recebido_em, processado_em)
select t.organization_id, :'fonte_id'::uuid, :'exec_id'::uuid, 'embarque', 'ext',
       encode(sha256(convert_to('e191-bruto-velho-2', 'UTF8')), 'hex'), '{}'::jsonb,
       now() - interval '300 days', now() - interval '300 days'
  from public.tenants t where t.id = :'emp_base'::uuid;
insert into public.fonte_item_bruto (organization_id, fonte_id, execucao_id, tipo_item, id_externo, hash_conteudo, payload, recebido_em, processado_em)
select t.organization_id, :'fonte_id'::uuid, :'exec_id'::uuid, 'embarque', 'ext',
       encode(sha256(convert_to('e191-bruto-recente', 'UTF8')), 'hex'), '{}'::jsonb,
       now() - interval '30 days', now() - interval '30 days'
  from public.tenants t where t.id = :'emp_base'::uuid;
insert into public.fonte_item_bruto (organization_id, fonte_id, execucao_id, tipo_item, id_externo, hash_conteudo, payload, recebido_em, processado_em)
select t.organization_id, :'fonte_id'::uuid, :'exec_id'::uuid, 'embarque', 'ext',
       encode(sha256(convert_to('e191-bruto-noprocessado', 'UTF8')), 'hex'), '{}'::jsonb,
       now() - interval '500 days', null
  from public.tenants t where t.id = :'emp_base'::uuid;
insert into public.fonte_item_bruto (organization_id, fonte_id, execucao_id, tipo_item, id_externo, hash_conteudo, payload, recebido_em, processado_em)
select t.organization_id, :'fonte_id'::uuid, :'exec_id'::uuid, 'embarque', 'unico',
       encode(sha256(convert_to('e191-bruto-unico', 'UTF8')), 'hex'), '{}'::jsonb,
       now() - interval '200 days', now() - interval '200 days'
  from public.tenants t where t.id = :'emp_base'::uuid;

-- logs de integracao: 2 antigos, 1 recente
insert into public.integracao_chamada_log (destino, operacao, metodo, url_sem_segredo, ocorrido_em)
values ('e191_destino', 'op', 'GET', 'https://e191.exemplo/', now() - interval '200 days'),
       ('e191_destino', 'op', 'GET', 'https://e191.exemplo/', now() - interval '190 days'),
       ('e191_destino', 'op', 'GET', 'https://e191.exemplo/', now() - interval '10 days');

insert into public.edge_function_calls (request_id, function_name, fired_at)
values (900000001, 'e191_fn', now() - interval '200 days'),
       (900000002, 'e191_fn', now() - interval '5 days');

insert into public.webhook_events (id, source, idempotency_key, status, created_at, updated_at)
values (gen_random_uuid(), 'e191_source', 'e191-antigo', 'processed', now() - interval '200 days', now() - interval '200 days'),
       (gen_random_uuid(), 'e191_source', 'e191-recente', 'processed', now() - interval '5 days', now() - interval '5 days');

select testes.sair();

select testes.entrar_como(:'u_admin'::uuid);
select throws_ok($$ select public.rotina_limpar_infra() $$, '42501', null, '75 usuario autenticado nao roda limpeza de infra');
select testes.sair();

select testes.entrar_como_servico();
select rotina_limpar_infra() as limpeza \gset
select testes.sair();

select is((:'limpeza'::jsonb ->> 'fonte_item_bruto')::int, 2, '76 limpeza apaga 2 itens brutos antigos e mantem o mais novo');
select is((select count(*)::int from public.fonte_item_bruto where fonte_id = :'fonte_id'::uuid and id_externo = 'ext'), 2,
  '77 grupo ext fica com o recente e o nao processado');
select is((select count(*)::int from public.fonte_item_bruto where fonte_id = :'fonte_id'::uuid and id_externo = 'unico'), 1,
  '78 item mais novo do grupo unico fica mesmo com 200 dias');
select is((:'limpeza'::jsonb ->> 'integracao_chamada_log')::int, 2, '79 limpeza apaga os 2 logs antigos');
select is((select count(*)::int from public.integracao_chamada_log where destino = 'e191_destino'), 1, '80 log recente fica');

-- (asserções extras abaixo sem numero no plano: ajustado no plan acima se preciso)

select is((:'limpeza'::jsonb ->> 'edge_function_calls')::int, 1, 'limpeza apaga 1 chamada de edge antiga');
select is((select count(*)::int from public.edge_function_calls where function_name = 'e191_fn'), 1, 'chamada de edge recente fica');
select is((:'limpeza'::jsonb ->> 'webhook_events')::int, 1, 'limpeza apaga 1 webhook antigo');
select is((select count(*)::int from public.webhook_events where source = 'e191_source'), 1, 'webhook recente fica');
select is((select count(*)::int from public.atividade where origem = 'rotina' and titulo = 'Limpeza de infraestrutura' and detalhe ? 'fonte_item_bruto'), 1,
  'limpeza grava o batimento em atividade');

select testes.entrar_como_servico();
select is((select rotina_limpar_infra() ->> 'fonte_item_bruto')::int, 0, 'segunda limpeza nao apaga mais nada');
select testes.sair();

select * from finish();
rollback;
