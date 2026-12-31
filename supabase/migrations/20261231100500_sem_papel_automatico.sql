-- E031 ? achado: o gatilho de cadastro concedia `buyer` a todo usuario novo.
--
-- Contrato (plano/etapas/F17_borda_negocio_avisos_ia_links.md, E291): quem cria
-- o usuario e o administrador, por convite, com a lista de papeis informada.
-- A funcao de borda `admin-usuarios` grava `user_roles`; o gatilho nao pode
-- conceder papel. Sem esta correcao, todo usuario nasce comprador e quem
-- devia ser so leitor aparece com poder de compra ? foi o que a semente da
-- E031 mostrou (13 linhas de papel para 7 usuarios).
--
-- O gatilho continua criando o perfil, que e o que o cadastro precisa.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  insert into public.profiles (user_id, full_name, email)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', new.email),
    new.email
  )
  on conflict (user_id) do nothing;

  -- Nenhum papel e concedido aqui: o papel vem do convite do administrador
  -- (funcao de borda `admin-usuarios`, E291).

  return new;
end;
$$;

comment on function public.handle_new_user() is
  'Cria o perfil quando nasce um usuario. O papel e do convite do administrador (E291).';