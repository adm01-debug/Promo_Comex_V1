-- Semente do cofre: só para o banco local, gerada pelo `npx supabase db reset`.
-- Em produção quem cria os segredos é o dono (E488). Nenhum valor aparece aqui:
-- cada execução gera 32 bytes aleatórios e grava no cofre; rodar de novo não
-- duplica e não troca o valor de um segredo que já existe.
do $semente$
declare
  v_estranho text;
  v_nome    text;
begin
  -- Guarda: esta semente nunca roda num banco com usuário de verdade.
  select string_agg(email, ', ') into v_estranho
    from auth.users
   where email not like '%@comex.test';

  if v_estranho is not null then
    raise exception 'Semente do cofre recusada: há usuários fora de @comex.test (%)', v_estranho;
  end if;

  foreach v_nome in array array['DADOS_BANCARIOS_CHAVE', 'LINK_PUBLICO_PEPPER']
  loop
    if not exists (select 1 from vault.secrets where name = v_nome) then
      perform vault.create_secret(
        encode(extensions.gen_random_bytes(32), 'base64'),
        v_nome,
        'Gerado pela semente local em ' || current_date
      );
      raise notice 'cofre: segredo % criado para o banco local', v_nome;
    end if;
  end loop;
end;
$semente$;