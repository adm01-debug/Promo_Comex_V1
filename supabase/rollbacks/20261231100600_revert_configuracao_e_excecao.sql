begin;

-- ------------------------------------------------------------------
-- Reversao da E033 (complemento): configuracao_do_sistema,
-- configuracao_sistema_conferir_valor e configuracao_sistema_conferir_papel.
-- As tabelas configuracao_sistema e excecao_exportacao sao criadas pela main
-- (20261231100000) e NAO saem aqui: a reversao desfaz so o que o arquivo da
-- branch criou, sem derrubar o que veio antes.
-- ------------------------------------------------------------------

do $rb$
declare
  v_falhas text[] := '{}';
begin
  if to_regclass('public.configuracao_sistema') is null then
    raise exception 'E033: configuracao_sistema nao existe; nada a reverter.';
  end if;

  drop trigger if exists trg_configuracao_sistema_valor on public.configuracao_sistema;
  drop trigger if exists trg_configuracao_sistema_papel on public.configuracao_sistema;
  drop function if exists public.configuracao_sistema_conferir_papel();
  drop function if exists public.configuracao_sistema_conferir_valor();
  drop function if exists public.configuracao_do_sistema(text, jsonb);

  if to_regprocedure('public.configuracao_do_sistema(text,jsonb)') is not null then
    v_falhas := v_falhas || array['configuracao_do_sistema sobreviveu'];
  end if;

  if exists (select 1 from pg_trigger
              where tgrelid = 'public.configuracao_sistema'::regclass
                and tgname in ('trg_configuracao_sistema_valor', 'trg_configuracao_sistema_papel')) then
    v_falhas := v_falhas || array['os gatilhos de conferencia sobreviveram'];
  end if;

  -- O que veio da main tem de continuar de pe.
  if not exists (select 1 from pg_trigger
                  where tgrelid = 'public.configuracao_sistema'::regclass
                    and tgname = 'trg_configuracao_sistema_protecao') then
    v_falhas := v_falhas || array['a protecao de configuracao da main saiu junto'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E033 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
