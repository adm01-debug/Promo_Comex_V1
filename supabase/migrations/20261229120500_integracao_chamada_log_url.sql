-- E223 — `url_sem_segredo` de `integracao_chamada_log` so aceita URL absoluta.
--
-- A tabela nasceu na E039; aqui entra a unica trava de coluna que faltava: o
-- campo que o `_shared/integracao_log.ts` preenche com `urlSemSegredo` precisa
-- chegar ao banco como URL, senao um registro sem esquema passa despercebido.

do $dominio$
begin
  if not exists (select 1 from pg_constraint
                  where conrelid = 'public.integracao_chamada_log'::regclass
                    and conname = 'ck_integracao_chamada_log_url') then
    alter table public.integracao_chamada_log
      add constraint ck_integracao_chamada_log_url
      check (url_sem_segredo ~ '^[a-z][a-z0-9+.-]*://');
  end if;
end
$dominio$;

-- Prova -----------------------------------------------------------------------

do $prova$
begin
  if not exists (select 1 from pg_constraint
                  where conrelid = 'public.integracao_chamada_log'::regclass
                    and conname = 'ck_integracao_chamada_log_url') then
    raise exception 'E223: falta a trava de esquema em url_sem_segredo';
  end if;

  if has_table_privilege('authenticated', 'public.integracao_chamada_log', 'INSERT') then
    raise exception 'E223: authenticated nao pode gravar em integracao_chamada_log';
  end if;
end
$prova$;