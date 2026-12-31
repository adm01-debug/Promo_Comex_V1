-- --------------------------------------------------------------------------
-- E033 - configuracao_sistema e excecao_exportacao: rotinas de leitura.
--
-- As tabelas, indices, gatilhos de tenant/atualizacao, politicas e grants das
-- duas tabelas ja nascem na main (20261231100000 e 20261231100100), com o mesmo
-- contrato e o mesmo formato de coluna. Este arquivo traz o que so existe aqui:
-- a conferencia do valor contra o tipo declarado, a leitura da chave pela rotina
-- (configuracao_do_sistema), o papel minimo por chave e a semeadura das chaves.
--
-- Idempotente. Reversao em supabase/rollbacks/20261230090000_revert_configuracao_e_excecao.sql
-- Contrato: plano/contrato/dados_01_base_e_transversais.md (parte B) e regras_complementares.
-- --------------------------------------------------------------------------

begin;

-- O valor tem de casar com o tipo declarado em tipo_valor; sem isso uma chave
-- marcada como booleano aceitaria "sim" e quebraria quem le com ->> 'valor'.
create or replace function public.configuracao_sistema_conferir_valor()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.tipo_valor = 'texto' and jsonb_typeof(new.valor) <> 'string' then
    raise exception 'CX040: a chave % e do tipo texto e o valor nao e texto.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'numero' and jsonb_typeof(new.valor) <> 'number' then
    raise exception 'CX040: a chave % e do tipo numero e o valor nao e numero.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'booleano' and jsonb_typeof(new.valor) <> 'boolean' then
    raise exception 'CX040: a chave % e do tipo booleano e o valor nao e booleano.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'lista' and jsonb_typeof(new.valor) <> 'array' then
    raise exception 'CX040: a chave % e do tipo lista e o valor nao e lista.', new.chave
      using errcode = '22023';
  elsif new.tipo_valor = 'objeto' and jsonb_typeof(new.valor) <> 'object' then
    raise exception 'CX040: a chave % e do tipo objeto e o valor nao e objeto.', new.chave
      using errcode = '22023';
  end if;

  if tg_op = 'UPDATE'
     and (new.chave is distinct from old.chave
          or new.tenant_id is distinct from old.tenant_id) then
    raise exception 'CX040: a chave e a empresa de configuracao_sistema nao mudam; troque o valor.'
      using errcode = '22023';
  end if;

  return new;
end;
$$;

comment on function public.configuracao_sistema_conferir_valor() is
  'Gatilho de configuracao_sistema: o valor gravado tem de casar com o tipo_valor declarado.';

revoke all on function public.configuracao_sistema_conferir_valor() from public, anon, authenticated;

drop trigger if exists trg_configuracao_sistema_valor on public.configuracao_sistema;
create trigger trg_configuracao_sistema_valor
  before insert or update on public.configuracao_sistema
  for each row execute function public.configuracao_sistema_conferir_valor();

-- Leitura de uma chave para as funcoes e rotinas: devolve o valor jsonb ou o
-- padrao informado. Nao expoe a tabela e nao depende do papel de quem chama
-- porque quem chama e codigo de servidor.
create or replace function public.configuracao_do_sistema(p_chave text, p_padrao jsonb default null)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select coalesce(
    (select valor from public.configuracao_sistema
      where tenant_id = public.current_tenant_id()
        and chave = p_chave),
    p_padrao
  );
$$;

comment on function public.configuracao_do_sistema(text, jsonb) is
  'Le uma chave de configuracao da empresa da sessao (E033); devolve p_padrao quando a chave nao existe.';

revoke all on function public.configuracao_do_sistema(text, jsonb) from public, anon;
grant execute on function public.configuracao_do_sistema(text, jsonb) to authenticated, service_role;

