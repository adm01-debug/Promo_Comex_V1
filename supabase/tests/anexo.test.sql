-- E035 — anexo
begin;

create extension if not exists pgtap;

select plan(37);

select has_table('public', 'anexo', 'tabela anexo existe');

select is(
  (select count(*)::int from information_schema.columns
    where table_schema = 'public' and table_name = 'anexo'),
  24, '16 colunas do contrato, 2 de cancelamento e as 6 padrão');

select is(
  (select array_agg(conname::text order by conname collate "C") from pg_constraint
    where conrelid = 'public.anexo'::regclass and contype = 'c'),
  array['ck_anexo_bucket', 'ck_anexo_caminho_empresa', 'ck_anexo_cancelamento',
        'ck_anexo_entidade_tipo', 'ck_anexo_hash', 'ck_anexo_tamanho'],
  'as seis restrições de regra do plano');

select has_index('public', 'anexo', 'uq_anexo_bucket_caminho', 'o par bucket e caminho é único');

select ok(
  exists (
    select 1 from pg_constraint
     where conname = 'anexo_enviado_por_link_id_fkey'
       and conrelid = 'public.anexo'::regclass
       and confrelid = 'public.link_publico'::regclass
  ),
  'o anexo que veio de link público aponta para link_publico');

select ok(
  exists (
    select 1 from pg_constraint
     where conname = 'anexo_substitui_id_fkey'
       and confrelid = 'public.anexo'::regclass
  ),
  'a versão nova aponta para o anexo substituído');

select is(
  (select array_agg(indexname::text order by indexname collate "C") from pg_indexes
    where schemaname = 'public' and tablename = 'anexo'
      and indexname in ('idx_anexo_entidade', 'idx_anexo_enviado_por',
                        'idx_anexo_enviado_por_link_id', 'idx_anexo_substitui_id',
                        'idx_anexo_tenant_id')),
  array['idx_anexo_entidade', 'idx_anexo_enviado_por', 'idx_anexo_enviado_por_link_id',
        'idx_anexo_substitui_id', 'idx_anexo_tenant_id'],
  'os cinco índices do plano');

select is(
  (select array_agg(policyname::text order by policyname collate "C") from pg_policies
    where schemaname = 'public' and tablename = 'anexo'),
  array['anexo_alteracao', 'anexo_insercao', 'anexo_leitura', 'tenant_isolation_anexo'],
  'as quatro políticas do plano');

select ok(
  has_table_privilege('authenticated', 'public.anexo', 'select')
  and has_table_privilege('authenticated', 'public.anexo', 'insert')
  and has_table_privilege('authenticated', 'public.anexo', 'update')
  and not has_table_privilege('authenticated', 'public.anexo', 'delete'),
  'authenticated lê, insere e altera, e não apaga');

select ok(
  not has_table_privilege('anon', 'public.anexo', 'select')
  and not has_table_privilege('anon', 'public.anexo', 'insert'),
  'anon não tem acesso: anexo nunca é público');

-- ------------------------------------------------------------------ dados
select set_config('e035.tenant', testes.criar_empresa('Empresa Teste E035')::text, false);
select set_config('e035.outra', testes.criar_empresa('Outra Empresa E035')::text, false);
select set_config('e035.processo', gen_random_uuid()::text, false);
select set_config('e035.processo2', gen_random_uuid()::text, false);

select set_config('e035.comprador', testes.criar_usuario(
  'buyer.e035@exemplo.test', 'buyer', current_setting('e035.tenant')::uuid)::text, false);
select set_config('e035.assistente', testes.criar_usuario(
  'assistente.e035@exemplo.test', 'assistente', current_setting('e035.tenant')::uuid)::text, false);
select set_config('e035.coordenador', testes.criar_usuario(
  'coord.e035@exemplo.test', 'coordinator', current_setting('e035.tenant')::uuid)::text, false);
select set_config('e035.leitor', testes.criar_usuario(
  'viewer.e035@exemplo.test', 'viewer', current_setting('e035.tenant')::uuid)::text, false);
