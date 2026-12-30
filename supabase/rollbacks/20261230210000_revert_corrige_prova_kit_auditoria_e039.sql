-- Desfaz: supabase/migrations/20261230210000_corrige_prova_kit_auditoria_e039.sql
--
-- Esta migration nao cria tabela, coluna nem indice: ela so troca o texto das
-- provas e o nome das policies. Desfazer = devolver as policies ao nome que a
-- 20261228200000_auditoria.sql lhes deu. As provas voltam sozinhas com o texto
-- original da main, entao nao ha objeto de banco a recriar.
begin;

drop policy if exists audit_logs_admin_leitura_grupo on public.audit_logs;
drop policy if exists security_logs_admin_leitura_grupo on public.security_logs;

create policy "Administrador lê a trilha do próprio grupo" on public.audit_logs
  for select to authenticated
  using (
    public.has_role(auth.uid(), 'admin')
    and (tenant_id is null or public.tenant_in_my_group(tenant_id))
  );

create policy "Administrador lê os eventos de segurança do próprio grupo" on public.security_logs
  for select to authenticated
  using (
    public.has_role(auth.uid(), 'admin')
    and (tenant_id is null or public.tenant_in_my_group(tenant_id))
  );

commit;