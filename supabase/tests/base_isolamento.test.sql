-- E032 - isolamento por empresa: o dado de uma empresa nao aparece para a outra.
-- Cria os proprios dados e termina em rollback: nao depende da semente.
begin;

select plan(17);

-- 1. Dois grupos com uma empresa cada, e um comprador em cada.
select set_config('prova.empresa_a', testes.criar_empresa('Empresa A')::text, true);
select set_config('prova.empresa_b', testes.criar_empresa('Empresa B')::text, true);
select set_config('prova.comprador_a',
  testes.criar_usuario('comprador.a@comex.test', 'buyer', current_setting('prova.empresa_a')::uuid)::text, true);
select set_config('prova.comprador_b',
  testes.criar_usuario('comprador.b@comex.test', 'buyer', current_setting('prova.empresa_b')::uuid)::text, true);
select set_config('prova.leitor_a',
  testes.criar_usuario('leitor.a@comex.test', 'viewer', current_setting('prova.empresa_a')::uuid)::text, true);

-- Uma linha em cada empresa, gravada pelo comprador da propria empresa.
create table if not exists public.teste_padrao (
  id uuid primary key default gen_random_uuid(),
  tenant_id uuid not null references public.tenants (id),
  codigo text not null,
  nome text not null,
  created_by uuid default auth.uid(),
  constraint uq_teste_padrao_tenant_codigo unique (tenant_id, codigo)
);
alter table public.teste_padrao enable row level security;
grant select, insert, update on public.teste_padrao to authenticated;
drop policy if exists isolamento_restritiva on public.teste_padrao;
create policy isolamento_restritiva on public.teste_padrao
  as restrictive for all to authenticated
  using (public.tenant_in_my_group(tenant_id))
  with check (public.tenant_in_my_group(tenant_id));
drop policy if exists isolamento_leitura on public.teste_padrao;
create policy isolamento_leitura on public.teste_padrao
  for select to authenticated using ((select auth.uid()) is not null);
drop policy if exists isolamento_escrita on public.teste_padrao;
create policy isolamento_escrita on public.teste_padrao
  for all to authenticated using ((select auth.uid()) is not null)
  with check ((select auth.uid()) is not null);

select testes.entrar_como(current_setting('prova.comprador_a')::uuid);
insert into public.teste_padrao (tenant_id, codigo, nome)
values (current_setting('prova.empresa_a')::uuid, 'A-1', 'Linha da A');
select testes.entrar_como(current_setting('prova.comprador_b')::uuid);
insert into public.teste_padrao (tenant_id, codigo, nome)
values (current_setting('prova.empresa_b')::uuid, 'B-1', 'Linha da B');
select testes.sair();
select is((select count(*) from public.teste_padrao), 2::bigint,
  '1 as duas linhas entram: uma em cada empresa');

-- 2. O comprador da A nao ve a linha da B em teste_padrao.
select testes.entrar_como(current_setting('prova.comprador_a')::uuid);
select is((select count(*) from public.teste_padrao), 1::bigint,
  '2 o comprador da A so ve a linha da propria empresa');
select is((select count(*) from public.teste_padrao where codigo = 'B-1'), 0::bigint,
  '3 a linha da B nao aparece para a A');

-- 3. Tambem nao ve a empresa nem o perfil nem o vinculo da outra.
select is((select count(*) from public.tenants where id = current_setting('prova.empresa_b')::uuid), 0::bigint,
  '4 a empresa B nao aparece para a A');
select is((select count(*) from public.profiles where tenant_id = current_setting('prova.empresa_b')::uuid), 0::bigint,
  '5 o perfil da empresa B nao aparece para a A');
select is((select count(*) from public.user_tenants where tenant_id = current_setting('prova.empresa_b')::uuid), 0::bigint,
  '6 o vinculo da empresa B nao aparece para a A');

-- 4. O leitor da A tambem nao ve, e nao altera nem insere.
select testes.sair();
select testes.entrar_como(current_setting('prova.leitor_a')::uuid);
select is((select count(*) from public.teste_padrao where codigo = 'B-1'), 0::bigint,
  '7 o leitor da A nao ve a linha da B');
select is((select count(*) from public.teste_padrao where codigo = 'A-1'), 1::bigint,
  '8 o leitor da A ve a linha da propria empresa');

-- 5. Inserir com a empresa da B e recusado pela politica restritiva. O insert
-- e tentado direto pelo comprador; o erro esperado nao derruba a transacao
-- porque o SQLState e capturado dentro do bloco.
select testes.sair();
select testes.entrar_como(current_setting('prova.comprador_a')::uuid);
savepoint antes_da_tentativa;
do $prova$
begin
  insert into public.teste_padrao (tenant_id, codigo, nome)
  values (current_setting('prova.empresa_b')::uuid, 'A-2', 'Tentativa na B');
  perform ok(false, '9 o comprador da A nao insere linha na empresa B');
exception when sqlstate '42501' then
  perform ok(true, '9 o comprador da A nao insere linha na empresa B');
end
$prova$;
rollback to savepoint antes_da_tentativa;
select testes.sair();
select is((select count(*) from public.teste_padrao where codigo = 'A-2'), 0::bigint,
  '10 a tentativa nao deixou linha');

-- 6. Alterar a linha da B altera zero linhas.
select testes.entrar_como(current_setting('prova.comprador_a')::uuid);
update public.teste_padrao set nome = 'Sequestrada' where codigo = 'B-1';
select testes.sair();
select is((select nome from public.teste_padrao where codigo = 'B-1'), 'Linha da B',
  '11 a alteracao da A nao muda a linha da B');
select is((select count(*) from public.teste_padrao where nome = 'Sequestrada'), 0::bigint,
  '12 nenhuma linha foi sequestrada');

-- 7. A prova pela remocao: sem a politica restritiva, a A ve a linha da B.
set local role postgres;
alter policy isolamento_restritiva on public.teste_padrao using (true) with check (true);
reset role;
select testes.entrar_como(current_setting('prova.comprador_a')::uuid);
select is((select count(*) from public.teste_padrao), 2::bigint,
  '13 sem a restritiva de empresa a A ve a linha da B: era ela quem prendia');
select testes.sair();

-- 8. Cada empresa e um grupo: o vinculo do usuario nao atravessa.
select is((select count(distinct organization_id)::int from public.tenants
            where id in (current_setting('prova.empresa_a')::uuid, current_setting('prova.empresa_b')::uuid)), 2,
  '14 as duas empresas estao em grupos diferentes');
select is(public.tenant_in_my_group(current_setting('prova.empresa_a')::uuid), false,
  '15 sem sessao de usuario a funcao de grupo nao responde pela empresa');

-- 9. O perfil de quem esta logado responde pelo papel dele.
select testes.entrar_como(current_setting('prova.comprador_a')::uuid);
select is((select public.get_user_grupo_id()),
          (select organization_id from public.tenants where id = current_setting('prova.empresa_a')::uuid),
  '16 o grupo de quem esta logado e o grupo da empresa dele');
select is((select count(*) from public.teste_padrao where tenant_id = current_setting('prova.empresa_a')::uuid), 1::bigint,
  '17 a linha da propria empresa segue visivel');

select testes.sair();
select * from finish();
rollback;
