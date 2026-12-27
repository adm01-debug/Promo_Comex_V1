begin;
select plan(1);
select is(current_user::text, 'supabase_admin', 'quem roda os testes');
select * from finish();
rollback;
