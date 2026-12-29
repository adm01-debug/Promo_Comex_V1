-- E017 — Gatilho padrão de atualização e autoria.
-- Toda tabela [PADRAO] recebe o gatilho trg_<tabela>_updated_at, que aponta
-- para esta função. Ela cuida só do que o cliente não pode decidir: o instante
-- e o autor da alteração. Quem criou a linha não muda nunca.

create or replace function public.comex_marcar_atualizacao()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  new.updated_at := now();

  -- Tabela de infraestrutura (G13, E028: cron_heartbeats, edge_function_calls,
  -- webhook_events, rate_limit_logs) não guarda autoria: checar a coluna antes.
  if to_jsonb(new) ? 'updated_by' then
    new.updated_by := coalesce(auth.uid(), new.updated_by);
  end if;

  -- created_at e created_by são imutáveis, mesmo que o cliente os envie.
  if to_jsonb(new) ? 'created_by' then
    new.created_at := old.created_at;
    new.created_by := old.created_by;
  end if;

  return new;
end;
$$;

comment on function public.comex_marcar_atualizacao() is
  'Gatilho de before update: grava updated_at e updated_by e preserva created_at e created_by.';

-- Ninguém chama a função à mão: ela só roda pelo gatilho, que executa como o
-- dono da tabela. Sem grant de execução para anon nem para authenticated.
revoke all on function public.comex_marcar_atualizacao() from public, anon, authenticated;
grant execute on function public.comex_marcar_atualizacao() to service_role;

do $prova$
begin
  if not exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'comex_marcar_atualizacao'
      and p.prorettype = 'trigger'::regtype
  ) then
    raise exception 'E017: funcao public.comex_marcar_atualizacao() nao existe ou nao e de gatilho';
  end if;

  if has_function_privilege('anon', 'public.comex_marcar_atualizacao()', 'execute') then
    raise exception 'E017: anon nao pode executar public.comex_marcar_atualizacao()';
  end if;

  if has_function_privilege('authenticated', 'public.comex_marcar_atualizacao()', 'execute') then
    raise exception 'E017: authenticated nao pode executar public.comex_marcar_atualizacao()';
  end if;

  if not exists (
    select 1
    from pg_proc p
    join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public'
      and p.proname = 'comex_marcar_atualizacao'
      and 'search_path=public, pg_temp' = any (p.proconfig)
  ) then
    raise exception 'E017: a funcao nao tem set search_path = public, pg_temp';
  end if;
end
$prova$;
