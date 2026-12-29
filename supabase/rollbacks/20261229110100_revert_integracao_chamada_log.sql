-- Reversão da E039 — registro de chamadas a serviço externo.
-- A tabela não tem política, gatilho nem função: sai sem guarda de dependente
-- funcional, só com a conferência do que resta.

begin;

drop table if exists public.integracao_chamada_log;

do $conferencia$
begin
  if to_regclass('public.integracao_chamada_log') is not null then
    raise exception 'Reversao incompleta: sobrou a tabela integracao_chamada_log';
  end if;

  if to_regprocedure('public.comex_marcar_atualizacao()') is null then
    raise exception 'Reversao quebrou comex_marcar_atualizacao()';
  end if;
end
$conferencia$;

commit;