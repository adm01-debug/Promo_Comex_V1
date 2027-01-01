-- --------------------------------------------------------------------------
-- E037 - etiqueta, etiqueta_vinculo, visao_salva e preferencia_usuario:
-- regras que so existem aqui.
--
-- As tabelas, indices, gatilhos de tenant/atualizacao, politicas e grants ja
-- nascem na main (20261231100300), com o mesmo contrato e o mesmo formato de
-- coluna, inclusive o gatilho trg_visao_salva_uma_padrao (funcao
-- visao_salva_uma_padrao). Este arquivo traz o que so existe aqui:
--   - etiqueta_vinculo_conferir_empresa: vinculo so usa etiqueta da empresa;
--   - preferencia_do_usuario: leitura de preferencia pela rotina/tela.
--
-- Idempotente. Reversao em supabase/rollbacks/20261231100800_revert_etiqueta_visao_preferencia.sql
-- Contrato: plano/contrato/dados_01_base_e_transversais.md.
-- --------------------------------------------------------------------------

begin;

-- Um vinculo so pode usar etiqueta da mesma empresa.
create or replace function public.etiqueta_vinculo_conferir_empresa()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_tenant uuid;
begin
  select tenant_id into v_tenant from public.etiqueta where id = new.etiqueta_id;

  if v_tenant is distinct from new.tenant_id then
    raise exception 'CX040: a etiqueta e de outra empresa.'
      using errcode = '22023';
  end if;

  return new;
end;
$$;

comment on function public.etiqueta_vinculo_conferir_empresa() is
  'Gatilho de etiqueta_vinculo: a etiqueta usada tem de ser da empresa do vinculo.';

revoke all on function public.etiqueta_vinculo_conferir_empresa() from public, anon, authenticated;

drop trigger if exists trg_etiqueta_vinculo_empresa on public.etiqueta_vinculo;
create trigger trg_etiqueta_vinculo_empresa
  before insert or update on public.etiqueta_vinculo
  for each row execute function public.etiqueta_vinculo_conferir_empresa();

-- Leitura/gravacao de preferencia pelo front, com o valor padrao quando nao
-- existe. Uma chamada por tela, em vez de duas.
create or replace function public.preferencia_do_usuario(p_chave text, p_padrao jsonb default null)
returns jsonb
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select coalesce(
    (select valor from public.preferencia_usuario
      where usuario_id = (select auth.uid())
        and chave = p_chave),
    p_padrao
  );
$$;

comment on function public.preferencia_do_usuario(text, jsonb) is
  'Preferencia do usuario da sessao para a chave (E037); p_padrao quando nao existe.';

revoke all on function public.preferencia_do_usuario(text, jsonb) from public, anon;
grant execute on function public.preferencia_do_usuario(text, jsonb) to authenticated;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n      integer;
  v_tenant uuid;
  v_etq    uuid;
begin
  select count(*) into v_n
    from information_schema.tables
   where table_schema = 'public'
     and table_name in ('etiqueta', 'etiqueta_vinculo', 'visao_salva', 'preferencia_usuario');
  if v_n <> 4 then
    v_falhas := v_falhas || array['E037: tabelas: ' || v_n || ', esperado 4'];
  end if;

  if to_regprocedure('public.preferencia_do_usuario(text,jsonb)') is null then
    v_falhas := v_falhas || array['E037: falta preferencia_do_usuario'];
  end if;

  if has_function_privilege('anon', 'public.preferencia_do_usuario(text,jsonb)', 'execute') then
    v_falhas := v_falhas || array['E037: anon executa preferencia_do_usuario'];
  end if;

  -- etiqueta de outra empresa tem de reprovar no vinculo
  select id into v_tenant from public.tenants order by id limit 1;
  if v_tenant is not null then
    insert into public.etiqueta (tenant_id, nome, cor)
    values (v_tenant, 'prova_e037', '#000000')
    returning id into v_etq;

    begin
      insert into public.etiqueta_vinculo (tenant_id, etiqueta_id, entidade_tipo, entidade_id)
      values (gen_random_uuid(), v_etq, 'prova', gen_random_uuid());
      v_falhas := v_falhas || array['E037: vinculo com etiqueta de outra empresa foi aceito'];
    exception when others then
      null;
    end;

    delete from public.etiqueta where id = v_etq;
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E037 prova: %', array_to_string(v_falhas, '; ');
  end if;

  raise notice 'E037 ok: etiqueta, visao_salva e preferencia conferidas';
end;
$prova$;

commit;
