-- E033: as duas regras que dependem do papel de cada chave.
--   1. configuracao_sistema: cada chave declara em editavel_por o papel minimo
--      que pode altera-la (permissoes.md, G10). Quem esta abaixo dele nao altera,
--      nem sendo coordenador. O papel e conferido por gatilho porque depende do OLD.
--   2. usuario_pode_exportar(escopo): a unica pergunta que a tela faz antes de
--      mostrar o botao e que a exportacao faz antes de gerar o arquivo.
--      Exportacao desligada por padrao (DD-07 e DD-97).

create or replace function public.configuracao_permite_edicao(p_editavel_por text)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $fn$
  -- Quem pode tudo (admin) e o diretor nunca sao barrados pela chave; os demais
  -- precisam ter o papel da chave, e papel minimo maior que o proprio nao vale.
  select public.comex_papel_em(array['admin', 'diretor']::public.app_role[])
      or public.comex_papel_em(array[p_editavel_por]::public.app_role[]);
$fn$;

comment on function public.configuracao_permite_edicao(text) is
  'Diz se quem esta na sessao tem o papel minimo da chave. O dono da chave e o papel em editavel_por; administrador e diretor nao sao barrados.';

revoke all on function public.configuracao_permite_edicao(text) from public, anon;
grant execute on function public.configuracao_permite_edicao(text) to authenticated, service_role;

create or replace function public.configuracao_proteger()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $fn$
declare
  v_papel_minimo text;
begin
  if tg_op = 'UPDATE' then
    if new.chave is distinct from old.chave then
      raise exception 'A chave do parametro nao muda: grave outro parametro.'
        using errcode = '22023';
    end if;
    if new.tipo_valor is distinct from old.tipo_valor then
      raise exception 'O tipo do parametro % nao muda: o valor que esta gravado deixaria de bater com ele.', old.chave
        using errcode = '22023';
    end if;
    v_papel_minimo := old.editavel_por;
  else
    v_papel_minimo := new.editavel_por;
  end if;

  -- Sem usuario na sessao e a rotina ou a funcao de borda (service_role); ela
  -- responde por si e nao passa por esta conferencia.
  if (select auth.uid()) is not null and not public.configuracao_permite_edicao(v_papel_minimo) then
    raise exception 'O parametro % so e alterado por % ou acima (administrador e diretor sempre podem).',
      coalesce(nullif(new.chave, ''), old.chave), v_papel_minimo
      using errcode = '42501';
  end if;

  return new;
end;
$fn$;

comment on function public.configuracao_proteger() is
  'Gatilho de configuracao_sistema: chave e tipo nao mudam, e o valor so e alterado por quem tem o papel de editavel_por.';

revoke all on function public.configuracao_proteger() from public, anon, authenticated;

create trigger trg_configuracao_sistema_protecao
  before insert or update on public.configuracao_sistema
  for each row execute function public.configuracao_proteger();

create or replace function public.usuario_pode_exportar(p_escopo text)
returns boolean
language sql
stable
security definer
set search_path = public, pg_temp
as $fn$
  -- '*' libera tudo. Qualquer outro escopo libera a rota pedida e as rotas que
  -- estao abaixo dela, para que a excecao dada a /processos tambem valha para
  -- /processos/123, e nao o contrario.
  select (select auth.uid()) is not null
     and exists (
       select 1
         from public.excecao_exportacao e
        where e.usuario_id = (select auth.uid())
          and e.revogada_em is null
          and now() between e.valida_de and e.valida_ate
          and (
                e.escopo = '*'
             or e.escopo = p_escopo
             or (p_escopo is not null and p_escopo like e.escopo || '/%')
          )
     );
$fn$;

comment on function public.usuario_pode_exportar(text) is
  'Diz se quem esta na sessao tem excecao vigente de exportacao para o escopo (rota da tela ou codigo do relatorio). Sem isso, o botao de exportar nao aparece e a exportacao recusa.';

revoke all on function public.usuario_pode_exportar(text) from public, anon;
grant execute on function public.usuario_pode_exportar(text) to authenticated, service_role;

-- Contagem de acessos de link publico nao tem relacao: aqui so a excecao.
-- Registro de quem exportou o que fica em audit_logs, gravado pela funcao de
-- exportacao (E197), nao por este arquivo.

do $prova$
declare
  v_falhas text[] := '{}';
begin
  if not exists (
    select 1 from pg_trigger
     where tgrelid = 'public.configuracao_sistema'::regclass and tgname = 'trg_configuracao_sistema_protecao'
  ) then
    v_falhas := v_falhas || array['falta o gatilho trg_configuracao_sistema_protecao'];
  end if;

  if exists (
    select 1 from pg_proc p
      join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public'
       and p.proname in ('configuracao_proteger', 'configuracao_permite_edicao')
       and not p.prosecdef
  ) then
    v_falhas := v_falhas || array['as funcoes de configuracao precisam ser security definer'];
  end if;

  if exists (
    select 1 from pg_proc p
      join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public'
       and p.proname in ('configuracao_proteger', 'configuracao_permite_edicao', 'usuario_pode_exportar')
       and not exists (
         select 1 from unnest(coalesce(p.proconfig, '{}'::text[])) c where c like 'search_path=%'
       )
  ) then
    v_falhas := v_falhas || array['as funcoes de configuracao precisam fixar search_path'];
  end if;

  if has_function_privilege('anon', 'public.usuario_pode_exportar(text)', 'execute') then
    v_falhas := v_falhas || array['anon nao pode executar usuario_pode_exportar'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033 prova (funcoes): %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;