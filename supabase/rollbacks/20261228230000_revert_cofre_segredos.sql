-- Reversão da E029 — cofre de segredos e cifragem dos dados bancários.
--
-- A reversão derruba as três funções e devolve ao esquema `vault` o acesso que a
-- migração fechou. Os segredos **não** são apagados: apagar `DADOS_BANCARIOS_CHAVE`
-- tornaria ilegíveis as contas já gravadas. Para recriar a chave, veja
-- docs/operacao/cofre_de_segredos.md.
--
-- Antes de rodar, confira quantas cifras existem no banco (quando a E075 estiver no
-- ar): se houver qualquer linha cifrada, reverta só em ambiente descartável.

begin;

-- 1. Guarda: função que use a cifragem não pode ficar órfã.
do $guarda$
declare
  v_dependente text;
  v_cifradas   bigint;
begin
  select string_agg(p.proname, ', ') into v_dependente
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
   where n.nspname not in ('pg_catalog', 'information_schema')
     and p.proname not in ('cifrar_conta', 'decifrar_conta', '_chave_dados_bancarios')
     and coalesce(p.prosrc, '') ~ 'public\.(cifrar_conta|decifrar_conta)\(';

  if v_dependente is not null then
    raise exception 'Reversao recusada: estas funcoes usam a cifragem: %. Reverta-as antes.', v_dependente;
  end if;

  -- A tabela so existe a partir da E075.
  if to_regclass('public.fornecedor_dado_bancario') is not null then
    execute 'select count(*) from public.fornecedor_dado_bancario where conta is not null'
      into v_cifradas;
    if v_cifradas > 0 then
      raise exception 'Reversao recusada: ha % conta(s) cifrada(s) em fornecedor_dado_bancario.', v_cifradas;
    end if;
  end if;
end;
$guarda$;
-- 2. Funções.
drop function if exists public.decifrar_conta(text);
drop function if exists public.cifrar_conta(text);
drop function if exists public._chave_dados_bancarios();

-- 3. Devolve ao esquema do cofre o estado anterior (só os grants que a migração fechou).
grant usage on schema vault to anon, authenticated;
grant all on all tables in schema vault to anon, authenticated;

-- 4. Prova: nada sobrou das três e o cofre continua legível pelo dono.
do $prova$
declare
  v_resto text;
begin
  select string_agg(f, ', ') into v_resto
    from unnest(array['public.cifrar_conta(text)',
                      'public.decifrar_conta(text)',
                      'public._chave_dados_bancarios()']) f
   where to_regprocedure(f) is not null;

  if v_resto is not null then
    raise exception 'E029 (reversão): sobraram: %', v_resto;
  end if;

  -- O que a E017 e a E018 trouxeram não pode ter sumido junto.
  if to_regprocedure('public.comex_marcar_atualizacao()') is null
     or to_regprocedure('public.tenant_in_my_group(uuid)') is null then
    raise exception 'E029 (reversão): funções de outras etapas sumiram';
  end if;

  -- A chave fica no cofre mesmo sem a função: o dono precisa dela de volta.
  if to_regclass('vault.secrets') is null then
    raise exception 'E029 (reversão): o cofre sumiu';
  end if;
end;
$prova$;

commit;