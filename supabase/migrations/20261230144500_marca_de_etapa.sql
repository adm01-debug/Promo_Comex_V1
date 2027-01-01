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

-- A marca vive em `marca_etapa_migration` (criada aqui, fora do caminho de
-- criacao de `comentario` que na branch do garimpo roda depois). Tabela de
-- infraestrutura sem tenant de negocio: tenant_id e a empresa de sistema abaixo.
-- Em base que ja tem a marca gravada em `comentario` (E036), o codigo antigo
-- continua valendo: a presenca da tabela e um sinal a mais, nao o unico.

create table if not exists public.marca_etapa_migration (
  tenant_id uuid not null references public.tenants(id),
  fase text not null,
  etapa text not null,
  marca text not null,
  criada_em timestamptz not null default now(),
  primary key (tenant_id, fase, etapa)
);

alter table public.marca_etapa_migration enable row level security;
revoke all on table public.marca_etapa_migration from public, anon, authenticated;
grant select on table public.marca_etapa_migration to service_role;

create or replace function public.comex_fase_aplicada(p_fase text, p_etapa text)
returns boolean
language plpgsql
stable
security definer
set search_path = public, pg_temp
as $$
declare
  v_tem_comentario boolean;
  v_achou boolean;
begin
  select exists (select 1 from public.marca_etapa_migration m
                  where m.fase = p_fase and m.etapa = p_etapa) into v_achou;
  if v_achou then
    return true;
  end if;
  -- `comentario` e a tabela da E036 (main); numa base onde a E036 ainda nao
  -- existe (esta branch), a consulta e pulada em vez de quebrar a criacao.
  select to_regclass('public.comentario') is not null into v_tem_comentario;
  if v_tem_comentario then
    execute 'select exists (select 1 from public.comentario c'
            ' where c.entidade_tipo = ''etapa_migration'''
            ' and c.texto like $1)'
      into v_achou using (p_fase || '/' || p_etapa || '%');
  end if;
  return coalesce(v_achou, false);
end;
$$;

comment on function public.comex_fase_aplicada(text, text) is
  'Diz se uma etapa de migration ja foi aplicada nesta base, pela marca de etapa.';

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
  insert into public.marca_etapa_migration (tenant_id, fase, etapa, marca)
  values (v_tenant, p_fase, p_etapa,
          p_fase || '/' || p_etapa || ' aplicada em ' || to_char(now(), 'YYYY-MM-DD HH24:MI'))
  on conflict (tenant_id, fase, etapa) do nothing;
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
end;
$prova$;