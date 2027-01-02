-- Reversao da fatia da E191 (ciclo de alertas, exposicao cambial e limpeza de infra).
begin;

drop function if exists public.rotina_limpar_infra();
drop function if exists public.rotina_atualizar_exposicao_cambial();
drop function if exists public.converter_alerta_em_ocorrencia(uuid);
drop function if exists public.adiar_alerta(uuid, date, text);
drop function if exists public.atribuir_alerta(uuid, uuid);
drop function if exists public.resolver_alerta(uuid, text);
drop function if exists public.reconhecer_alerta(uuid);
drop function if exists public.abrir_alerta(text, text, uuid, uuid, text, text, text, jsonb, timestamptz, text);
drop function if exists public.comex_tipo_ocorrencia_do_alerta(text, text);

do $rb$ begin
  if to_regprocedure('public.comex_tipo_ocorrencia_do_alerta(text,text)') is not null
     or to_regprocedure('public.abrir_alerta(text,text,uuid,uuid,text,text,text,jsonb,timestamptz,text)') is not null
     or to_regprocedure('public.reconhecer_alerta(uuid)') is not null
     or to_regprocedure('public.resolver_alerta(uuid,text)') is not null
     or to_regprocedure('public.atribuir_alerta(uuid,uuid)') is not null
     or to_regprocedure('public.adiar_alerta(uuid,date,text)') is not null
     or to_regprocedure('public.converter_alerta_em_ocorrencia(uuid)') is not null
     or to_regprocedure('public.rotina_atualizar_exposicao_cambial()') is not null
     or to_regprocedure('public.rotina_limpar_infra()') is not null then
    raise exception 'E191 rollback: funcao sobreviveu';
  end if;
  if to_regclass('public.alerta') is null or to_regclass('public.ocorrencia') is null
     or to_regclass('public.exposicao_cambial') is null then
    raise exception 'E191 rollback: tabela sumiu';
  end if;
end; $rb$;

commit;
