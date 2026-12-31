-- Desfaz: supabase/migrations/20261231100400_storage_buckets.sql
--
-- Remove os cinco buckets da E030 pela Storage API. A tabela storage.buckets
-- pertence a `supabase_storage_admin` e o gatilho `protect_buckets_delete`
-- recusa DELETE direto ("Use the Storage API instead"); o dono nao pode ser
-- trocado por `postgres`. Bucket com arquivo dentro nao e apagado pela API
-- sem force, como deve ser.
--
-- Quem reverte apaga pela Storage API com a chave de servico do ambiente:
--
--   curl -X DELETE "$SUPABASE_URL/storage/v1/bucket/<id>" \
--     -H "Authorization: Bearer $SUPABASE_SERVICE_ROLE_KEY" \
--     -H "apikey: $SUPABASE_SERVICE_ROLE_KEY"
--
-- e confere por este script que nenhum dos cinco ids continua em storage.buckets.
begin;

do $rb$
declare
  v_ids text[] := array['documentos', 'fotos', 'importacoes', 'relatorios', 'publico'];
  v_existem text;
begin
  if to_regclass('storage.buckets') is null then
    return;
  end if;
  select string_agg(id, ', ' order by id) into v_existem
    from storage.buckets where id = any (v_ids);
  if v_existem is not null then
    raise exception 'E030 rollback: bucket(s) da E030 ainda existem: %. Remova pela Storage API (ver cabecalho do arquivo)', v_existem;
  end if;
end;
$rb$;

commit;
