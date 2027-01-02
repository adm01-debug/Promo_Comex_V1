-- E151 / E164 / G19 / G22: politicas de alerta e exposicao_cambial alinhadas
-- a matriz de permissoes (docs/banco/matriz_de_permissoes.md, regras 2, 4, 5 e 8).
--
-- Causa: a migration original (20261230140600_alerta.sql e
-- 20261230130500_exposicao_cambial.sql) criou a policy `<tabela>_acesso` FOR ALL
-- e deu `grant all` a authenticated. Isso deixa qualquer usuario da empresa
-- inserir, alterar e apagar alerta direto na tabela, quando o contrato (G22,
-- regra 5) diz que alerta "so nasce por funcao" (nenhuma politica de escrita),
-- e deixa leitor e assistente lerem exposicao cambial (G19: so comprador,
-- coordenador, financeiro, diretor e administrador leem; escrita so financeiro
-- e administrador). A restritiva tenant_isolation_<tabela> permanece e e a
-- trava de empresa (tenant_in_my_group), igual as demais policies do banco.

begin;

-- 1. alerta: leitura para todos os papeis da empresa; escrita so por funcao.
alter table public.alerta enable row level security;

drop policy if exists alerta_acesso on public.alerta;
drop policy if exists alerta_leitura on public.alerta;
create policy alerta_leitura on public.alerta
  for select to authenticated
  using (
    public.comex_papel_em(array['admin', 'coordinator', 'buyer', 'assistente',
                                 'finance', 'diretor', 'viewer']::public.app_role[])
    and tenant_in_my_group(tenant_id)
  );

revoke all on public.alerta from anon;
revoke insert, update, delete, truncate, references, trigger on public.alerta from authenticated;
grant select on public.alerta to authenticated;
grant all on public.alerta to service_role;

-- 2. exposicao_cambial: leitura e escrita so financeiro e administrador (G19).
alter table public.exposicao_cambial enable row level security;

drop policy if exists exposicao_cambial_acesso on public.exposicao_cambial;
drop policy if exists exposicao_cambial_leitura on public.exposicao_cambial;
drop policy if exists exposicao_cambial_insercao on public.exposicao_cambial;
drop policy if exists exposicao_cambial_alteracao on public.exposicao_cambial;

create policy exposicao_cambial_leitura on public.exposicao_cambial
  for select to authenticated
  using (public.comex_ve_financeiro() and tenant_in_my_group(tenant_id));

create policy exposicao_cambial_insercao on public.exposicao_cambial
  for insert to authenticated
  with check (public.comex_edita_financeiro() and tenant_in_my_group(tenant_id));

create policy exposicao_cambial_alteracao on public.exposicao_cambial
  for update to authenticated
  using (public.comex_edita_financeiro() and tenant_in_my_group(tenant_id))
  with check (public.comex_edita_financeiro() and tenant_in_my_group(tenant_id));

revoke all on public.exposicao_cambial from anon;
revoke delete, truncate, references, trigger on public.exposicao_cambial from authenticated;
grant select, insert, update on public.exposicao_cambial to authenticated;
grant all on public.exposicao_cambial to service_role;

-- 3. Prova dentro da migration: as policies e os grants conferem com a matriz.
do $prova$
declare
  v_falhas text[] := '{}';
begin
  if not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'alerta'
       and policyname = 'alerta_leitura' and cmd = 'SELECT'
  ) then
    v_falhas := v_falhas || array['alerta sem policy de leitura'];
  end if;
  if exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'alerta'
       and permissive = 'PERMISSIVE' and cmd in ('INSERT', 'UPDATE', 'DELETE', 'ALL')
  ) then
    v_falhas := v_falhas || array['alerta ainda tem policy de escrita direta'];
  end if;
  if not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'alerta'
       and policyname = 'tenant_isolation_alerta' and permissive = 'RESTRICTIVE'
  ) then
    v_falhas := v_falhas || array['alerta sem restritiva tenant_isolation_alerta'];
  end if;
  if has_table_privilege('authenticated', 'public.alerta', 'insert')
     or has_table_privilege('authenticated', 'public.alerta', 'update')
     or has_table_privilege('authenticated', 'public.alerta', 'delete') then
    v_falhas := v_falhas || array['authenticated ainda escreve em alerta'];
  end if;
  if not has_table_privilege('authenticated', 'public.alerta', 'select') then
    v_falhas := v_falhas || array['authenticated nao le alerta'];
  end if;
  if not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'exposicao_cambial'
       and policyname = 'exposicao_cambial_leitura' and cmd = 'SELECT'
  ) or not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'exposicao_cambial'
       and policyname = 'exposicao_cambial_insercao' and cmd = 'INSERT'
  ) or not exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'exposicao_cambial'
       and policyname = 'exposicao_cambial_alteracao' and cmd = 'UPDATE'
  ) then
    v_falhas := v_falhas || array['exposicao_cambial sem as tres policies da matriz'];
  end if;
  if exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'exposicao_cambial'
       and permissive = 'PERMISSIVE' and cmd = 'ALL'
  ) then
    v_falhas := v_falhas || array['exposicao_cambial ainda tem policy FOR ALL'];
  end if;
  if exists (
    select 1 from pg_policies
     where schemaname = 'public' and tablename = 'exposicao_cambial'
       and permissive = 'PERMISSIVE' and cmd = 'DELETE'
  ) then
    v_falhas := v_falhas || array['exposicao_cambial tem policy de DELETE'];
  end if;
  if has_table_privilege('authenticated', 'public.exposicao_cambial', 'delete') then
    v_falhas := v_falhas || array['authenticated ainda apaga exposicao_cambial'];
  end if;
  if has_table_privilege('anon', 'public.exposicao_cambial', 'select')
     or has_table_privilege('anon', 'public.alerta', 'select') then
    v_falhas := v_falhas || array['anon le tabela financeira/alerta'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'G19/G22 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;