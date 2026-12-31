-- Reversao da E169.
begin;


drop function if exists public.registrar_atividade(text, uuid, text, text, jsonb);
do $rb$ begin
  if to_regprocedure('public.registrar_atividade(text,uuid,text,text,jsonb)') is not null then
    raise exception 'E169 rollback: funcao sobreviveu';
  end if;
  -- A tabela nasce na E036 desta branch (ou na main). Se ela ja foi revertida
  -- antes (ordem reversa), a ausencia nao e falha desta reversao.
  if to_regclass('public.atividade') is not null then
    if exists (select 1 from pg_trigger
                where tgrelid = to_regclass('public.atividade')::oid
                  and not tgisinternal
                  and tgfoid = coalesce(to_regprocedure('public.registrar_atividade()'), 0)) then
      raise exception 'E169 rollback: gatilho de atividade sobreviveu';
    end if;
  end if;
end; $rb$;

commit;
