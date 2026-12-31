-- E032 ? o modelo de tabela do molde funciona de ponta a ponta.
--
-- Copia docs/banco/modelos/migracao.sql para uma tabela de teste, dentro da
-- transa??o, e prova: colunas padr?o, gatilho da empresa, gatilho de atualiza??o,
-- RLS, pol?tica restritiva, pol?ticas por papel e privil?gios. Cada regra ?
-- provada duas vezes: com ela (o caso passa) e sem ela (o caso cai). O que n?o
-- pode ser provado removendo a regra usa dblink, porque DDL de trigger e de
-- policy n?o pega em transa??o aberta.
begin;

create extension if not exists pgtap with schema extensions;
create extension if not exists dblink with schema extensions;
select plan(21);

-- 1. O modelo, copiado como est? no molde.
create table if not exists public.teste_padrao (
  id           uuid primary key default gen_random_uuid(),
  tenant_id    uuid not null references public.tenants (id),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  created_by   uuid default auth.uid(),
  updated_by   uuid,

  codigo       text not null,
  nome         text not null,
  ativo        boolean not null default true,

  constraint uq_teste_padrao_tenant_codigo unique (tenant_id, codigo)
);

comment on table public.teste_padrao is 'Tabela da prova da E032: o modelo do molde.';
comment on column public.teste_padrao.codigo is 'C?digo ?nico dentro da empresa.';
comment on column public.teste_padrao.nome is 'Nome exibido.';

create index if not exists idx_teste_padrao_tenant_id on public.teste_padrao (tenant_id);

create or replace trigger a_fill_tenant_id
  before insert on public.teste_padrao
  for each row execute function public.fill_tenant_id_from_profile();

create or replace trigger trg_teste_padrao_updated_at
  before update on public.teste_padrao
  for each row execute function public.comex_marcar_atualizacao();

alter table public.teste_padrao enable row level security;

revoke all on public.teste_padrao from anon, authenticated, service_role;
grant select, insert, update on public.teste_padrao to authenticated;
grant all on public.teste_padrao to service_role;

drop policy if exists tenant_isolation_teste_padrao on public.teste_padrao;
create policy tenant_isolation_teste_padrao on public.teste_padrao
  as restrictive for all to authenticated
  using (public.tenant_in_my_group(tenant_id))
  with check (public.tenant_in_my_group(tenant_id));

-- No molde as pol?ticas por papel usam o dono da linha como regra. Aqui a regra
-- ? o papel: s? quem compra escreve (E291).
drop policy if exists teste_padrao_leitura on public.teste_padrao;
create policy teste_padrao_leitura on public.teste_padrao
  for select to authenticated
  using (true);

drop policy if exists teste_padrao_insercao on public.teste_padrao;
create policy teste_padrao_insercao on public.teste_padrao
  for insert to authenticated
  with check (public.has_role((select auth.uid()), 'buyer'));

drop policy if exists teste_padrao_alteracao on public.teste_padrao;
create policy teste_padrao_alteracao on public.teste_padrao
  for update to authenticated
  using ((select auth.uid()) is not null)
  with check (public.has_role((select auth.uid()), 'buyer'));

-- 2. Estrutura: o que o molde promete tem de existir.
select is((select count(*) from pg_policies
            where schemaname = 'public' and tablename = 'teste_padrao'), 4::bigint,
  '1 o modelo nasce com 4 politicas: 1 restritiva de empresa e 3 por papel');
select is((select count(*) from pg_policies
            where schemaname = 'public' and tablename = 'teste_padrao' and permissive = 'RESTRICTIVE'), 1::bigint,
  '2 a politica de empresa e restritiva');
select is((select count(*) from pg_trigger
            where tgrelid = 'public.teste_padrao'::regclass
              and tgname in ('a_fill_tenant_id', 'trg_teste_padrao_updated_at')), 2::bigint,
  '3 os dois gatilhos padrao existem');
select ok((select relrowsecurity from pg_class where oid = 'public.teste_padrao'::regclass),
  '4 RLS ligada');
select ok(not has_table_privilege('anon', 'public.teste_padrao', 'select'),
  '5 anon nao le a tabela do modelo');
select ok(has_table_privilege('authenticated', 'public.teste_padrao', 'insert'),
  '6 authenticated insere (a politica filtra)');

-- 3. Cenario: uma empresa, um comprador e um leitor. Tabela criada aqui nao ?
-- leg?vel depois da troca para authenticated: os ids vao em vari?veis de sess?o.
select set_config('prova.empresa', testes.criar_empresa('Prova modelo')::text, true);
select set_config('prova.comprador',
  testes.criar_usuario('comprador@prova.test', 'buyer', current_setting('prova.empresa')::uuid)::text, true);
select set_config('prova.leitor',
  testes.criar_usuario('leitor@prova.test', 'viewer', current_setting('prova.empresa')::uuid)::text, true);

-- 4. Comprador insere SEM informar empresa: o gatilho a_fill_tenant_id preenche.
select testes.entrar_como(current_setting('prova.comprador')::uuid);
insert into public.teste_padrao (codigo, nome) values ('CX-001', 'Primeiro');

select ok((select tenant_id from public.teste_padrao where codigo = 'CX-001')
          = current_setting('prova.empresa')::uuid,
  '7 a linha nasce com a empresa de quem inseriu, sem o insert informar');
