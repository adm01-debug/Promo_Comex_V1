-- E0xx - Corrige as provas que reprovavam o banco ja montado.
--
-- Nao edita texto ja aplicado: as tres migrations abaixo continuam iguais as
-- da main e esta entra depois delas. Cada correcao nasceu de uma medicao num
-- banco de ensaio com a imagem supabase/postgres.
--
-- 1. E024, chave mestra. A prova exigia `chave_mestra_alvo` vazia. Errado por
--    construcao: quem declara o alvo e a migration que cria a tabela protegida
--    (a primeira e a importador_nacional, 20261229130000). O que vale exigir e
--    que todo alvo aponte para uma chave que existe.
-- 2. E026, auditoria. As duas politicas nasceram em 20261228200000 com nome em
--    portugues acentuado. Nome acentuado e fragil em dump, restauracao e
--    mudanca de codificacao: aqui entram com nome em ASCII.
-- 3. E039, log de chamada. A prova recusava chave estrangeira "ainda". Depois
--    da E167 esse defeito deixa de ser defeito: a prova passa a perguntar pelo
--    registro da fase (public.comex_fase_aplicada), e nao pela existencia da
--    tabela public.comentario.
begin;

-- 1. E024 ------------------------------------------------------------------
do $e024$
declare
  v_n integer;
  v_ref integer;
begin
  if to_regclass('public.chave_mestra_alvo') is null then
    raise exception 'E024: public.chave_mestra_alvo ausente';
  end if;

  -- Alvo que aponta para tabela inexistente e erro de cadastro, nao estado.
  select count(*) into v_n
    from public.chave_mestra_alvo a
   where to_regclass(a.tabela) is null;
  if v_n <> 0 then
    raise exception 'E024: % alvo(s) em chave_mestra_alvo apontam para tabela inexistente', v_n;
  end if;

  -- Todo alvo precisa apontar para a tabela que a chave do dono cobre.
  select count(*) into v_n
    from public.chave_mestra_alvo a
    left join public.chave_mestra_registro r on r.entidade = a.entidade
   where r.entidade is null;
  if v_n <> 0 then
    raise exception 'E024: % alvo(s) com entidade fora de chave_mestra_registro', v_n;
  end if;

  -- Banco de ensaio sobe so com a estrutura e fica com 0 linhas; banco com
  -- carga tem as 9 entidades. Os dois estados sao legitimos: o que nao pode e
  -- ficar no meio (1 a 8), que faria um alvo valido ser recusado em silencio.
  select count(*) into v_n from public.chave_mestra_registro;
  if v_n <> 0 and v_n <> 9 then
    raise exception 'E024: chave_mestra_registro com % linhas (esperado 0 sem carga ou 9 completo)', v_n;
  end if;

  if has_table_privilege('authenticated', 'public.chave_mestra_registro', 'SELECT')
     or has_table_privilege('authenticated', 'public.chave_mestra_registro', 'INSERT')
     or has_table_privilege('authenticated', 'public.chave_mestra_alvo', 'INSERT') then
    raise exception 'E024: authenticated com privilegio no catalogo de chaves';
  end if;

  select count(*) into v_ref
    from pg_constraint
   where conrelid = 'public.chave_mestra_alvo'::regclass
     and contype = 'c'
     and conname = 'chave_mestra_alvo_tabela_qualificada';
  if v_ref = 0 then
    raise exception 'E024: alvo sem a trava de nome qualificado (schema.tabela)';
  end if;
end
$e024$;

-- 2. E026 ------------------------------------------------------------------
drop policy if exists "Administrador lê a trilha do próprio grupo" on public.audit_logs;
drop policy if exists audit_logs_admin_leitura_grupo on public.audit_logs;
create policy audit_logs_admin_leitura_grupo
on public.audit_logs for select to authenticated
using (
  public.has_role(auth.uid(), 'admin')
  and (tenant_id is null or public.tenant_in_my_group(tenant_id))
);

drop policy if exists "Administrador lê os eventos de segurança do próprio grupo" on public.security_logs;
drop policy if exists security_logs_admin_leitura_grupo on public.security_logs;
create policy security_logs_admin_leitura_grupo
on public.security_logs for select to authenticated
using (
  public.has_role(auth.uid(), 'admin')
  and (tenant_id is null or public.tenant_in_my_group(tenant_id))
);

do $e026$
declare
  v_audit integer;
  v_seg integer;
begin
  select count(*) into v_audit from pg_policies
   where schemaname = 'public' and tablename = 'audit_logs'
     and policyname = 'audit_logs_admin_leitura_grupo';
  select count(*) into v_seg from pg_policies
   where schemaname = 'public' and tablename = 'security_logs'
     and policyname = 'security_logs_admin_leitura_grupo';
  if v_audit <> 1 or v_seg <> 1 then
    raise exception 'E026: politica de leitura ausente (audit_logs=%, security_logs=%)', v_audit, v_seg;
  end if;

  -- Sem nome acentuado sobrando: duas politicas de leitura somariam permissoes.
  select count(*) into v_audit from pg_policies
   where schemaname = 'public' and tablename in ('audit_logs', 'security_logs')
     and policyname !~ '^[a-z_]+$';
  if v_audit <> 0 then
    raise exception 'E026: % politica(s) com nome fora do padrao ASCII nas tabelas de auditoria', v_audit;
  end if;
end
$e026$;

-- 3. E039 ------------------------------------------------------------------
do $e039$
declare
  v_fk integer;
  v_etapa boolean := false;
begin
  if to_regclass('public.integracao_chamada_log') is null then
    raise exception 'E039: tabela public.integracao_chamada_log ausente';
  end if;

  -- A E167 (plano/contrato/fks_tardias.md) e a etapa que poe a chave
  -- estrangeira de execucao nesta tabela. Depois dela a trava abaixo nao vale.
  if exists (select 1 from pg_proc p join pg_namespace n on n.oid = p.pronamespace
              where n.nspname = 'public' and p.proname = 'comex_fase_aplicada') then
    begin
      execute 'select public.comex_fase_aplicada($1, $2)' into v_etapa using 'F12', 'E167';
    exception when others then
      v_etapa := false;
    end;
  end if;

  if not v_etapa then
    select count(*) into v_fk from pg_constraint
     where conrelid = 'public.integracao_chamada_log'::regclass and contype = 'f';
    if v_fk <> 0 then
      raise exception 'E039: integracao_chamada_log nao pode ter a chave de execucao antes da E167 (tem %)', v_fk;
    end if;
  end if;
end
$e039$;

commit;
