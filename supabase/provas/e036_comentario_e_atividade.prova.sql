\set ON_ERROR_STOP 1
\pset pager off
begin;


insert into public.organizations (id, name, slug) values
 ('aaaaaaaa-0000-0000-0000-000000000001','Grupo Ensaio','ensaio');
insert into public.tenants (id, slug, name, organization_id) values
 ('aaaaaaaa-0000-0000-0000-000000000002','ensaio','Empresa Ensaio','aaaaaaaa-0000-0000-0000-000000000001');

insert into auth.users (id, email) values
 ('bbbbbbbb-0000-0000-0000-0000000000ad','admin@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000c0','coord@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000b0','comprador@ensaio.test'),
 ('bbbbbbbb-0000-0000-0000-0000000000e0','leitor@ensaio.test');

update public.profiles set current_organization_id = 'aaaaaaaa-0000-0000-0000-000000000001'
 where user_id in (select id from auth.users);

insert into public.user_tenants (user_id, tenant_id, role, is_default)
select u.id, 'aaaaaaaa-0000-0000-0000-000000000002', 'viewer', true from auth.users u;

delete from public.user_roles where user_id in (select id from auth.users);
insert into public.user_roles (user_id, role) values
 ('bbbbbbbb-0000-0000-0000-0000000000ad','admin'),
 ('bbbbbbbb-0000-0000-0000-0000000000c0','coordinator'),
 ('bbbbbbbb-0000-0000-0000-0000000000b0','buyer'),
 ('bbbbbbbb-0000-0000-0000-0000000000e0','viewer');

-- ================= FASE A: regras de dado (dono do banco) =================
-- CASO 1: atividade com tipo fora do dominio -> recusa
do $$ begin
  insert into public.atividade (tenant_id, entidade_tipo, entidade_id, tipo, titulo)
  values ('aaaaaaaa-0000-0000-0000-000000000002','processo', gen_random_uuid(), 'tipo_inventado','X');
  raise exception 'CASO1 FALHOU: aceitou tipo fora do dominio';
exception when check_violation then raise notice 'CASO1 ok: tipo de atividade conferido';
end $$;

-- CASO 2: origem fora do dominio -> recusa
do $$ begin
  insert into public.atividade (tenant_id, entidade_tipo, entidade_id, tipo, titulo, origem)
  values ('aaaaaaaa-0000-0000-0000-000000000002','processo', gen_random_uuid(), 'criado','X','chute');
  raise exception 'CASO2 FALHOU: aceitou origem fora do dominio';
exception when check_violation then raise notice 'CASO2 ok: origem conferida';
end $$;

-- CASO 3: linha do tempo vinda de link publico sem nome do externo -> recusa
do $$ begin
  insert into public.atividade (tenant_id, entidade_tipo, entidade_id, tipo, titulo, origem)
  values ('aaaaaaaa-0000-0000-0000-000000000002','processo', gen_random_uuid(), 'criado','X','link_publico');
  raise exception 'CASO3 FALHOU: aceitou link publico sem ator';
exception when check_violation then raise notice 'CASO3 ok: link publico exige ator externo';
end $$;

-- CASO 4: comentario vazio -> recusa
do $$ begin
  insert into public.comentario (tenant_id, entidade_tipo, entidade_id, texto, autor_id)
  values ('aaaaaaaa-0000-0000-0000-000000000002','processo', gen_random_uuid(), '   ',
          'bbbbbbbb-0000-0000-0000-0000000000c0');
  raise exception 'CASO4 FALHOU: aceitou comentario vazio';
exception when check_violation then raise notice 'CASO4 ok: comentario vazio recusado';
end $$;

-- CASO 5: resposta para comentario inexistente -> recusa
do $$ begin
  insert into public.comentario (tenant_id, entidade_tipo, entidade_id, texto, autor_id, respondendo_a_id)
  values ('aaaaaaaa-0000-0000-0000-000000000002','processo', gen_random_uuid(), 'oi',
          'bbbbbbbb-0000-0000-0000-0000000000c0', gen_random_uuid());
  raise exception 'CASO5 FALHOU: aceitou resposta a comentario inexistente';
exception when foreign_key_violation then raise notice 'CASO5 ok: resposta aponta para comentario real';
end $$;

-- ================= FASE B: papeis com RLS ================================
set local role authenticated;

-- CASO 6: coordenador comenta
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
insert into public.comentario (tenant_id, entidade_tipo, entidade_id, texto, autor_id)
values ('aaaaaaaa-0000-0000-0000-000000000002','processo',
        'dddddddd-0000-0000-0000-000000000001','Comentario do coordenador',
        'bbbbbbbb-0000-0000-0000-0000000000c0');
select 'COORDENADOR comentou (deve ser 1)' as caso, count(*) from public.comentario;

-- CASO 7: comprador comenta
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000b0';
insert into public.comentario (tenant_id, entidade_tipo, entidade_id, texto, autor_id)
values ('aaaaaaaa-0000-0000-0000-000000000002','processo',
        'dddddddd-0000-0000-0000-000000000001','Pergunta do comprador',
        'bbbbbbbb-0000-0000-0000-0000000000b0');
