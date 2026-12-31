-- Desfaz: supabase/migrations/20261231100400_storage_buckets.sql
--
-- Remove os cinco buckets da E030, pela Storage API -- a unica porta que o
-- Supabase aceita (a tabela storage.buckets pertence a supabase_storage_admin
-- e o gatilho protect_buckets_delete recusa DELETE direto). Bucket com arquivo
-- dentro nao e apagado pela API sem force, como deve ser.
--
-- Antes de rodar, informe o endereco e a chave de servico por parametro de
-- sessao (o caminho de segredos do repositorio, nunca no arquivo):
--   set comex.sb_url = 'https://<projeto>.supabase.co';
--   set comex.sb_key = '<service_role>';
-- Sem a chave o script para antes de apagar qualquer coisa.
begin;

do $rb$
declare
  v_url text := nullif(current_setting('comex.sb_url', true), '');
  v_key text := nullif(current_setting('comex.sb_key', true), '');
  v_id  text;
  v_resp record;
begin
  if to_regclass('storage.buckets') is null then
    raise exception 'E030 rollback: storage.buckets nao existe';
  end if;
  if v_key is null then
    raise exception 'E030 rollback: defina comex.sb_key (chave de servico) antes de rodar';
  end if;
  if v_url is null then
    raise exception 'E030 rollback: defina comex.sb_url antes de rodar';
  end if;
  for v_id in
    select b.id from storage.buckets b
     where b.id in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico')
  loop
    select * into v_resp from net.http_delete(
      url := rtrim(v_url, '/') || '/storage/v1/bucket/' || v_id,
      headers := array[
        net.http_header('Authorization', 'Bearer ' || v_key),
        net.http_header('apikey', v_key)]);
    if v_resp.status_code is null or v_resp.status_code not between 200 and 299 then
      raise exception 'E030 rollback: a Storage API recusou o bucket % (HTTP %)',
        v_id, coalesce(v_resp.status_code::text, 'sem resposta');
    end if;
  end loop;
end;
$rb$;

commit;
