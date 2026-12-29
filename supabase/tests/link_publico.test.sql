-- E034 — link_publico
begin;

create extension if not exists pgtap;

select plan(24);

select has_table('public', 'link_publico', 'tabela link_publico existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'link_publico'),
  19, 'as 15 colunas do contrato e as quatro padrão que a tabela usa');

select ok(
  not exists (select 1 from information_schema.columns
               where table_schema = 'public' and table_name = 'link_publico'
                 and column_name in ('token', 'token_plano')),
  'nenhuma coluna guarda o token em claro');

select has_index('public', 'link_publico', 'uq_link_publico_token_hash',
                 'o hash do token é único');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.link_publico'::regclass and contype = 'c'),
  array['ck_link_publico_entidade_tipo', 'ck_link_publico_expira', 'ck_link_publico_tipo'],
  'as três restrições de regra do plano');

select is(
  (select count(*)::int from pg_policies
    where schemaname = 'public' and tablename = 'link_publico'),
  2, 'só a política de empresa e a de leitura: escrever é só pela função da E192');

select ok(
  has_table_privilege('authenticated', 'public.link_publico', 'select')
  and not has_table_privilege('authenticated', 'public.link_publico', 'insert')
  and not has_table_privilege('authenticated', 'public.link_publico', 'update')
  and not has_table_privilege('authenticated', 'public.link_publico', 'delete'),
  'authenticated só lê');

select ok(
  not has_table_privilege('anon', 'public.link_publico', 'select'),
  'anon nem lê: quem lê pelo token é a função da E192');

-- Como roda a função da E192: sem usuário na sessão, como dona.
select set_config('e034.tenant', testes.criar_empresa('Empresa Teste E034')::text, false);

select lives_ok(
  format($insert$
    insert into public.link_publico (tenant_id, tipo, entidade_tipo, entidade_id, token_hash,
             destinatario_email, expira_em)
    values (%L, 'cotacao', 'rfq_convite', gen_random_uuid(),
            encode(hmac('token-e034-a', 'pepper-e034', 'sha256'), 'hex'),
            'fornecedor@exemplo.test', now() + interval '7 days')
  $insert$, current_setting('e034.tenant')::uuid),
  'a função cria o link sem usuário na sessão');

select is(
  (select idioma from public.link_publico),
  'pt', 'o idioma nasce em português');

select is(
  (select acessos from public.link_publico),
  0, 'o contador de acessos nasce em zero');

-- Incremento de acesso: sem usuário na sessão o gatilho deixa passar.
select lives_ok(
  'update public.link_publico set acessos = acessos + 1, ultimo_acesso_em = now()',
  'a função conta o acesso');

select throws_ok(
  format($insert$
    insert into public.link_publico (tenant_id, tipo, entidade_tipo, entidade_id, token_hash, expira_em)
    values (%L, 'cotacao', 'rfq_convite', gen_random_uuid(),
            encode(hmac('token-e034-a', 'pepper-e034', 'sha256'), 'hex'), now() + interval '7 days')
  $insert$, current_setting('e034.tenant')::uuid),
  '23505', null, 'recusa o mesmo hash de token');

select throws_ok(
  format($insert$
    insert into public.link_publico (tenant_id, tipo, entidade_tipo, entidade_id, token_hash, expira_em)
    values (%L, 'orcamento', 'rfq_convite', gen_random_uuid(),
            encode(hmac('token-e034-b', 'pepper-e034', 'sha256'), 'hex'), now() + interval '7 days')
  $insert$, current_setting('e034.tenant')::uuid),
  '23514', null, 'recusa tipo fora do domínio');

select throws_ok(
  format($insert$
    insert into public.link_publico (tenant_id, tipo, entidade_tipo, entidade_id, token_hash, expira_em)
    values (%L, 'cotacao', 'fornecedor_exterior', gen_random_uuid(),
            encode(hmac('token-e034-c', 'pepper-e034', 'sha256'), 'hex'), now() + interval '7 days')
  $insert$, current_setting('e034.tenant')::uuid),
  '23514', null, 'recusa entidade fora dos quatro tipos do contrato');

select throws_ok(
  format($insert$
    insert into public.link_publico (tenant_id, tipo, entidade_tipo, entidade_id, token_hash, expira_em)
    values (%L, 'cotacao', 'rfq_convite', gen_random_uuid(),
            encode(hmac('token-e034-d', 'pepper-e034', 'sha256'), 'hex'), now() - interval '1 day')
  $insert$, current_setting('e034.tenant')::uuid),
  '23514', null, 'recusa link que já nasce vencido');

-- Revogação com usuário na sessão (é assim que a função da E192 roda).
select set_config('e034.coordenador', testes.criar_usuario(
  'coord.e034@exemplo.test', 'coordinator', current_setting('e034.tenant')::uuid)::text, false);

select testes.sair();
select testes.entrar_como(current_setting('e034.coordenador')::uuid);

select is(
  (select count(*)::int from public.link_publico),
  1, 'coordenador lê o link da empresa');

select throws_ok(
  'update public.link_publico set revogado_em = now()',
  '42501', null, 'nem o coordenador revoga à mão: a revogação passa pela função da E192');

select throws_ok(
  'update public.link_publico set expira_em = now() + interval ''30 days''',
  '42501', null, 'coordenador não estica o prazo à mão');

-- A função da E192 roda como dona, com o usuário na sessão: é esse o caminho.
-- Com o papel de dona, sem tocar em request.jwt.claims: a função da E192 roda
-- como dona, mas o usuário que chamou continua na sessao (auth.uid()).
select set_config('role', 'postgres', true);

select lives_ok(
  'update public.link_publico set revogado_em = now()',
  'a função de revogar grava a revogação como dona');

select is(
  (select revogado_por from public.link_publico),
  current_setting('e034.coordenador')::uuid, 'a revogação grava quem revogou');

select throws_ok(
  'update public.link_publico set revogado_em = now()',
  '22023', null, 'link já revogado não é revogado de novo');

-- Leitor e comprador.
select testes.sair();
select set_config('e034.leitor', testes.criar_usuario(
  'viewer.e034@exemplo.test', 'viewer', current_setting('e034.tenant')::uuid)::text, false);
select testes.sair();
select testes.entrar_como(current_setting('e034.leitor')::uuid);

select is(
  (select count(*)::int from public.link_publico),
  0, 'leitor não vê link nenhum');

select throws_ok(
  'update public.link_publico set revogado_em = now()',
  '42501', null, 'leitor não revoga');

select * from finish();
rollback;
