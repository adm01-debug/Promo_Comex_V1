-- E039 ? a prova do log de chamada reconhece a chave estrangeira depois da E167.
--
-- A prova de 20261229110100 recusa QUALQUER chave estrangeira em
-- `integracao_chamada_log`: o texto e fiel a etapa D-27, quando a coluna
-- `execucao_id` nasce solta ("a chave fica para a E167"). A 20261230150000
-- (E167) cria exatamente essa restricao no fim da cadeia, entao a mesma prova
-- fica falsa depois dela e recusa a segunda aplicacao.
--
-- Nao edita texto ja aplicado. Depois da E167 o que vale exigir e o que a E167
-- promete: a coluna aponta para `fonte_execucao`, por chave propria, com
-- `on delete set null` (o registro do log sobrevive a execucao apagada).

begin;

do $e039$
declare
  v_def text;
  v_n   integer;
begin
  if to_regclass('public.integracao_chamada_log') is null then
    raise exception 'E039: tabela public.integracao_chamada_log ausente';
  end if;

  if to_regclass('public.fonte_execucao') is null then
    raise exception 'E039: tabela public.fonte_execucao ausente';
  end if;

  select pg_get_constraintdef(oid) into v_def
    from pg_constraint
   where conname = 'fk_integracao_chamada_log_execucao_id'
     and conrelid = 'public.integracao_chamada_log'::regclass;

  if v_def is null then
    raise exception 'E039: chave estrangeira fk_integracao_chamada_log_execucao_id ausente depois da E167';
  end if;
  if v_def not like '%%REFERENCES%%fonte_execucao%%' then
    raise exception 'E039: execucao_id aponta para outra tabela: %', v_def;
  end if;
  if v_def not like '%%ON DELETE SET NULL%%' then
    raise exception 'E039: execucao_id sem on delete set null: %', v_def;
  end if;

  select count(*) into v_n
    from pg_constraint
   where conrelid = 'public.integracao_chamada_log'::regclass and contype = 'f';
  if v_n <> 1 then
    raise exception 'E039: integracao_chamada_log com % chaves estrangeiras (esperado 1)', v_n;
  end if;
end
$e039$;

commit;
