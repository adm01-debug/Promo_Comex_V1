begin;

-- ------------------------------------------------------------------
-- Reversao da E036 (complemento): registrar_atividade,
-- comentario_proteger_conteudo e atividade_bloquear_alteracao, mais a
-- ampliacao da lista de tipo de atividade.
-- As tabelas comentario e atividade sao criadas pela main (20261231100200) e
-- NAO saem aqui; o grant/revoke de atividade volta ao estado da main.
-- ------------------------------------------------------------------

do $funcoes$
declare
  r record;
begin
  for r in
    select tg.tgname, c.relname
      from pg_trigger tg
      join pg_class c on c.oid = tg.tgrelid
      join pg_namespace n on n.oid = c.relnamespace
      join pg_proc p on p.oid = tg.tgfoid
     where n.nspname = 'public'
       and not tg.tgisinternal
       and p.proname in ('comentario_proteger_conteudo', 'atividade_bloquear_alteracao')
  loop
    execute format('drop trigger if exists %I on public.%I', r.tgname, r.relname);
  end loop;
  for r in select unnest(array['comentario_proteger_conteudo', 'atividade_bloquear_alteracao']) as nome
  loop
    execute format('drop function if exists public.%I() cascade', r.nome);
  end loop;
end;
$funcoes$;

do $rb$
declare
  v_falhas text[] := '{}';
begin
  if to_regclass('public.atividade') is null then
    raise exception 'E036: atividade nao existe; nada a reverter.';
  end if;

  drop function if exists public.registrar_atividade(text, uuid, text, text, jsonb);

  -- A lista de tipo volta a da main (a ampliacao sai junto com o complemento).
  alter table public.atividade drop constraint if exists ck_atividade_tipo;
  alter table public.atividade add constraint ck_atividade_tipo
    check (
      tipo in (
        'criado', 'alterado', 'cancelado', 'etapa_mudou', 'marco_registrado',
        'documento_anexado', 'documento_conferido', 'evento_rastreio', 'pagamento',
        'custo', 'alerta', 'ocorrencia', 'comentario', 'mensagem_enviada',
        'sincronizacao', 'aprovacao', 'link_publico', 'integracao'
      )
    );

  grant select, insert on public.atividade to authenticated;

  if to_regprocedure('public.registrar_atividade(text,uuid,text,text,jsonb)') is not null then
    v_falhas := v_falhas || array['registrar_atividade sobreviveu'];
  end if;

  if exists (select 1 from pg_trigger
              where tgrelid = 'public.atividade'::regclass
                and tgname in ('trg_atividade_sem_update', 'trg_atividade_sem_delete')) then
    v_falhas := v_falhas || array['os gatilhos de bloqueio da atividade sobreviveram'];
  end if;

  if to_regclass('public.comentario') is null or to_regclass('public.atividade') is null then
    v_falhas := v_falhas || array['as tabelas da main sairam junto'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E036 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
