-- E029 — Cofre de segredos e cifragem dos dados bancários.
--
-- Origem: Promo_Supply_V2, migrações `20260512090000_lgpd_cifragem_conta_bancaria.sql`
-- (cifrar_conta/decifrar_conta e o recurso), `20261213230000_vault_revoke_anon_authenticated.sql`
-- (fechamento do esquema do cofre) e `supabase/rollbacks/*_dado_bancario*`, conferidos em
-- 28/12/2026. O molde também tinha as funções em `public` com `grant` para `authenticated`;
-- aqui não: o contrato (`plano/contrato/dados_00_convencoes.md`, seção 10) manda que só função
-- do mesmo dono cifre e decifre, e nenhum papel do aplicativo alcança o cofre.
--
-- Divergências deliberadas (registradas no PROGRESSO.md):
--   D-15 — o texto entra e sai normalizado por `btrim`; string vazia levanta 22023.
--   D-16 — a chave é procurada com `name = ...` e lida com `decrypted_secret`; nunca tem valor
--          padrão. Faltando a chave, a exceção nomeia o segredo e a mensagem, sem o valor.
--   D-17 — `LINK_PUBLICO_PEPPER` e `edge_invoke_service_key` são criados aqui só no banco local,
--          pela semente; a migração não cria segredo nenhum.

-- 1. Fechamento do cofre ----------------------------------------------------
-- Repetível: roda em toda instalação, mesmo que o papel tenha recebido privilégio depois.
revoke all on schema vault from anon, authenticated;
revoke all on all tables in schema vault from anon, authenticated;
revoke all on vault.secrets from anon, authenticated;
revoke all on vault.decrypted_secrets from anon, authenticated;

alter default privileges in schema vault revoke all on tables from anon, authenticated;
alter default privileges in schema vault revoke all on functions from anon, authenticated;

-- O cofre é do dono do banco e do `service_role`; o aplicativo não passa por aqui.
grant usage on schema vault to service_role;

-- 2. Chave lida do cofre ----------------------------------------------------
-- Uma leitura só, usada pelas duas funções. SECURITY DEFINER porque o cofre não é
-- legível pelo papel que chama.
create or replace function public._chave_dados_bancarios()
returns text
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_chave text;
begin
  select decrypted_secret
    into v_chave
    from vault.decrypted_secrets
   where name = 'DADOS_BANCARIOS_CHAVE'
   limit 1;

  if v_chave is null or v_chave = '' then
    raise exception 'Segredo DADOS_BANCARIOS_CHAVE ausente no cofre'
      using errcode = 'P0001',
            hint = 'Crie o segredo com vault.create_secret (ver docs/operacao/cofre_de_segredos.md).';
  end if;

  return v_chave;
end;
$$;

comment on function public._chave_dados_bancarios() is
  'Lê a chave simétrica dos dados bancários no cofre. Uso interno: nenhum papel do aplicativo executa.';

revoke all on function public._chave_dados_bancarios() from public, anon, authenticated, service_role;

-- 3. Cifrar e decifrar ------------------------------------------------------
-- AES-256 dentro do banco, sem compressão (o texto é curto e a compressão vazaria
-- tamanho). O base64 sai com quebra de linha do pgp_sym_encrypt; o translate tira,
-- para a cifra caber em coluna `text` e não quebrar JSON.
create or replace function public.cifrar_conta(p_texto text)
returns text
language plpgsql
volatile
security definer
set search_path = public, pg_temp
as $$
declare
  v_chave text;
  v_texto text := btrim(coalesce(p_texto, ''));
begin
  if v_texto = '' then
    raise exception 'cifrar_conta: o texto da conta não pode ser nulo nem vazio'
      using errcode = '22023';
  end if;

  v_chave := public._chave_dados_bancarios();

  return translate(
           encode(
             extensions.pgp_sym_encrypt(v_texto, v_chave, 'cipher-algo=aes256, compress-algo=0'),
             'base64'
           ),
           E'\n', ''
         );
end;
$$;

comment on function public.cifrar_conta(text) is
  'Cifra a conta bancária com AES-256 e a chave do cofre. Só função do mesmo dono chama (fornecedor_dado_bancario, E075/E182).';

revoke all on function public.cifrar_conta(text) from public, anon, authenticated, service_role;

create or replace function public.decifrar_conta(p_cifra text)
returns text
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_chave text;
  v_cifra text := btrim(coalesce(p_cifra, ''));
begin
  if v_cifra = '' then
    raise exception 'decifrar_conta: a cifra não pode ser nula nem vazia'
      using errcode = '22023';
  end if;

  v_chave := public._chave_dados_bancarios();

  return extensions.pgp_sym_decrypt(decode(v_cifra, 'base64'), v_chave);
exception
  -- Cifra adulterada, de outra chave ou truncada: o pgcrypto não diz qual, e a
  -- mensagem não pode vazar detalhe do conteúdo.
  when others then
    if sqlstate = '39000' or sqlstate = '22023' then
      raise exception 'decifrar_conta: a cifra não abre com a chave atual do cofre'
        using errcode = '22023';
    end if;
    raise;
end;
$$;

comment on function public.decifrar_conta(text) is
  'Decifra a conta bancária com a chave do cofre. Só a leitura autorizada chama (fornecedor_dado_bancario_ler, E182).';

revoke all on function public.decifrar_conta(text) from public, anon, authenticated, service_role;

-- ---------------------------------------------------------------------------
-- 4. Prova
-- ---------------------------------------------------------------------------
do $prova$
declare
  v_faltando text;
begin
  -- As três funções existem com assinatura exata.
  foreach v_faltando in array array['public.cifrar_conta(text)',
                                   'public.decifrar_conta(text)',
                                   'public._chave_dados_bancarios()']
  loop
    if to_regprocedure(v_faltando) is null then
      raise exception 'E029: função ausente: %', v_faltando;
    end if;
  end loop;

  -- search_path fixo nas três.
  select string_agg(p.proname, ', ') into v_faltando
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
   where n.nspname = 'public'
     and p.proname in ('cifrar_conta', 'decifrar_conta', '_chave_dados_bancarios')
     and not exists (select 1 from unnest(p.proconfig) c where c like 'search_path=%');

  if v_faltando is not null then
    raise exception 'E029: função sem search_path fixo: %', v_faltando;
  end if;

  -- Nem o aplicativo nem o serviço executam.
  foreach v_faltando in array array['anon', 'authenticated', 'service_role']
  loop
    if has_function_privilege(v_faltando, 'public.cifrar_conta(text)', 'execute')
       or has_function_privilege(v_faltando, 'public.decifrar_conta(text)', 'execute')
       or has_function_privilege(v_faltando, 'public._chave_dados_bancarios()', 'execute') then
      raise exception 'E029: % executa função de cifragem', v_faltando;
    end if;
  end loop;

  -- O cofre não é alcançável pelo aplicativo.
  foreach v_faltando in array array['anon', 'authenticated']
  loop
    if has_schema_privilege(v_faltando, 'vault', 'usage') then
      raise exception 'E029: % tem usage no esquema vault', v_faltando;
    end if;
    if has_table_privilege(v_faltando, 'vault.secrets', 'select')
       or has_table_privilege(v_faltando, 'vault.decrypted_secrets', 'select') then
      raise exception 'E029: % lê o cofre', v_faltando;
    end if;
  end loop;

  -- A migração não cria segredo; a semente sim. Em instalação de produção o cofre
  -- pode estar vazio aqui, então nada a conferir sobre nomes de segredo.
end;
$prova$;

commit;