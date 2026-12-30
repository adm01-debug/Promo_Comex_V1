-- E128b - validar_numero_conteiner: digito verificador ISO 6346
-- F08, depende de E128 (conteiner). Funcao pura: nao le nem grava tabela.

create or replace function public.validar_numero_conteiner(p_numero text)
returns boolean
language plpgsql
immutable
set search_path = pg_catalog, public
as $$
declare
  v_letra text;
  v_soma integer := 0;
  v_valor integer;
  v_pos integer := 0;
  v_resto integer;
  v_letras constant text := 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
begin
  if p_numero is null then
    return false;
  end if;

  if upper(p_numero) !~ '^[A-Z]{4}[0-9]{7}$' then
    return false;
  end if;

  -- as 4 letras valem 10..38, saltando os multiplos de 11 (11, 22, 33)
  for v_pos in 1..4 loop
    v_letra := substr(upper(p_numero), v_pos, 1);
    v_valor := 10 + position(v_letra in v_letras) - 1;
    if v_valor >= 11 then v_valor := v_valor + 1; end if;
    if v_valor >= 22 then v_valor := v_valor + 1; end if;
    if v_valor >= 33 then v_valor := v_valor + 1; end if;
    v_soma := v_soma + v_valor * (2 ^ (v_pos - 1))::integer;
  end loop;

  -- os 6 primeiros digitos entram com peso 16..512
  for v_pos in 5..10 loop
    v_soma := v_soma + (substr(upper(p_numero), v_pos, 1))::integer * (2 ^ (v_pos - 1))::integer;
  end loop;

  v_resto := (v_soma % 11) % 10;
  return v_resto = substr(upper(p_numero), 11, 1)::integer;
end;
$$;

comment on function public.validar_numero_conteiner(text) is
  'Confere o digito verificador do numero do conteiner pela regra ISO 6346. Usada por conteiner e pela tela de embarque.';

revoke all on function public.validar_numero_conteiner(text) from anon;
grant execute on function public.validar_numero_conteiner(text) to authenticated, service_role;

do $prova$
declare
  v_falhas text[] := '{}';
begin
  if not public.validar_numero_conteiner('CSQU3054383') then
    v_falhas := v_falhas || array['CSQU3054383 deveria ser valido'];
  end if;
  if not public.validar_numero_conteiner('MSKU1234565') then
    v_falhas := v_falhas || array['MSKU1234565 deveria ser valido'];
  end if;
  if not public.validar_numero_conteiner('msku1234565') then
    v_falhas := v_falhas || array['minuscula deveria ser aceita (msku1234565)'];
  end if;
  if public.validar_numero_conteiner('CSQU3054384') then
    v_falhas := v_falhas || array['digito errado passou como valido'];
  end if;
  if public.validar_numero_conteiner('CSQU30543') then
    v_falhas := v_falhas || array['numero curto passou como valido'];
  end if;
  if public.validar_numero_conteiner(null) then
    v_falhas := v_falhas || array['nulo passou como valido'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception '%', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;
