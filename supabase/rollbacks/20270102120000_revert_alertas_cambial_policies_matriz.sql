-- Reversao da alinhacao de politicas de alerta e exposicao_cambial a matriz (G19/G22).
-- Volta ao estado das migrations originais (policy `<tabela>_acesso` FOR ALL e grant all).
begin;

drop policy if exists alerta_leitura on public.alerta;
drop policy if exists alerta_acesso on public.alerta;
create policy alerta_acesso on public.alerta
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));
revoke all on public.alerta from anon;
grant all on public.alerta to authenticated;

drop policy if exists exposicao_cambial_leitura on public.exposicao_cambial;
drop policy if exists exposicao_cambial_insercao on public.exposicao_cambial;
drop policy if exists exposicao_cambial_alteracao on public.exposicao_cambial;
drop policy if exists exposicao_cambial_acesso on public.exposicao_cambial;
create policy exposicao_cambial_acesso on public.exposicao_cambial
  for all to authenticated
  using (tenant_in_my_group(tenant_id))
  with check (tenant_in_my_group(tenant_id));
revoke all on public.exposicao_cambial from anon;
grant all on public.exposicao_cambial to authenticated;

commit;