select set_config('e035.forasteiro', testes.criar_usuario(
  'fora.e035@exemplo.test', 'buyer', current_setting('e035.outra')::uuid)::text, false);

-- Comprador anexa ao processo.
select testes.entrar_como(current_setting('e035.comprador')::uuid);

select lives_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('processo_importacao', %L, 'documentos',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-proforma.pdf',
            'proforma.pdf', 'application/pdf', 1024, repeat('a', 64))
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.tenant'), current_setting('e035.processo')),
  'comprador anexa arquivo a um processo');

select is(
  (select count(*)::int from public.anexo),
  1, 'comprador lê o que anexou');

select is(
  (select enviado_por from public.anexo limit 1),
  current_setting('e035.comprador')::uuid,
  'o gatilho grava quem enviou');

select is(
  (select versao from public.anexo limit 1),
  1::smallint, 'a primeira versão é 1');

select set_config('e035.anexo', (select id::text from public.anexo limit 1), false);

-- Versão 2 com substitui_id.
select lives_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256, substitui_id)
    values ('processo_importacao', %L, 'documentos',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-proforma-v2.pdf',
            'proforma-v2.pdf', 'application/pdf', 2048, repeat('b', 64), %L)
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.tenant'), current_setting('e035.processo'),
    current_setting('e035.anexo')),
  'comprador envia a segunda versão apontando a primeira');

select is(
  (select versao from public.anexo
    where substitui_id = current_setting('e035.anexo')::uuid),
  2::smallint, 'a versão nova recebe versão 2');

select throws_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256, substitui_id)
    values ('processo_importacao', %L, 'documentos',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-outra.pdf',
            'outra.pdf', 'application/pdf', 512, repeat('c', 64), %L)
  $sql$,
    current_setting('e035.processo2'),
    current_setting('e035.tenant'), current_setting('e035.processo2'),
    current_setting('e035.anexo')),
  '22023', null, 'substituir anexo de outra entidade é recusado');

-- Restrições.
select throws_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('processo_importacao', %L, 'comprovantes',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-x.pdf',
            'x.pdf', 'application/pdf', 100, repeat('d', 64))
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.tenant'), current_setting('e035.processo')),
  '23514', null, 'bucket fora da lista é recusado');

select throws_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('processo_importacao', %L, 'documentos',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-y.pdf',
            'y.pdf', 'application/pdf', 100, repeat('e', 64))
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.outra'), current_setting('e035.processo')),
  '23514', null, 'caminho com a empresa de outra empresa é recusado');

select throws_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('processo_importacao', %L, 'documentos',
            (select caminho from public.anexo where versao = 1), 'z.pdf',
            'application/pdf', 100, repeat('f', 64))
  $sql$,
    current_setting('e035.processo')),
  '23505', null, 'o mesmo par bucket e caminho não entra duas vezes');

select throws_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('processo_importacao', %L, 'documentos',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-h.pdf',
            'h.pdf', 'application/pdf', 100, 'NAO-HEX')
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.tenant'), current_setting('e035.processo')),
  '23514', null, 'hash que não é hexadecimal minúsculo é recusado');

-- Leitor não insere.
select testes.entrar_como(current_setting('e035.leitor')::uuid);

select throws_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('processo_importacao', %L, 'documentos',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-l.pdf',
            'l.pdf', 'application/pdf', 100, repeat('1', 64))
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.tenant'), current_setting('e035.processo')),
  '42501', null, 'leitor vê o anexo mas não insere');

select is(
  (select count(*)::int from public.anexo),
  2, 'leitor lê os dois anexos do processo');

-- Assistente não lê anexo de dado bancário nem de câmbio.
select testes.entrar_como(current_setting('e035.assistente')::uuid);

select throws_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('fornecedor_dado_bancario', %L, 'documentos',
            %L || '/fornecedor_dado_bancario/' || %L || '/' || gen_random_uuid() || '-c.pdf',
            'c.pdf', 'application/pdf', 100, repeat('2', 64))
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.tenant'), current_setting('e035.processo')),
  '42501', null, 'assistente não anexa a dado bancário');

