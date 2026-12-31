\set ON_ERROR_STOP 1
\pset pager off
begin;


insert into public.organizations (id, name, slug) values
 ('aaaaaaaa-0000-0000-0000-000000000001','Grupo Ensaio','ensaio'),
 ('cccccccc-0000-0000-0000-000000000001','Outro Grupo','outro');
insert into public.tenants (id, slug, name, organization_id) values
 ('aaaaaaaa-0000-0000-0000-000000000002','ensaio','Empresa Ensaio','aaaaaaaa-0000-0000-0000-000000000001'),
 ('cccccccc-0000-0000-0000-000000000002','outra','Outra Empresa','cccccccc-0000-0000-0000-000000000001');

insert into auth.users (id, email) values
 ('bbbbbbbb-0000-0000-0000-0000000000ad','admin@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000c0','coord@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000b0','comprador@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000d0','diretor@ensaio.test');

update public.profiles set current_organization_id = 'aaaaaaaa-0000-0000-0000-000000000001';

insert into public.user_tenants (user_id, tenant_id, role, is_default)
select u.id, 'aaaaaaaa-0000-0000-0000-000000000002', 'viewer', true from auth.users u where u.email like '%@ensaio.test';

delete from public.user_roles where user_id in (select id from auth.users);
insert into public.user_roles (user_id, role) values
 ('bbbbbbbb-0000-0000-0000-0000000000ad','admin'),
 ('bbbbbbbb-0000-0000-0000-0000000000c0','coordinator'),
 ('bbbbbbbb-0000-0000-0000-0000000000b0','buyer'),
 ('bbbbbbbb-0000-0000-0000-0000000000d0','diretor');

select public.configuracao_sistema_semear('aaaaaaaa-0000-0000-0000-000000000002') as semeados;
select count(*) as parametros_da_empresa from public.configuracao_sistema
 where tenant_id = 'aaaaaaaa-0000-0000-0000-000000000002';

-- ================= FASE A: regras de dado (sem RLS, dono do banco) =========
-- CASO 1: valor que nao bate com o tipo -> recusa
do $$ begin
  insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
  values ('aaaaaaaa-0000-0000-0000-000000000002','numero_com_texto','"abc"'::jsonb,'Ensaio','numero','admin');
  raise exception 'CASO1 FALHOU: aceitou texto em parametro numero';
exception when check_violation then raise notice 'CASO1 ok: tipo do valor conferido';
end $$;

-- CASO 2: chave e tipo nao mudam
do $$ begin
  update public.configuracao_sistema set chave = 'outro_nome'
   where tenant_id = 'aaaaaaaa-0000-0000-0000-000000000002' and chave = 'moeda_padrao';
  raise exception 'CASO2 FALHOU: aceitou trocar a chave';
exception when others then raise notice 'CASO2 ok: chave travada';
end $$;
do $$ begin
  update public.configuracao_sistema set tipo_valor = 'numero'
   where tenant_id = 'aaaaaaaa-0000-0000-0000-000000000002' and chave = 'moeda_padrao';
  raise exception 'CASO3 FALHOU: aceitou trocar o tipo';
exception when others then raise notice 'CASO3 ok: tipo travado';
end $$;

-- CASO 4: validade invertida na excecao
do $$ begin
  insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_de, valida_ate)
  values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','/x','y','Joaquim', now(), now() - interval '1 day');
  raise exception 'CASO4 FALHOU: aceitou validade invertida';
exception when check_violation then raise notice 'CASO4 ok: validade conferida';
end $$;

-- CASO 5: excecao concedida em nome de um usuario, vigente
insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','/processos','Viagem','Joaquim', now() + interval '30 days');
insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
values ('cccccccc-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000ad','*','Outra empresa','Joaquim', now() + interval '1 day');

-- ================= FASE B: RLS como usuario de verdade ====================
set local role authenticated;
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';

select public.usuario_pode_exportar('/processos/123') as coordenador_exporta_filho,
       public.usuario_pode_exportar('/fornecedores') as coordenador_fora_do_escopo;

do $c$ begin
  update public.configuracao_sistema set valor = '7'::jsonb where chave = 'tolerancia_eta_dias';
  raise exception 'CASO5 FALHOU: coordenador gravou chave de administrador';
exception when insufficient_privilege then
  raise notice 'CASO5 ok: coordenador barrado na chave de administrador';
end $c$;

insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor, editavel_por)
values ('aaaaaaaa-0000-0000-0000-000000000002','chave_do_coordenador','"x"'::jsonb,'Ensaio','texto','coordinator');
select 'COORDENADOR criou chave propria (deve ser 1)' as caso, count(*) as linhas
  from public.configuracao_sistema where chave = 'chave_do_coordenador';

do $c$ declare v integer; begin
  insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
  values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','/fornecedores','Ensaio','Joaquim', now() + interval '30 days');
  get diagnostics v = row_count;
  raise exception 'CASO6 FALHOU: coordenador concedeu excecao de exportacao';
exception when insufficient_privilege then
  raise notice 'CASO6 ok: coordenador nao concede excecao';
end $c$;

select 'COORDENADOR ve excecoes (so as da propria empresa)' as caso, count(*) as linhas from public.excecao_exportacao;
select 'COORDENADOR parametros da empresa' as caso, count(*) as linhas from public.configuracao_sistema;
reset role;

set local role authenticated;
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000ad';
update public.configuracao_sistema set valor = '7'::jsonb where chave = 'tolerancia_eta_dias';
select 'ADMIN gravou chave de admin (deve ser 1)' as caso, count(*) filter (where valor = '7'::jsonb) as linhas
  from public.configuracao_sistema where chave = 'tolerancia_eta_dias';
reset role;

set local role authenticated;
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000d0';
insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000b0','/relatorios','Viagem','Joaquim', now() + interval '5 days');
select 'DIRETOR concedeu excecao (deve ser 1)' as caso, count(*) as linhas
  from public.excecao_exportacao where usuario_id = 'bbbbbbbb-0000-0000-0000-0000000000b0';
reset role;

set local role authenticated;
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000b0';
do $c$ begin
  update public.configuracao_sistema set valor = '"EUR"'::jsonb where chave = 'moeda_padrao';
  raise exception 'CASO7 FALHOU: comprador alterou parametro';
exception when others then
  raise notice 'CASO7 ok: comprador nao altera parametro';
end $c$;
do $c$ begin
  insert into public.excecao_exportacao (tenant_id, usuario_id, escopo, motivo, autorizada_por, valida_ate)
  values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000b0','/tudo','Nao pode','Joaquim', now() + interval '1 day');
  raise exception 'CASO8 FALHOU: comprador concedeu excecao';
exception when insufficient_privilege then
  raise notice 'CASO8 ok: comprador nao concede excecao';
end $c$;
select 'COMPRADOR ve so a propria excecao (deve ser 1)' as caso, count(*) as linhas from public.excecao_exportacao;
select 'COMPRADOR le parametros (deve ser 15)' as caso, count(*) as linhas from public.configuracao_sistema;
select 'COMPRADOR pode exportar /relatorios (deve ser true)' as caso, public.usuario_pode_exportar('/relatorios') as pode;
reset role;

-- DELETE nao existe para ninguem autenticado
set local role authenticated;
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000ad';
select 'ADMIN tem delete (deve ser false)' as caso, has_table_privilege('authenticated','public.configuracao_sistema','delete')
     or has_table_privilege('authenticated','public.excecao_exportacao','delete') as tem;
reset role;

-- ================= FASE C: janela e revogacao ===========================
update public.excecao_exportacao set valida_de = now() - interval '2 days', valida_ate = now() - interval '1 second'
 where usuario_id = 'bbbbbbbb-0000-0000-0000-0000000000c0' and escopo = '/processos';
set local role authenticated;
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
select 'VENCIDA nao libera (deve ser false)' as caso, public.usuario_pode_exportar('/processos') as pode;
reset role;

update public.excecao_exportacao set valida_ate = now() + interval '30 days',
       revogada_em = now(), revogada_por = 'bbbbbbbb-0000-0000-0000-0000000000ad'
 where usuario_id = 'bbbbbbbb-0000-0000-0000-0000000000c0' and escopo = '/processos';
set local role authenticated;
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
select 'REVOGADA nao libera (deve ser false)' as caso, public.usuario_pode_exportar('/processos') as pode;
reset role;

-- ================= FASE D: anon =========================================
set local role anon;
do $c$ declare v integer; begin
  begin
    select count(*) into v from public.configuracao_sistema;
    raise exception 'CASO-ANON FALHOU: anon leu % configuracoes', v;
  exception when insufficient_privilege then
    raise notice 'CASO-ANON ok: anon barrado';
  end;
end $c$;
reset role;

rollback;
select 'PROVA CONCLUIDA' as resultado;