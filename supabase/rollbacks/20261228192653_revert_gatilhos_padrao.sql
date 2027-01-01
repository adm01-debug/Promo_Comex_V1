begin;

-- Reversão da E017. Só rodar em banco sem dado de produção; com dado,
-- pedir decisão do dono. Os gatilhos trg_<tabela>_updated_at caem junto com a
-- função (dependência), por isso a ordem: função primeiro não funciona.
-- Desligue os gatilhos das tabelas antes, se houver tabela usando a função.
-- Os gatilhos das tabelas que ficam dependem da funcao: caem antes dela.
do $gatilhos$
declare
  r record;
begin
  for r in
    select n.nspname, c.relname, t.tgname
      from pg_trigger t
      join pg_class c on c.oid = t.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
     where not t.tgisinternal
       and t.tgfoid = 'public.comex_marcar_atualizacao()'::regprocedure
  loop
    execute format('drop trigger if exists %I on %I.%I', r.tgname, r.nspname, r.relname);
  end loop;
end
$gatilhos$;

drop function if exists public.comex_marcar_atualizacao();

commit;