select is(
  (select count(*)::int from public.anexo where entidade_tipo = 'contrato_cambio'),
  0, 'assistente não lê anexo de contrato de câmbio');

-- Comprador não cancela anexo de outro; coordenador cancela com motivo.
select testes.entrar_como(current_setting('e035.comprador')::uuid);

select set_config('e035.anexo2',
  (select id::text from public.anexo where substitui_id = current_setting('e035.anexo')::uuid),
  false);

select testes.entrar_como(current_setting('e035.coordenador')::uuid);

select lives_ok(
  format($sql$
    insert into public.anexo
      (entidade_tipo, entidade_id, bucket, caminho, nome_arquivo, tipo_mime,
       tamanho_bytes, hash_sha256)
    values ('processo_importacao', %L, 'documentos',
            %L || '/processo_importacao/' || %L || '/' || gen_random_uuid() || '-coord.pdf',
            'coord.pdf', 'application/pdf', 300, repeat('3', 64))
  $sql$,
    current_setting('e035.processo'),
    current_setting('e035.tenant'), current_setting('e035.processo')),
  'coordenador anexa ao processo do comprador');

select throws_ok(
  format($sql$
    update public.anexo set cancelado_em = now(), motivo_cancelamento = ''
     where id = %L
  $sql$, current_setting('e035.anexo2')),
  '23514', null, 'coordenador que não enviou precisa informar o motivo');

select lives_ok(
  format($sql$
    update public.anexo
       set cancelado_em = now(), motivo_cancelamento = 'Arquivo ilegível'
     where id = %L
  $sql$, current_setting('e035.anexo2')),
  'coordenador cancela o anexo do comprador com motivo');

select is(
  (select cancelado_por from public.anexo where id = current_setting('e035.anexo2')::uuid),
  current_setting('e035.coordenador')::uuid,
  'o cancelamento grava quem cancelou');

-- Quem enviou cancela sem motivo e recebe o texto padrão.
select testes.entrar_como(current_setting('e035.comprador')::uuid);

select lives_ok(
  format($sql$
    update public.anexo set cancelado_em = now() where id = %L
  $sql$, current_setting('e035.anexo')),
  'quem enviou cancela sem escrever motivo');

select is(
  (select motivo_cancelamento from public.anexo where id = current_setting('e035.anexo')::uuid),
  'Removido por quem enviou', 'sem motivo, o texto é "Removido por quem enviou"');

select throws_ok(
  format($sql$
    update public.anexo set hash_sha256 = repeat('9', 64) where id = %L
  $sql$, current_setting('e035.anexo')),
  '22023', null, 'o hash do arquivo não muda depois de gravado');

select throws_ok(
  format($sql$
    update public.anexo set cancelado_em = null, motivo_cancelamento = null where id = %L
  $sql$, current_setting('e035.anexo')),
  '22023', null, 'anexo cancelado não volta atrás');

-- Usuário de outro grupo não vê nada.
select testes.entrar_como(current_setting('e035.forasteiro')::uuid);

select is(
  (select count(*)::int from public.anexo),
  0, 'usuário de outra empresa lê zero anexos');

select is(
  (select count(*)::int from public.anexo a
    join public.tenants t on t.id = a.tenant_id),
  0, 'usuário de outra empresa tem 0 anexos visíveis pela empresa');

-- O comprador não cancela anexo alheio.
select testes.entrar_como(current_setting('e035.comprador')::uuid);
select set_config('e035.anexo3',
  (select id::text from public.anexo where nome_arquivo = 'coord.pdf'), false);

select lives_ok(
  format($sql$
    update public.anexo
       set cancelado_em = now(), motivo_cancelamento = 'invasão'
     where id = %L
  $sql$, current_setting('e035.anexo3')),
  'o comprador não alcança o anexo alheio: a política de alteração não o deixa tocar');

select is(
  (select cancelado_em from public.anexo where id = current_setting('e035.anexo3')::uuid),
  null::timestamptz, 'o anexo do coordenador continua sem cancelamento');

select testes.sair();

select * from finish();
rollback;
