-- E166a - Marca de etapa aplicada
-- Aplicar a migration duas vezes tem de ser seguro, mas algumas provas so valem
-- ate uma etapa posterior existir. Ex.: a E039 reprova a tabela
-- `integracao_chamada_log` ter chave estrangeira; a E167 cria justamente aquela
-- chave. Sem a marca, reaplicar a E039 quebraria a cadeia.
--
-- A marca e uma linha em `comentario` (E036) com `entidade_tipo =
-- 'etapa_migration'` e o texto `F<nn>/E<nnn>`. Nao cria tabela, coluna,
-- politica nem permissao nova: e dado de infraestrutura numa tabela que ja
-- existe, sem tenant de negocio (tenant de sistema).
--
-- Idempotente. Reversao em
-- supabase/rollbacks/20261230145000_revert_marca_de_etapa.sql

create or replace function public.comex_fase_aplicada(p_fase text, p_etapa text)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $$
  select exists (
    select 1 from public.comentario c
     where c.entidade_tipo = 'etapa_migration'
       and c.texto like (p_fase || '/' || p_etapa || '%')
  );
$$;

comment on function public.comex_fase_aplicada(text, text) is
  'Diz se uma etapa de migration ja foi aplicada nesta base, pela marca em comentario.';

create or replace function public.comex_marcar_etapa(p_fase text, p_etapa text)
returns void
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_tenant uuid;
begin
  if public.comex_fase_aplicada(p_fase, p_etapa) then
    return;
  end if;
  -- Empresa de sistema da migration: a marca nao pertence a nenhuma empresa.
  v_tenant := '00000000-0000-0000-0000-000000000001'::uuid;
  insert into public.tenants (id, slug, name)
  values (v_tenant, 'sistema-migration', 'Sistema (migration)')
  on conflict (id) do nothing;
  insert into public.comentario (tenant_id, entidade_tipo, entidade_id, texto, autor_id)
  values (v_tenant, 'etapa_migration', gen_random_uuid(),
          p_fase || '/' || p_etapa || ' aplicada em ' || to_char(now(), 'YYYY-MM-DD HH24:MI'),
          '00000000-0000-0000-0000-000000000000'::uuid);
end;
$$;

comment on function public.comex_marcar_etapa(text, text) is
  'Grava a marca de etapa aplicada, usada pelas provas que valem so ate uma etapa posterior.';

revoke all on function public.comex_fase_aplicada(text, text) from public, anon;
revoke all on function public.comex_marcar_etapa(text, text) from public, anon;
grant execute on function public.comex_fase_aplicada(text, text) to authenticated, service_role;
grant execute on function public.comex_marcar_etapa(text, text) to service_role;

do $prova$
begin
  if to_regprocedure('public.comex_fase_aplicada(text, text)') is null then
    raise exception 'E166a: funcao comex_fase_aplicada ausente';
  end if;
  if to_regprocedure('public.comex_marcar_etapa(text, text)') is null then
    raise exception 'E166a: funcao comex_marcar_etapa ausente';
  end if;
  if has_function_privilege('anon', 'public.comex_marcar_etapa(text, text)', 'execute') then
    raise exception 'E166a: anon nao pode marcar etapa';
  end if;
  if public.comex_fase_aplicada('F12', 'E167') then
    raise exception 'E166a: E167 nao pode estar marcada antes de rodar';
  end if;
end;
$prova$;