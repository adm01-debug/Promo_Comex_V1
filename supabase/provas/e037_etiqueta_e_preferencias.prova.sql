\set ON_ERROR_STOP 1
\pset pager off
begin;


insert into public.organizations (id, name, slug) values
 ('aaaaaaaa-0000-0000-0000-000000000001','Grupo Ensaio','ensaio');
insert into public.tenants (id, slug, name, organization_id) values
 ('aaaaaaaa-0000-0000-0000-000000000002','ensaio','Empresa Ensaio','aaaaaaaa-0000-0000-0000-000000000001');

insert into auth.users (id, email) values
 ('bbbbbbbb-0000-0000-0000-0000000000c0','coord@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000b0','comprador@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000e0','leitor@ensaio.test');

update public.profiles set current_organization_id = 'aaaaaaaa-0000-0000-0000-000000000001'
 where user_id in (select id from auth.users);

insert into public.user_tenants (user_id, tenant_id, role, is_default)
select u.id, 'aaaaaaaa-0000-0000-0000-000000000002', 'viewer', true from auth.users u;

delete from public.user_roles where user_id in (select id from auth.users);
insert into public.user_roles (user_id, role) values
 ('bbbbbbbb-0000-0000-0000-0000000000c0','coordinator'),
 ('bbbbbbbb-0000-0000-0000-0000000000b0','buyer'),
 ('bbbbbbbb-0000-0000-0000-0000000000e0','viewer');

-- ================= FASE A: regras de dado ================================
-- CASO 1: cor fora do formato -> recusa
do $$ begin
  insert into public.etiqueta (tenant_id, nome, cor, escopo)
  values ('aaaaaaaa-0000-0000-0000-000000000002','Urgente','vermelho','geral');
  raise exception 'CASO1 FALHOU: aceitou cor fora do formato';
exception when check_violation then raise notice 'CASO1 ok: cor conferida';
end $$;

-- CASO 2: escopo fora do dominio -> recusa
do $$ begin
  insert into public.etiqueta (tenant_id, nome, cor, escopo)
  values ('aaaaaaaa-0000-0000-0000-000000000002','X','#FF0000','inventado');
  raise exception 'CASO2 FALHOU: aceitou escopo fora do dominio';
exception when check_violation then raise notice 'CASO2 ok: escopo conferido';
end $$;

-- CASO 3: nome repetido no mesmo escopo -> recusa
insert into public.etiqueta (tenant_id, nome, cor, escopo)
values ('aaaaaaaa-0000-0000-0000-000000000002','Urgente','#FF0000','geral');
do $$ begin
  insert into public.etiqueta (tenant_id, nome, cor, escopo)
  values ('aaaaaaaa-0000-0000-0000-000000000002','Urgente','#00FF00','geral');
  raise exception 'CASO3 FALHOU: aceitou etiqueta repetida';
exception when unique_violation then raise notice 'CASO3 ok: nome unico por escopo';
end $$;

-- CASO 4: visao salva com colunas que nao sao lista -> recusa
do $$ begin
  insert into public.visao_salva (tenant_id, usuario_id, tela, nome, colunas)
  values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','/processos','Minha','{"a":1}'::jsonb);
  raise exception 'CASO4 FALHOU: aceitou colunas como objeto';
exception when check_violation then raise notice 'CASO4 ok: colunas tem que ser lista';
end $$;

-- ================= FASE B: papeis com RLS ================================
set local role authenticated;

-- CASO 5: comprador cria etiqueta
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000b0';
insert into public.etiqueta (tenant_id, nome, cor, escopo)
values ('aaaaaaaa-0000-0000-0000-000000000002','Atrasado','#FFAA00','processo');
select 'COMPRADOR criou etiqueta (deve ser 2)' as caso, count(*) from public.etiqueta;

-- CASO 6: leitor nao cria etiqueta
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000e0';
do $c$ begin
  begin
    insert into public.etiqueta (tenant_id, nome, cor, escopo)
    values ('aaaaaaaa-0000-0000-0000-000000000002','Do leitor','#123456','geral');
    raise exception 'CASO6 FALHOU: leitor criou etiqueta';
  exception when insufficient_privilege then
    raise notice 'CASO6 ok: leitor nao cria etiqueta';
  end;
end $c$;

-- CASO 7: G24 diz "cria e altera: todos menos leitor" -> leitor NAO marca
do $c$ begin
  begin
    insert into public.etiqueta_vinculo (tenant_id, etiqueta_id, entidade_tipo, entidade_id)
    select 'aaaaaaaa-0000-0000-0000-000000000002', e.id, 'processo', 'dddddddd-0000-0000-0000-000000000001'
      from public.etiqueta e where e.nome = 'Atrasado';
    raise exception 'CASO7 FALHOU: leitor marcou etiqueta';
  exception when insufficient_privilege then
    raise notice 'CASO7 ok: leitor nao marca (G24)';
  end;
end $c$;

-- CASO 8: comprador marca e tira (G24 diz "tirar etiqueta e DELETE permitido")
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000b0';
insert into public.etiqueta_vinculo (tenant_id, etiqueta_id, entidade_tipo, entidade_id)
select 'aaaaaaaa-0000-0000-0000-000000000002', e.id, 'processo', 'dddddddd-0000-0000-0000-000000000001'
  from public.etiqueta e where e.nome = 'Atrasado';
select 'COMPRADOR marcou (deve ser 1)' as caso, count(*) from public.etiqueta_vinculo;
delete from public.etiqueta_vinculo where true;
select 'COMPRADOR tirou (deve ser 0)' as caso, count(*) from public.etiqueta_vinculo;

