-- E025 — funções de autorização do Comex.
-- Fonte: plano/contrato/permissoes.md (funções de autorização) e
-- plano/contrato/regras_complementares.md (formato de perfil_atual).
-- Todas são stable security definer com search_path fixo, e nenhuma executa
-- para public nem para anon: quem não tem sessão recebe falso (ou 42501).

-- 1. Base: o usuário tem algum dos papéis pedidos?
create or replace function public.comex_papel_em(papeis public.app_role[])
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1
      from public.user_roles ur
     where ur.user_id = (select auth.uid())
       and ur.role = any (papeis)
  );
$$;

comment on function public.comex_papel_em(public.app_role[]) is
  'Verdadeiro quando o usuário da sessão tem algum dos papéis pedidos. Sem sessão, falso.';

-- 2. As cinco perguntas de negócio, todas apoiadas em comex_papel_em.
create or replace function public.comex_ve_financeiro()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select public.comex_papel_em(
    array['buyer', 'coordinator', 'finance', 'diretor', 'admin']::public.app_role[]
  );
$$;

comment on function public.comex_ve_financeiro() is
  'Verdadeiro para comprador, coordenador, financeiro, diretor e administrador.';

create or replace function public.comex_edita_financeiro()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select public.comex_papel_em(array['finance', 'admin']::public.app_role[]);
$$;

comment on function public.comex_edita_financeiro() is
  'Verdadeiro para financeiro e administrador.';

create or replace function public.comex_ve_dado_bancario()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select public.comex_papel_em(array['finance', 'diretor', 'admin']::public.app_role[]);
$$;

comment on function public.comex_ve_dado_bancario() is
  'Verdadeiro para financeiro, diretor e administrador.';

create or replace function public.comex_pode_forcar_etapa()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select public.comex_papel_em(array['coordinator', 'diretor', 'admin']::public.app_role[]);
$$;

comment on function public.comex_pode_forcar_etapa() is
  'Verdadeiro para coordenador, diretor e administrador: quem move o cartão com pendência.';

create or replace function public.comex_pode_configurar()
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select public.comex_papel_em(array['coordinator', 'admin']::public.app_role[]);
$$;

comment on function public.comex_pode_configurar() is
  'Verdadeiro para coordenador e administrador: quem mexe na configuração do Comex.';

-- 3. Perfil do usuário da sessão, no formato combinado com o front.
create or replace function public.perfil_atual()
returns jsonb
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_usuario uuid := (select auth.uid());
  v_perfil public.profiles%rowtype;
  v_papeis text[];
  v_tenant uuid;
  v_empresas jsonb;
begin
  if v_usuario is null then
    raise exception 'perfil_atual: sem sessão' using errcode = '42501';
  end if;

  select * into v_perfil from public.profiles p where p.user_id = v_usuario;

  select coalesce(array_agg(ur.role::text order by ur.role::text), '{}')
    into v_papeis
    from public.user_roles ur
   where ur.user_id = v_usuario;

  v_tenant := public.current_tenant_id();

  -- Só as empresas que ele acessa; sem vínculo em user_tenants, nada aparece.
  select coalesce(
           jsonb_agg(
             jsonb_build_object('tenant_id', t.id, 'nome', t.name)
             order by t.name
           ),
           '[]'::jsonb
         )
    into v_empresas
    from public.user_tenants ut
    join public.tenants t on t.id = ut.tenant_id
   where ut.user_id = v_usuario;

  return jsonb_build_object(
    'usuario_id', v_usuario,
    'nome', coalesce(v_perfil.full_name, v_perfil.email),
    'email', v_perfil.email,
    'papeis', to_jsonb(v_papeis),
    'tenant_id', v_tenant,
    'empresas', v_empresas
  );
end;
$$;

comment on function public.perfil_atual() is
  'Devolve usuário, nome, e-mail, papéis, empresa atual e empresas do usuário da sessão. Sem sessão, levanta 42501.';

-- 4. Permissões: nada para public nem anon; execução para quem está logado e para o serviço.
revoke all on function public.comex_papel_em(public.app_role[]) from public, anon;
revoke all on function public.comex_ve_financeiro() from public, anon;
revoke all on function public.comex_edita_financeiro() from public, anon;
revoke all on function public.comex_ve_dado_bancario() from public, anon;
revoke all on function public.comex_pode_forcar_etapa() from public, anon;
revoke all on function public.comex_pode_configurar() from public, anon;
revoke all on function public.perfil_atual() from public, anon;

grant execute on function public.comex_papel_em(public.app_role[]) to authenticated, service_role;
grant execute on function public.comex_ve_financeiro() to authenticated, service_role;
grant execute on function public.comex_edita_financeiro() to authenticated, service_role;
grant execute on function public.comex_ve_dado_bancario() to authenticated, service_role;
grant execute on function public.comex_pode_forcar_etapa() to authenticated, service_role;
grant execute on function public.comex_pode_configurar() to authenticated, service_role;
grant execute on function public.perfil_atual() to authenticated, service_role;

-- 5. Prova: as sete funções existem, anon não executa nenhuma.
do $prova$
declare
  v_nomes text[] := array[
    'comex_papel_em', 'comex_ve_financeiro', 'comex_edita_financeiro',
    'comex_ve_dado_bancario', 'comex_pode_forcar_etapa', 'comex_pode_configurar',
    'perfil_atual'
  ];
  v_nome text;
  v_qtd integer;
  v_assinatura regprocedure;
begin
  foreach v_nome in array v_nomes loop
    select count(*) into v_qtd
      from pg_proc p
     where p.pronamespace = 'public'::regnamespace
       and p.proname = v_nome;
    if v_qtd = 0 then
      raise exception 'E025: função public.% não criada', v_nome;
    end if;

    -- comex_papel_em recebe argumento; as outras seis são sem argumento.
    v_assinatura := case when v_nome = 'comex_papel_em'
                         then 'public.comex_papel_em(public.app_role[])'::regprocedure
                         else format('public.%s()', v_nome)::regprocedure
                    end;

    if has_function_privilege('anon', v_assinatura, 'execute') then
      raise exception 'E025: anon executa %', v_assinatura;
    end if;

    if not has_function_privilege('authenticated', v_assinatura, 'execute') then
      raise exception 'E025: authenticated não executa %', v_assinatura;
    end if;
  end loop;
end
$prova$;
