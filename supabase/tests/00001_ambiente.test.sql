begin;

create extension if not exists pgtap with schema extensions;

select plan(3);

select has_schema('public', 'o esquema public existe');
select has_schema('testes', 'o esquema de auxiliares de teste existe');

select testes.entrar_como(gen_random_uuid());
select is(
  current_user::text,
  'authenticated',
  'depois de entrar_como o usuario e authenticated'
);
select testes.sair();

select * from finish();

rollback;