-- CASO 9: leitor nao apaga a etiqueta em si
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000e0';
do $c$ declare v integer; begin
  delete from public.etiqueta where nome = 'Atrasado';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'CASO9 FALHOU: leitor apagou etiqueta (% linhas)', v;
  end if;
  raise notice 'CASO9 ok: leitor nao apaga etiqueta';
end $c$;

-- CASO 10: coordenador apaga etiqueta
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
delete from public.etiqueta where nome = 'Atrasado';
select 'COORDENADOR apagou etiqueta (deve ser 1)' as caso, count(*) from public.etiqueta;

-- CASO 11: visao salva e pessoal (G25: cada um so cria no proprio nome)
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
insert into public.visao_salva (tenant_id, usuario_id, tela, nome, filtros)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','/processos','Embarque',
        '{"etapa":"Embarque"}'::jsonb);
select 'COORDENADOR ve so a propria (deve ser 1)' as caso, count(*) from public.visao_salva;

-- o comprador salva as dele na sessao dele
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000b0';
insert into public.visao_salva (tenant_id, usuario_id, tela, nome)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000b0','/processos','Minha do comprador');
insert into public.visao_salva (tenant_id, usuario_id, tela, nome, compartilhada)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000b0','/processos','Do time', true);
select 'COMPRADOR ve as 2 dele + a compartilhada do coord (deve ser 2)' as caso, count(*) from public.visao_salva;

-- e o coordenador ve a dele + a compartilhada (deve ser 2)
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
select 'COORDENADOR ve 1 dele + 1 compartilhada (deve ser 2)' as caso, count(*) from public.visao_salva;

-- CASO 12: coordenador nao altera visao do comprador
do $c$ declare v integer; begin
  update public.visao_salva set nome = 'invadida' where usuario_id = 'bbbbbbbb-0000-0000-0000-0000000000b0';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'CASO12 FALHOU: alterou visao de outro (% linhas)', v;
  end if;
  raise notice 'CASO12 ok: visao salva e pessoal';
end $c$;

-- CASO 13: coordenador nao apaga visao do comprador
do $c$ declare v integer; begin
  delete from public.visao_salva where usuario_id = 'bbbbbbbb-0000-0000-0000-0000000000b0';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'CASO13 FALHOU: apagou visao de outro (% linhas)', v;
  end if;
  raise notice 'CASO13 ok: visao so o dono apaga';
end $c$;

-- CASO 14: uma visao padrao por tela
insert into public.visao_salva (tenant_id, usuario_id, tela, nome, padrao)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','/processos','Primeira', true);
insert into public.visao_salva (tenant_id, usuario_id, tela, nome, padrao)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','/processos','Segunda', true);
select 'PADRAO unico por tela (deve ser 1)' as caso, count(*)
  from public.visao_salva
 where usuario_id = 'bbbbbbbb-0000-0000-0000-0000000000c0' and tela = '/processos' and padrao;

-- CASO 15: a mais recente virou a padrao
select 'PADRAO e a Segunda (deve ser 1)' as caso, count(*)
  from public.visao_salva
 where nome = 'Segunda' and padrao;

-- CASO 16: nao salva visao em nome de outro
do $c$ begin
  begin
    insert into public.visao_salva (tenant_id, usuario_id, tela, nome)
    values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000b0','/processos','Falsa');
    raise exception 'CASO16 FALHOU: salvou visao no nome de outro';
  exception when insufficient_privilege then
    raise notice 'CASO16 ok: nao salva visao em nome de outro';
  end;
end $c$;

-- CASO 17: preferencia e pessoal
insert into public.preferencia_usuario (tenant_id, usuario_id, chave, valor)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000c0','tema','"escuro"'::jsonb);
select 'COORDENADOR ve so a propria preferencia (deve ser 1)' as caso, count(*) from public.preferencia_usuario;

-- a do comprador e criada na sessao dele
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000b0';
insert into public.preferencia_usuario (tenant_id, usuario_id, chave, valor)
values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000b0','tema','"claro"'::jsonb);
select 'COMPRADOR ve a propria preferencia (deve ser 1)' as caso, count(*) from public.preferencia_usuario;
select 'COMPRADOR le a propria (deve ser claro)' as caso, valor #>> '{}' as tema
  from public.preferencia_usuario where chave = 'tema';

do $c$ declare v integer; begin
  update public.preferencia_usuario set valor = '"x"'::jsonb
   where usuario_id = 'bbbbbbbb-0000-0000-0000-0000000000c0';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'CASO19 FALHOU: alterou preferencia de outro';
  end if;
  raise notice 'CASO19 ok: preferencia so do dono';
end $c$;

-- CASO 20: chave de preferencia repetida -> recusa
do $c$ begin
  begin
    insert into public.preferencia_usuario (tenant_id, usuario_id, chave, valor)
    values ('aaaaaaaa-0000-0000-0000-000000000002','bbbbbbbb-0000-0000-0000-0000000000b0','tema','"outro"'::jsonb);
    raise exception 'CASO20 FALHOU: aceitou preferencia repetida';
  exception when unique_violation then
    raise notice 'CASO20 ok: chave unica por pessoa';
  end;
end $c$;

reset role;

-- ================= FASE C: anon ========================================
set local role anon;
do $c$ declare v integer; begin
  begin
    select count(*) into v from public.etiqueta;
    raise exception 'CASO-ANON FALHOU: anon leu % etiquetas', v;
  exception when insufficient_privilege then
    raise notice 'CASO-ANON ok: anon barrado';
  end;
end $c$;
reset role;

rollback;
select 'PROVA CONCLUIDA' as resultado;