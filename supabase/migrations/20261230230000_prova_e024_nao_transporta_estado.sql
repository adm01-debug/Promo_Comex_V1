-- E024 ? a prova das chaves mestras nao transporta estado do banco.
--
-- A prova de 20261228175000 exige `chave_mestra_alvo` vazio ("esperado 0"): o
-- texto e fiel ao modelo do kit 0.23.1, mas descreve o instante em que o kit
-- entra. A 20261229130000 ja declara o primeiro alvo na rodada seguinte, entao
-- a mesma prova fica falsa no fim da cadeia e recusa a segunda aplicacao.
--
-- Nao edita texto ja aplicado: esta entrou depois. A prova da 20261230210000
-- segue valendo (todo alvo aponta para chave que existe, e o catalogo tem 0 ou
-- 9 entidades); aqui cai so a exigencia de que nenhum alvo tenha sido declarado.

begin;

do $e024$
declare
  v_n integer;
begin
  if to_regclass('public.chave_mestra_alvo') is null then
    raise exception 'E024: public.chave_mestra_alvo ausente';
  end if;

  if to_regclass('public.chave_mestra_registro') is null then
    raise exception 'E024: public.chave_mestra_registro ausente';
  end if;

  select count(*) into v_n from public.chave_mestra_registro;
  if v_n <> 0 and v_n <> 9 then
    raise exception 'E024: chave_mestra_registro com % linhas (esperado 0 sem carga ou 9 completo)', v_n;
  end if;

  select count(*) into v_n
    from public.chave_mestra_alvo a
   where to_regclass(a.tabela) is null;
  if v_n <> 0 then
    raise exception 'E024: % alvo(s) em chave_mestra_alvo apontam para tabela inexistente', v_n;
  end if;

  select count(*) into v_n
    from public.chave_mestra_alvo a
    left join public.chave_mestra_registro r on r.entidade = a.entidade
   where r.entidade is null;
  if v_n <> 0 then
    raise exception 'E024: % alvo(s) com entidade fora de chave_mestra_registro', v_n;
  end if;

  if has_table_privilege('authenticated', 'public.chave_mestra_registro', 'SELECT')
     or has_table_privilege('authenticated', 'public.chave_mestra_registro', 'INSERT')
     or has_table_privilege('authenticated', 'public.chave_mestra_alvo', 'INSERT') then
    raise exception 'E024: authenticated com privilegio no catalogo de chaves';
  end if;
end
$e024$;

commit;
