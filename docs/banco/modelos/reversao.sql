-- Modelo de reversão do Promo Comex (E017).
-- Só rodar em banco sem dado de produção; com dado, pedir decisão do dono.
-- Desfaz na ordem inversa da migração, de baixo para cima: primeiro o que
-- depende, depois o que é dependido.

-- Funções
revoke all on function public.[funcao](uuid) from authenticated, service_role;
drop function if exists public.[funcao](uuid);

-- Políticas por papel
drop policy if exists [tabela]_alteracao on public.[tabela];
drop policy if exists [tabela]_insercao on public.[tabela];
drop policy if exists [tabela]_leitura on public.[tabela];
-- Política restritiva
drop policy if exists tenant_isolation_[tabela] on public.[tabela];

-- Privilégios
revoke all on public.[tabela] from service_role, authenticated, anon;

-- Gatilhos
drop trigger if exists trg_[tabela]_updated_at on public.[tabela];
drop trigger if exists a_fill_tenant_id on public.[tabela];

-- Índices, comentários e tabela
drop index if exists public.idx_[tabela]_tenant_id;
drop table if exists public.[tabela];