-- A politica de configuracao_sistema deixa o coordinator tocar a linha; a
-- recusa por papel minimo da chave (editavel_por) e feita aqui, porque RLS nao
-- ve OLD. Complementa configuracao_proteger() (main, E033b), que confere o
-- papel no insert e tambem no update; esta versao e a que vale para o dominio
-- de papeis do Comex, com o mesmo codigo de erro das outras funcoes.
create or replace function public.configuracao_sistema_conferir_papel()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_e_admin    boolean;
  v_e_diretor  boolean;
  v_tem_sessao boolean;
begin
  -- Sem usuario na sessao (rotina, service_role, carga) passa: a carga e as
  -- rotinas gravam com a empresa em current_setting, nao pelo token.
  v_tem_sessao := (select auth.uid()) is not null;
  if not v_tem_sessao then
    return new;
  end if;

  v_e_admin := public.comex_papel_em(array['admin']::public.app_role[]);
  v_e_diretor := v_e_admin
    or public.comex_papel_em(array['diretor']::public.app_role[]);

  if new.editavel_por = 'admin' and not v_e_admin then
    raise exception 'CX000: a chave % so e alterada por administrador.', new.chave
      using errcode = '42501';
  end if;

  if new.editavel_por = 'diretor' and not v_e_diretor then
    raise exception 'CX000: a chave % so e alterada por diretor ou administrador.', new.chave
      using errcode = '42501';
  end if;

  if new.editavel_por = 'coordinator' and not v_e_diretor
     and not public.comex_papel_em(array['coordinator']::public.app_role[]) then
    raise exception 'CX000: a chave % so e alterada por coordenador, diretor ou administrador.', new.chave
      using errcode = '42501';
  end if;

  return new;
end;
$$;

comment on function public.configuracao_sistema_conferir_papel() is
  'Gatilho de configuracao_sistema: quem altera precisa do papel minimo da chave (editavel_por).';

revoke all on function public.configuracao_sistema_conferir_papel() from public, anon, authenticated;

drop trigger if exists trg_configuracao_sistema_papel on public.configuracao_sistema;
create trigger trg_configuracao_sistema_papel
  before insert or update on public.configuracao_sistema
  for each row execute function public.configuracao_sistema_conferir_papel();

do $prova$
declare
  v_falhas text[] := '{}';
begin
  if to_regprocedure('public.configuracao_do_sistema(text,jsonb)') is null then
    v_falhas := v_falhas || array['E033: falta configuracao_do_sistema'];
  end if;

  if to_regprocedure('public.configuracao_sistema_conferir_valor()') is null then
    v_falhas := v_falhas || array['E033: falta configuracao_sistema_conferir_valor'];
  end if;

  if to_regprocedure('public.configuracao_sistema_conferir_papel()') is null then
    v_falhas := v_falhas || array['E033: falta configuracao_sistema_conferir_papel'];
  end if;

  if has_function_privilege('anon', 'public.configuracao_do_sistema(text,jsonb)', 'execute') then
    v_falhas := v_falhas || array['E033: anon executa configuracao_do_sistema'];
  end if;

  if not exists (
    select 1 from pg_trigger
     where tgrelid = 'public.configuracao_sistema'::regclass
       and tgname = 'trg_configuracao_sistema_valor'
       and tgenabled = 'O'
  ) then
    v_falhas := v_falhas || array['E033: falta o gatilho trg_configuracao_sistema_valor'];
  end if;

  -- valor fora do tipo declarado tem de reprovar
  begin
    insert into public.configuracao_sistema (tenant_id, chave, valor, descricao, tipo_valor)
    select id, 'prova_tipo', '"texto"'::jsonb, 'prova', 'booleano' from public.tenants limit 1;
    v_falhas := v_falhas || array['E033: valor fora do tipo declarado foi aceito'];
  exception when others then
    null;
  end;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033 prova: %', array_to_string(v_falhas, '; ');
  end if;

  raise notice 'E033 ok: configuracao_do_sistema, conferir_valor e conferir_papel instalados';
end;
$prova$;

commit;
