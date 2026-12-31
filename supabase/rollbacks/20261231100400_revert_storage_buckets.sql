-- Desfaz: supabase/migrations/20261231100400_storage_buckets.sql
--
-- Remove os cinco buckets da E030. Nenhum objeto e apagado a mao: se houver
-- arquivo gravado no bucket, o delete falha por chave estrangeira, como deve.
begin;

delete from storage.buckets
 where id in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico');

commit;