select is((select created_by from public.teste_padrao where codigo = 'CX-001'),
          current_setting('prova.comprador')::uuid,
  '8 created_by nasce com o usuario da sessao');
select is((select updated_at from public.teste_padrao where codigo = 'CX-001'),
          (select created_at from public.teste_padrao where codigo = 'CX-001'),
  '9 updated_at nasce igual a created_at');

-- 5. Alterar grava updated_at e updated_by. O now() ? o do in?cio da transa??o:
-- o updated_at do update n?o pode voltar para antes do created_at da linha.
update public.teste_padrao set nome = 'Primeiro renomeado' where codigo = 'CX-001';
select ok((select updated_at >= created_at from public.teste_padrao where codigo = 'CX-001'),
  '10 update deixa updated_at em dia com created_at');
select is((select updated_by from public.teste_padrao where codigo = 'CX-001'),
          current_setting('prova.comprador')::uuid,
  '11 update grava updated_by com quem alterou');
select is((select nome from public.teste_padrao where codigo = 'CX-001'), 'Primeiro renomeado',
  '12 a alteracao entrou');

-- 6. O leitor l? mas n?o altera. (O insert do leitor ? recusado com erro: sai
-- da transa??o, por isso ele vem por dblink em outra conex?o.)
select testes.sair();
select testes.entrar_como(current_setting('prova.leitor')::uuid);

select is((select count(*) from public.teste_padrao where codigo = 'CX-001'), 1::bigint,
  '13 o leitor le a linha do proprio grupo');
savepoint alteracao;
update public.teste_padrao set nome = 'Mexido pelo leitor' where codigo = 'CX-001';
rollback to savepoint alteracao;
select is((select nome from public.teste_padrao where codigo = 'CX-001'), 'Primeiro renomeado',
  '14 a alteracao do leitor nao entrou');

select testes.sair();
select set_config('prova.recusa',
  (select string_agg(x, ' | ')
     from extensions.dblink('dbname=postgres',
            format($q$select testes.entrar_como(%L::uuid) $q$, current_setting('prova.leitor'))
            || $q$; insert into public.teste_padrao (codigo, nome) values ('CX-002', 'Do leitor') $q$)
       as t(x text)),
  true);
select ok(current_setting('prova.recusa') like '%row-level security%'
          or current_setting('prova.recusa') like '%42501%',
  '15 leitor nao insere: a politica de insercao barra');
select is((select count(*) from public.teste_padrao where codigo = 'CX-002'), 0::bigint,
  '16 nada entrou pela tentativa do leitor');

-- 7. A regra prova-se pela remo??o: sem a politica de insercao, o mesmo insert
-- do leitor entra. A remo??o vai por dblink: policy criada nesta transa??o n?o
-- pode ser derrubada por aqui.
select extensions.dblink('dbname=postgres',
         'drop policy teste_padrao_insercao on public.teste_padrao') as t(x text);
select set_config('prova.sem_politica',
  (select string_agg(coalesce(x, 'ok'), ' | ')
     from extensions.dblink('dbname=postgres',
            format($q$select testes.entrar_como(%L::uuid) $q$, current_setting('prova.leitor'))
            || $q$; insert into public.teste_padrao (codigo, nome) values ('CX-002', 'Do leitor') $q$)
       as t(x text)),
  true);
select isnt(current_setting('prova.recusa'), current_setting('prova.sem_politica'),
  '17 sem a politica de insercao o leitor insere: era ela quem barrava');

-- 8. A regra prova-se pela remo??o: sem o gatilho, a empresa vem nula e o banco
-- recusa (23502). Tamb?m por dblink.
select extensions.dblink('dbname=postgres',
         'alter table public.teste_padrao disable trigger a_fill_tenant_id') as t(x text);
select set_config('prova.sem_gatilho',
  (select string_agg(coalesce(x, 'ok'), ' | ')
     from extensions.dblink('dbname=postgres',
            format($q$select testes.entrar_como(%L::uuid) $q$, current_setting('prova.comprador'))
            || $q$; insert into public.teste_padrao (codigo, nome) values ('CX-010', 'Sem empresa') $q$)
       as t(x text)),
  true);
select ok(current_setting('prova.sem_gatilho') like '%not-null%'
          or current_setting('prova.sem_gatilho') like '%23502%',
  '18 sem a_fill_tenant_id a linha nasce sem empresa e o banco recusa');

-- 9. Unicidade dentro da empresa e o que fica fora do modelo.
select testes.entrar_como(current_setting('prova.comprador')::uuid);
select throws_ok(
  $$ insert into public.teste_padrao (codigo, nome) values ('CX-001', 'Repetido') $$,
  '23505', null,
  '19 o mesmo codigo na mesma empresa e recusado');
select ok(not has_table_privilege('authenticated', 'public.teste_padrao', 'delete'),
  '20 o modelo nao concede delete: quem apaga e funcao com regra de negocio');
select is((select string_agg(policyname, ',' order by policyname) from pg_policies
            where schemaname = 'public' and tablename = 'teste_padrao'),
          'teste_padrao_alteracao,teste_padrao_leitura,tenant_isolation_teste_padrao',
  '21 a politica removida no teste 17 continua fora: a remocao foi por outra sessao');

select testes.sair();
select extensions.dblink_disconnect();
select * from finish();
rollback;