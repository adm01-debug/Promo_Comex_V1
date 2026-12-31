-- E030 ? os cinco buckets do Storage: existencia, privacidade, limite e tipos.
begin;
select plan(16);

select is((select count(*) from storage.buckets
            where id in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico')), 5::bigint,
  '1 os cinco buckets existem');

select is((select bool_or(public) from storage.buckets
            where id in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico')), false,
  '2 nenhum bucket e publico, nem o publico');

select is((select count(*) from storage.buckets
            where id in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico')
              and file_size_limit = 20971520), 5::bigint,
  '3 os cinco buckets tem limite de 20 MB');

select is((select file_size_limit from storage.buckets where id = 'documentos'), 20971520::bigint,
  '4 documentos: 20 MB');

-- Tipos restritos onde o contrato permite deduzir.
select is((select allowed_mime_types from storage.buckets where id = 'fotos'),
  array['image/jpeg', 'image/png', 'image/webp'],
  '5 fotos: so imagem');
select ok((select allowed_mime_types from storage.buckets where id = 'importacoes')
          <@ array['text/csv', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet'],
  '6 importacoes: so CSV e XLSX');
select ok((select allowed_mime_types from storage.buckets where id = 'relatorios')
          <@ array['text/csv', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'application/pdf'],
  '7 relatorios: so CSV, XLSX e PDF');
select is((select allowed_mime_types from storage.buckets where id = 'documentos'), null::text[],
  '8 documentos: sem restricao de tipo (a Aduana anexa XML)');
select is((select allowed_mime_types from storage.buckets where id = 'publico'), null::text[],
  '9 publico: sem restricao de tipo no bucket');

-- As unicas policies de storage.objects sao as do kit promo-tarefas (E018). As dos
-- cinco buckets sao da E204; ate la, nenhuma cita estes buckets.
select is((select count(*) from pg_policies
            where schemaname = 'storage' and tablename = 'objects'
              and policyname like 'tarefas_anexos%'), 2::bigint,
  '10 as unicas policies de storage.objects sao tarefas_anexos_ler e tarefas_anexos_enviar');
select is((select count(*) from pg_policies
            where schemaname = 'storage' and tablename = 'objects'
              and policyname not like 'tarefas_anexos%'), 0::bigint,
  '11 nenhuma policy de storage.objects criada antes da E204');

-- O service_role enxerga a linha que o teste grava; authenticated nao.
select testes.entrar_como_servico();
insert into storage.objects (bucket_id, name) values ('documentos', 'x/y/z.pdf');
select is((select count(*) from storage.objects where name = 'x/y/z.pdf'), 1::bigint,
  '12 service_role grava e le storage.objects');
select testes.sair();
select testes.entrar_como(gen_random_uuid());
select is((select count(*) from storage.objects where name = 'x/y/z.pdf'), 0::bigint,
  '13 authenticated nao enxerga o arquivo do outro bucket');
select throws_ok(
  $$insert into storage.objects (bucket_id, name) values ('publico', 'x/y/z.pdf')$$,
  '42501', null,
  '14 authenticated nao grava em storage.objects');
select testes.sair();

select ok(has_table_privilege('service_role', 'storage.objects', 'select'),
  '15 service_role le storage.objects');
select is((select count(*) from storage.buckets where public and id not in
            ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico')), 0::bigint,
  '16 nenhum outro bucket publico foi criado por esta migracao');

select * from finish();
rollback;