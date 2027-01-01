begin;

-- ------------------------------------------------------------------
-- Reversao da E037 (complemento): etiqueta_vinculo_conferir_empresa e
-- preferencia_do_usuario.
-- As tabelas etiqueta, etiqueta_vinculo, visao_salva e preferencia_usuario e o
-- gatilho trg_visao_salva_uma_padrao sao da main (20261231100300) e NAO saem
-- aqui.
-- ------------------------------------------------------------------

do $rb$
declare
  v_falhas text[] := '{}';
begin
  if to_regclass('public.etiqueta_vinculo') is null then
    raise exception 'E037: etiqueta_vinculo nao existe; nada a reverter.';
  end if;

  drop trigger if exists trg_etiqueta_vinculo_empresa on public.etiqueta_vinculo;
  drop function if exists public.etiqueta_vinculo_conferir_empresa();
  drop function if exists public.preferencia_do_usuario(text, jsonb);

  if to_regprocedure('public.preferencia_do_usuario(text,jsonb)') is not null then
    v_falhas := v_falhas || array['preferencia_do_usuario sobreviveu'];
  end if;

  if exists (select 1 from pg_trigger
              where tgrelid = 'public.etiqueta_vinculo'::regclass
                and tgname = 'trg_etiqueta_vinculo_empresa') then
    v_falhas := v_falhas || array['o gatilho de conferencia da empresa sobreviveu'];
  end if;

  if not exists (select 1 from pg_trigger
                  where tgrelid = 'public.visao_salva'::regclass
                    and tgname = 'trg_visao_salva_uma_padrao') then
    v_falhas := v_falhas || array['o gatilho de visao padrao da main saiu junto'];
  end if;

  if cardinality(v_falhas) > 0 then
    raise exception 'E037 reversao: %', array_to_string(v_falhas, '; ');
  end if;
end;
$rb$;

commit;
