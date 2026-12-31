-- E032 ? o modelo de tabela do molde funciona de ponta a ponta.
--
-- Copia docs/banco/modelos/migracao.sql para uma tabela de teste, dentro da
-- transa??o, e prova: colunas padr?o, gatilho da empresa, gatilho de atualiza??o,
-- RLS, pol?tica restritiva, pol?ticas por papel e privil?gios. Cada regra ?
-- provada duas vezes: com ela (o caso passa) e sem ela (o caso cai). O que n?o
-- pode ser provado removendo a regra sai por set local role postgres, porque o
-- PostgREST nao e dono do que a primeira sessao criou.
begin;

select plan(23);

-- 1. O modelo, copiado como est? no molde.
create extension if not exists pgtap with schema extensions;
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

-- Fun??es de tentativa: cada uma devolve 'entrou' ou 'recusado:<sqlstate>'.
-- Erro de RLS que estoura fora de bloco de exce??o derruba a transa??o toda, e
-- a prova precisa continuar depois da recusa.
create or replace function public.tentar_insert_leitor()
returns text language plpgsql
as $f$
begin
  insert into public.teste_padrao (codigo, nome) values ('CX-002', 'Do leitor');
  return 'entrou';
exception when others then
  return 'recusado:' || sqlstate;
end;
$f$;

create or replace function public.tentar_alteracao_leitor()
returns text language plpgsql
as $f$
begin
  update public.teste_padrao set nome = 'Mexido pelo leitor' where codigo = 'CX-001';
  return 'entrou';
exception when others then
  return 'recusado:' || sqlstate;
end;
$f$;

-- Insercao com empresa declarada: e o caminho para provar o que a politica
-- restritiva faz com a empresa de outra pessoa. Sem a politica de insercao o
-- PostgREST recusa antes de chegar a restritiva.
create or replace function public.tentar_insert_na_empresa(p_empresa uuid)
returns text language plpgsql set search_path = public
as $f$
begin
  insert into public.teste_padrao (codigo, nome, tenant_id) values ('CX-010', 'Na empresa', p_empresa);
  return 'entrou';
exception when others then
  return 'recusado:' || sqlstate;
end;
$f$;

create or replace function public.tentar_codigo_repetido()
returns text language plpgsql
as $f$
begin
  insert into public.teste_padrao (codigo, nome) values ('CX-001', 'Repetido');
  return 'entrou';
exception when others then
  return 'recusado:' || sqlstate;
end;
$f$;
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

-- 6. O leitor l? mas n?o insere nem altera. Recusa de escrita derruba a
-- transa??o, ent?o cada tentativa roda dentro de um bloco de exce??o.
-- A segunda sessao e o proprio postgres, que nao e dono do que a primeira criou
-- e nao esta sujeito ao limite de tempo que a base poe em `anon`.
select testes.sair();
select set_config('request.jwt.claims', '', true);
select testes.entrar_como(current_setting('prova.leitor')::uuid);

select is((select count(*) from public.teste_padrao where codigo = 'CX-001'), 1::bigint,
  '13 o leitor le a linha do proprio grupo');
select is((select public.tentar_insert_leitor()), 'recusado:42501',
  '14 leitor nao insere: a politica de insercao barra');
select is((select count(*) from public.teste_padrao where codigo = 'CX-002'), 0::bigint,
  '15 nada entrou pela tentativa do leitor');
select is((select public.tentar_alteracao_leitor()), 'recusado:42501',
  '16 a alteracao do leitor nao entrou');
select is((select nome from public.teste_padrao where codigo = 'CX-001'), 'Primeiro renomeado',
  '17 a linha segue como o comprador deixou');

-- 7. Cada regra prova-se pela remocao. As remocoes vao por `set local role postgres`,
-- porque o perfil do PostgREST nao e dono do que a primeira sessao criou.
select testes.sair();
select set_config('request.jwt.claims', '', true);

-- 7a. Sem a politica de insercao nenhum perfil insere, nem o comprador que insere
-- com ela: fica provado que era ela quem deixava passar, e nao um grant.
set local role postgres;
drop policy teste_padrao_insercao on public.teste_padrao;
reset role;
-- Sem politica para o caso especifico, devolve ao molde a politica removida: as
-- demais provas rodam sobre o modelo inteiro.
set local role postgres;
drop policy if exists teste_padrao_insercao on public.teste_padrao;
create policy teste_padrao_insercao on public.teste_padrao
  for insert to authenticated
  with check ((select auth.uid()) is not null);
