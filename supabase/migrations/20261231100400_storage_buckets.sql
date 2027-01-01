-- E030 ? os cinco buckets privados do Storage.
-- Fonte: plano/etapas/F01_supabase_base.md (E030) e
-- plano/contrato/regras_complementares.md (anexo de ate 20 MB).
--
-- Todos nascem privados, inclusive `publico`: nada e servido a `anon`. O que e
-- publico passa por funcao de borda com token e URL assinada com prazo.
-- As policies de storage.objects sao da E204; ate la so o service_role le e grava.
--
-- Convencao de caminho, igual a de anexo.caminho:
--   <tenant_id>/<entidade_tipo>/<entidade_id>/<uuid>-<nome>

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('documentos',  'documentos',  false, 20971520, null),
  ('fotos',       'fotos',       false, 20971520,
   array['image/jpeg', 'image/png', 'image/webp']),
  ('importacoes', 'importacoes', false, 20971520,
   array['text/csv', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet']),
  ('relatorios',  'relatorios',  false, 20971520,
   array['text/csv', 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', 'application/pdf']),
  ('publico',     'publico',     false, 20971520, null)
on conflict (id) do nothing;

-- Se o bucket ja existia com outro limite ou visibilidade, alinha ao contrato.
update storage.buckets
   set public = false,
       file_size_limit = 20971520
 where id in ('documentos', 'fotos', 'importacoes', 'relatorios', 'publico')
   and (public or file_size_limit is distinct from 20971520);