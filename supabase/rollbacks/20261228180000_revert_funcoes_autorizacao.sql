begin;

-- Reversão da E025: tira perfil_atual e as funções de autorização do Comex.
-- Ordem inversa da criação (perfil_atual depende de current_tenant_id, que fica;
-- as cinco perguntas dependem de comex_papel_em).

-- As perguntas abaixo vivem dentro de politicas do Comex: elas saem antes.
do $politicas$
declare
  r record;
begin
  for r in
    select schemaname, tablename, policyname
      from pg_policies
     where schemaname = 'public'
       and (coalesce(qual, '') ~ 'comex_papel_em|comex_ve_financeiro|comex_edita_financeiro|comex_ve_dado_bancario|comex_pode_forcar_etapa|comex_pode_configurar|perfil_atual'
         or coalesce(with_check, '') ~ 'comex_papel_em|comex_ve_financeiro|comex_edita_financeiro|comex_ve_dado_bancario|comex_pode_forcar_etapa|comex_pode_configurar|perfil_atual')
  loop
    execute format('drop policy if exists %I on %I.%I', r.policyname, r.schemaname, r.tablename);
  end loop;
end
$politicas$;

drop function if exists public.perfil_atual();
drop function if exists public.comex_pode_configurar();
drop function if exists public.comex_pode_forcar_etapa();
drop function if exists public.comex_ve_dado_bancario();
drop function if exists public.comex_edita_financeiro();
drop function if exists public.comex_ve_financeiro();
drop function if exists public.comex_papel_em(public.app_role[]);

do $prova$
declare
  v_sobra integer;
begin
  select count(*) into v_sobra
    from pg_proc p
   where p.pronamespace = 'public'::regnamespace
     and p.proname in (
       'perfil_atual', 'comex_pode_configurar', 'comex_pode_forcar_etapa',
       'comex_ve_dado_bancario', 'comex_edita_financeiro', 'comex_ve_financeiro',
       'comex_papel_em'
     );

  if v_sobra > 0 then
    raise exception 'revert funcoes_autorizacao: sobraram % funções', v_sobra;
  end if;

  -- O que é de etapas anteriores continua no lugar.
  if to_regprocedure('public.current_tenant_id()') is null then
    raise exception 'revert funcoes_autorizacao: derrubou current_tenant_id()';
  end if;
end
$prova$;

commit;