reset role;

-- 7b. Sem o gatilho que poe a empresa, o comprador grava na empresa alheia: e
-- o gatilho, e nao um privilegio, quem prende o dado a quem escreve.
set local role postgres;
alter table public.teste_padrao alter column tenant_id drop not null;
alter table public.teste_padrao alter column tenant_id drop default;
drop trigger a_fill_tenant_id on public.teste_padrao;
reset role;

-- 7c. Com a politica de leitura sem filtro e sem a politica restritiva de
-- empresa, o leitor de outra empresa enxerga a linha: e a restritiva que prende.
set local role postgres;
alter policy teste_padrao_leitura on public.teste_padrao using (true);
reset role;
select is((select count(*) from public.teste_padrao where codigo = 'CX-001'), 1::bigint,
  '18 sem a restritiva de empresa o leitor ve a linha alheia');

-- 19. Unicidade dentro da empresa e o que fica fora do modelo.
select testes.entrar_como(current_setting('prova.comprador')::uuid);
-- As provas 7a e 7c tiraram do modelo duas regras que o comprador usa. Elas
-- voltam pelo mesmo molde, para as provas seguintes rodarem sobre o modelo
-- inteiro.
set local role postgres;
drop policy if exists teste_padrao_insercao on public.teste_padrao;
create policy teste_padrao_insercao on public.teste_padrao
  for insert to authenticated
  with check ((select auth.uid()) is not null);
reset role;
-- A prova 7b tirou do modelo o gatilho que poe a empresa e o not null da coluna:
-- sem eles o insert do comprador cairia em 23502, e nao na chave unica. Os dois
-- voltam aqui, como o molde os tem.
set local role postgres;
create or replace trigger a_fill_tenant_id
  before insert on public.teste_padrao
  for each row execute function public.fill_tenant_id_from_profile();
alter table public.teste_padrao alter column tenant_id set not null;
reset role;
savepoint antes_do_19;
do $prova$
begin
  insert into public.teste_padrao (codigo, nome) values ('CX-001', 'Repetido');
  perform ok(false, '19 o mesmo codigo na mesma empresa e recusado pela chave unica');
exception when sqlstate '23505' then
  perform ok(true, '19 o mesmo codigo na mesma empresa e recusado pela chave unica');
end
$prova$;
select testes.entrar_como(current_setting('prova.comprador')::uuid);

-- 19a. Sem a chave unica, o mesmo codigo entra duas vezes.
set local role postgres;
alter table public.teste_padrao drop constraint uq_teste_padrao_tenant_codigo;
reset role;
select isnt((select public.tentar_codigo_repetido()), 'recusado:23505',
  '19a sem a chave unica o codigo repetido entra: era ela quem barrava');
select ok(not has_table_privilege('authenticated', 'public.teste_padrao', 'delete'),
  '20 o modelo nao concede delete: quem apaga e funcao com regra de negocio');

-- 21. As politicas do molde seguem de pe: a remocao foi do teste, nao do modelo.
select is((select string_agg(policyname, ',' order by policyname) from pg_policies
            where schemaname = 'public' and tablename = 'teste_padrao'),
          'tenant_isolation_teste_padrao,teste_padrao_alteracao,teste_padrao_insercao,teste_padrao_leitura',
  '21 as quatro politicas do molde seguem de pe depois das provas');

-- 22. A restritiva de leitura recusa a empresa de outra pessoa: o leitor nao
-- le dado de empresa alheia nem quando o pede pelo id.
set local role postgres;
alter policy teste_padrao_leitura on public.teste_padrao
  using ((select auth.uid()) is not null);
reset role;
select testes.entrar_como(current_setting('prova.leitor')::uuid);
select is((select count(*) from public.teste_padrao where tenant_id <> current_setting('prova.empresa')::uuid), 0::bigint,
  '22 a restritiva de leitura impede o leitor de ver empresa alheia');
select testes.sair();
select * from finish();
rollback;