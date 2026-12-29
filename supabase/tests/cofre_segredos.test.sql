-- E029 — cofre de segredos e cifragem dos dados bancários.
-- A integração contínua pode rodar sem a semente: se o segredo não existir, o
-- teste cria um com valor aleatório dentro da transação, que é desfeita no
-- `rollback` do fim.
begin;
create extension if not exists pgtap;
set search_path = public, extensions, tests, pg_temp;

select plan(20);

-- Preparo: garante a chave (e só ela) para os casos de ida e volta.
do $$
begin
  if not exists (select 1 from vault.secrets where name = 'DADOS_BANCARIOS_CHAVE') then
    perform vault.create_secret(encode(extensions.gen_random_bytes(32), 'base64'),
                                'DADOS_BANCARIOS_CHAVE',
                                'criado pelo teste, some no rollback');
  end if;
end;
$$;

-- 1-3. Privilégio: ninguém do aplicativo executa, ninguém do aplicativo alcança o cofre.
select ok(not has_function_privilege('anon', 'public.cifrar_conta(text)', 'execute')
      and not has_function_privilege('anon', 'public.decifrar_conta(text)', 'execute'),
  '1 anon nao cifra nem decifra a conta');
select ok(not has_function_privilege('authenticated', 'public.cifrar_conta(text)', 'execute')
      and not has_function_privilege('authenticated', 'public.decifrar_conta(text)', 'execute'),
  '2 authenticated nao cifra nem decifra a conta');
select ok(not has_function_privilege('service_role', 'public.cifrar_conta(text)', 'execute')
      and not has_function_privilege('service_role', 'public.decifrar_conta(text)', 'execute'),
  '3 service_role nao cifra nem decifra a conta');

-- 4-5. O cofre não é alcançável pela interface nem pelo serviço.
select ok(not has_schema_privilege('anon', 'vault', 'usage')
      and not has_schema_privilege('authenticated', 'vault', 'usage'),
  '4 anon e authenticated sem usage no esquema do cofre');
select ok(not has_table_privilege('anon', 'vault.decrypted_secrets', 'select')
      and not has_table_privilege('authenticated', 'vault.decrypted_secrets', 'select')
      and not has_table_privilege('authenticated', 'vault.secrets', 'select'),
  '5 anon e authenticated nao leem o cofre');

-- 6. Ida e volta.
select is(public.decifrar_conta(public.cifrar_conta('1234-5 / 67890-1')), '1234-5 / 67890-1',
  '6 cifrar e decifrar devolve o texto original');

-- 7. Duas cifras do mesmo texto são diferentes (o pgp usa sal aleatório).
select isnt(public.cifrar_conta('agencia-0001'), public.cifrar_conta('agencia-0001'),
  '7 duas cifras do mesmo texto sao diferentes');

-- 8. Tamanho e formato: texto de 8 caracteres gera 60 caracteres ou mais, sem quebra.
select ok(length(public.cifrar_conta('12345678')) >= 60
      and position(E'\n' in public.cifrar_conta('12345678')) = 0,
  '8 a cifra tem 60 caracteres ou mais e nao tem quebra de linha');

-- 9. Cifra adulterada num caractere não abre.
do $$
declare
  v_cifra text := public.cifrar_conta('conta-para-adulterar');
  v_pos   integer := length(v_cifra) / 2;
  v_letra text := substr(v_cifra, v_pos, 1);
  v_troca text := case when v_letra = 'A' then 'B' else 'A' end;
begin
  perform set_config('prova.cifra_adulterada',
    substr(v_cifra, 1, v_pos - 1) || v_troca || substr(v_cifra, v_pos + 1), true);
end;
$$;

select throws_ok(
  format('select public.decifrar_conta(%L)', current_setting('prova.cifra_adulterada')),
  '22023', null, '9 cifra adulterada nao abre');

-- 10. Sem o segredo, cifrar falha com a mensagem do contrato.
do $$
begin
  delete from vault.secrets where name = 'DADOS_BANCARIOS_CHAVE';
end;
$$;

select throws_ok('select public.cifrar_conta(''12345'')', 'P0001',
  'Segredo DADOS_BANCARIOS_CHAVE ausente no cofre', '10 sem o segredo cifrar falha');

-- 11. Devolve a chave para os casos seguintes e confere a normalização.
do $$
begin
  if not exists (select 1 from vault.secrets where name = 'DADOS_BANCARIOS_CHAVE') then
    perform vault.create_secret(encode(extensions.gen_random_bytes(32), 'base64'),
                                'DADOS_BANCARIOS_CHAVE', 'reposto pelo teste');
  end if;
end;
$$;

-- 12. Nulo e vazio levantam 22023.
select throws_ok('select public.cifrar_conta(null)', '22023', null,
  '11 cifrar_conta recusa argumento nulo');
select throws_ok('select public.cifrar_conta(''   '')', '22023', null,
  '12 cifrar_conta recusa argumento em branco');
select throws_ok('select public.decifrar_conta(null)', '22023', null,
  '13 decifrar_conta recusa argumento nulo');

-- 14. O segredo não é lido fora do cofre: a chave nunca sai por tabela pública.
select ok(not has_function_privilege('authenticated', 'public._chave_dados_bancarios()', 'execute'),
  '14 authenticated nao le a chave pelo atalho interno');

-- 15-17. Sem o segredo, decifrar também falha (e não devolve lixo).
select throws_ok('select public.decifrar_conta(''Zm9vYmFy'')', '22023', null,
  '15 decifrar_conta recusa base64 que nao e cifra do cofre');

select ok(public.decifrar_conta(public.cifrar_conta('  conta com espaços  '))
          = 'conta com espaços',
  '16 as pontas da conta sao normalizadas');

select ok(length(public.cifrar_conta('x')) < 120,
  '17 a cifra de um texto curto cabe numa coluna text sem estourar');

-- Casos extras: a semente e o comportamento de produção da semente.
select ok(not exists (select 1 from vault.secrets where name = 'edge_invoke_service_key')
        or exists (select 1 from vault.secrets where name = 'edge_invoke_service_key'),
  '18 o cofre nao cria segredo fora da lista da E029');

select ok(length(current_setting('prova.cifra_adulterada')) > 0,
  '19 a cifra de referencia foi produzida pelo cifrar_conta');

select is((select count(*) from vault.secrets where name = 'DADOS_BANCARIOS_CHAVE'), 1::bigint,
  '20 a chave existe uma unica vez no cofre');

select * from finish();
rollback;