select 'COMPRADOR comentou (deve ser 2)' as caso, count(*) from public.comentario;

-- CASO 8: leitor nao comenta
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000e0';
do $c$ begin
  begin
    insert into public.comentario (tenant_id, entidade_tipo, entidade_id, texto, autor_id)
    values ('aaaaaaaa-0000-0000-0000-000000000002','processo',
            'dddddddd-0000-0000-0000-000000000001','Leitor tentando',
            'bbbbbbbb-0000-0000-0000-0000000000e0');
    raise exception 'CASO8 FALHOU: leitor comentou';
  exception when insufficient_privilege then
    raise notice 'CASO8 ok: leitor nao comenta';
  end;
end $c$;

-- CASO 9: comprador nao edita comentario do coordenador
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000b0';
do $c$ declare v integer; begin
  update public.comentario set texto = 'mudei' where texto = 'Comentario do coordenador';
  get diagnostics v = row_count;
  if v <> 0 then raise exception 'CASO9 FALHOU: comprador editou comentario de outro (% linhas)', v;
  end if;
  raise notice 'CASO9 ok: comprador nao edita comentario de outro';
end $c$;

-- CASO 10: comprador edita o proprio comentario e marca editado_em
update public.comentario set texto = 'Pergunta do comprador (editada)', editado_em = now()
 where texto = 'Pergunta do comprador';
select 'COMPRADOR editou o proprio (deve ser 1)' as caso, count(*)
  from public.comentario where texto like 'Pergunta do comprador%';

-- CASO 11: coordenador edita comentario de outro (moderacao)
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
update public.comentario set fixado = true where texto = 'Pergunta do comprador (editada)';
select 'COORDENADOR fixou comentario alheio (deve ser 1)' as caso, count(*)
  from public.comentario where fixado;

-- CASO 12: coordenador cancela comentario sem apagar
update public.comentario set cancelado_em = now() where texto = 'Comentario do coordenador';
select 'CANCELADO sem apagar (deve ser 1 visivel)' as caso, count(*)
  from public.comentario where cancelado_em is not null;

-- CASO 13: ninguem apaga comentario (G24 nao da DELETE)
do $c$ begin
  begin
    delete from public.comentario where true;
    raise exception 'CASO13 FALHOU: apagou comentario';
  exception when insufficient_privilege then
    raise notice 'CASO13 ok: comentario nao e apagado';
  end;
end $c$;

-- CASO 14: atividade de tela entra com o papel da pessoa
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000c0';
insert into public.atividade (tenant_id, entidade_tipo, entidade_id, tipo, titulo, detalhe, ator_id)
values ('aaaaaaaa-0000-0000-0000-000000000002','processo',
        'dddddddd-0000-0000-0000-000000000001','etapa_mudou','Etapa mudou para Embarque',
        '{"de":"Producao","para":"Embarque"}'::jsonb,
        'bbbbbbbb-0000-0000-0000-0000000000c0');
select 'ATIVIDADE registrada (deve ser 1)' as caso, count(*) from public.atividade;

-- CASO 15: cliente nao finge origem de rotina/gatilho
do $c$ begin
  begin
    insert into public.atividade (tenant_id, entidade_tipo, entidade_id, tipo, titulo, origem, ator_id)
    values ('aaaaaaaa-0000-0000-0000-000000000002','processo',
            'dddddddd-0000-0000-0000-000000000001','criado','Fingida','gatilho',
            'bbbbbbbb-0000-0000-0000-0000000000c0');
    raise exception 'CASO15 FALHOU: cliente escreveu origem de gatilho';
  exception when insufficient_privilege then
    raise notice 'CASO15 ok: cliente nao finge origem de sistema';
  end;
end $c$;

-- CASO 16: ninguem altera a linha do tempo
do $c$ begin
  begin
    update public.atividade set titulo = 'reescrito' where true;
    raise exception 'CASO16 FALHOU: reescreveu a linha do tempo';
  exception when insufficient_privilege then
    raise notice 'CASO16 ok: linha do tempo nao e reescrita';
  end;
end $c$;

-- CASO 17: leitor le a conversa e a linha do tempo
set local request.jwt.claim.sub = 'bbbbbbbb-0000-0000-0000-0000000000e0';
select 'LEITOR le comentarios (deve ser 2)' as caso, count(*) from public.comentario;
select 'LEITOR le atividades (deve ser 1)' as caso, count(*) from public.atividade;

reset role;

-- ================= FASE C: anon ========================================
set local role anon;
do $c$ declare v integer; begin
  begin
    select count(*) into v from public.comentario;
    raise exception 'CASO-ANON FALHOU: anon leu % comentarios', v;
  exception when insufficient_privilege then
    raise notice 'CASO-ANON ok: anon barrado';
  end;
end $c$;
reset role;

rollback;
select 'PROVA CONCLUIDA' as resultado;