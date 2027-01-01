-- E168 - gerar_codigo e os gatilhos de codigo automatico
-- Contrato: plano/contrato/dados_11_visoes_e_funcoes.md (funcao gerar_codigo),
-- plano/contrato/regras_complementares.md (formato) e codigos_de_erro.md (CX001).
--
-- Formato: `PREFIXO-AAAA-NNNN` para documento e processo; `PREFIXO-000123` para
-- cadastro (sem ano no prefixo FOR, PRD, RSC, DEC e IMPN).
-- Sem lacuna por concorrencia: contador por (prefixo, ano) com `for update`.
--
-- Idempotente. Reversao em
-- supabase/rollbacks/20261230160000_revert_gerar_codigo.sql

begin;

-- 1. Contador do codigo. Infraestrutura: compartilhado por todas as empresas,
--    sem tenant nem autoria (n[o] e] ato de usuario).
create table if not exists public.sequencia_codigo (
  prefixo    text not null,
  ano        integer not null,
  ultimo     integer not null default 0,
  updated_at timestamptz not null default now(),
  primary key (prefixo, ano)
);

comment on table public.sequencia_codigo is
  'Contador do codigo legivel por prefixo e ano; so as funcoes de codigo chegam nela.';

alter table public.sequencia_codigo enable row level security;

revoke all on public.sequencia_codigo from public, anon, authenticated;
grant select, insert, update on public.sequencia_codigo to service_role;

-- 2. gerar_codigo.
create or replace function public.gerar_codigo(prefixo text)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_prefixo text := upper(btrim(coalesce(prefixo, '')));
  v_sem_ano constant text[] := array['FOR', 'PRD', 'RSC', 'DEC', 'IMPN'];
  v_ano integer := extract(year from now())::integer;
  v_num integer;
begin
  if v_prefixo = '' then
    raise exception 'Informe o prefixo do codigo.' using errcode = 'P0001', detail = 'CX001';
  end if;
  if v_prefixo = any (v_sem_ano) then
    v_ano := 0;
  end if;

  insert into public.sequencia_codigo as s (prefixo, ano, ultimo)
  values (v_prefixo, v_ano, 1)
  on conflict on constraint sequencia_codigo_pkey do update
    set ultimo = s.ultimo + 1,
        updated_at = now()
  returning s.ultimo into v_num;

  if v_ano = 0 then
    return v_prefixo || '-' || lpad(v_num::text, 6, '0');
  end if;
  return v_prefixo || '-' || v_ano::text || '-' || lpad(v_num::text, 4, '0');
end;
$$;

comment on function public.gerar_codigo(text) is
  'Proximo codigo legivel do prefixo (PREFIXO-AAAA-NNNN ou PREFIXO-000123).';

revoke all on function public.gerar_codigo(text) from public, anon;
grant execute on function public.gerar_codigo(text) to authenticated, service_role;

-- 3. Gatilho: preenche `codigo` vazio. Nao sobrescreve codigo digitado a mao.
create or replace function public.comex_preencher_codigo()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_tabela text := tg_table_name;
  v_prefixo text;
begin
  if new.codigo is not null and btrim(new.codigo) <> '' then
    return new;
  end if;
  v_prefixo := coalesce(
    nullif((to_jsonb(new) ->> 'prefixo_codigo'), ''),
    case v_tabela
      when 'processo_importacao' then 'IMP'
      when 'pedido_exterior'     then 'PED'
      when 'pagamento_exterior'  then 'PAG'
      when 'pedido'              then 'PED'
      when 'cotacao_fornecedor'  then 'COT'
      when 'rfq'                 then 'RFQ'
      when 'ocorrencia'          then 'OCO'
      when 'numerario'           then 'NUM'
      when 'contrato_cambio'     then 'CAMB'
      when 'relatorio_exportacao' then 'REL'
      else upper(left(regexp_replace(v_tabela, '[^a-zA-Z0-9]', '', 'g'), 3))
    end);
  new.codigo := public.gerar_codigo(v_prefixo);
  return new;
end;
$$;

comment on function public.comex_preencher_codigo() is
  'Preenche o codigo legivel quando ele vier vazio.';

-- 4. Liga o gatilho em toda tabela com coluna `codigo` (exceto a propria
--    sequencia). Tabela criada depois entra pela rotina que a cria.
do $liga$
declare
  r record;
begin
  for r in
    select c.relname
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
      join pg_attribute a on a.attrelid = c.oid
     where n.nspname = 'public' and c.relkind = 'r'
       and a.attname = 'codigo' and a.attnum > 0 and not a.attisdropped
       and c.relname <> 'sequencia_codigo'
     order by c.relname
  loop
    execute format('drop trigger if exists trg_%s_codigo on public.%I', r.relname, r.relname);
    execute format('create trigger trg_%s_codigo before insert on public.%I
                    for each row execute function public.comex_preencher_codigo()',
                   r.relname, r.relname);
  end loop;
end;
$liga$;

do $prova$
declare
  v_falhas text[] := '{}';
  v_n integer;
  v_cod text;
  v_alvo text[];
  v_t text;
begin
  if to_regprocedure('public.gerar_codigo(text)') is null then
    v_falhas := v_falhas || array['gerar_codigo ausente'];
  end if;
  -- formato documento/processo e cadastro
  execute 'select public.gerar_codigo(''IMP'')' into v_cod;
  if v_cod !~ ('^IMP-' || extract(year from now())::int::text || '-[0-9]{4}$') then
    v_falhas := v_falhas || array['formato de processo errado: ' || v_cod];
  end if;
  execute 'select public.gerar_codigo(''FOR'')' into v_cod;
  if v_cod !~ '^FOR-[0-9]{6}$' then
    v_falhas := v_falhas || array['formato de cadastro errado: ' || v_cod];
  end if;
  -- anon nao pode chamar
  if has_function_privilege('anon', 'public.gerar_codigo(text)', 'execute') then
    v_falhas := v_falhas || array['anon chama gerar_codigo'];
  end if;
  -- toda tabela com coluna codigo tem o gatilho
  for v_t in
    select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
      join pg_attribute a on a.attrelid = c.oid
     where n.nspname = 'public' and c.relkind = 'r'
       and a.attname = 'codigo' and a.attnum > 0 and not a.attisdropped
       and c.relname <> 'sequencia_codigo'
  loop
    if not exists (select 1 from pg_trigger t
                    where t.tgrelid = ('public.' || quote_ident(v_t))::regclass
                      and t.tgname = 'trg_' || v_t || '_codigo' and not t.tgisinternal) then
      v_falhas := v_falhas || array['sem gatilho de codigo em ' || v_t];
    end if;
  end loop;
  -- a tabela de contador existe, tem RLS e ninguem de tela le
  if to_regclass('public.sequencia_codigo') is null
     or not (select relrowsecurity from pg_class where oid = 'public.sequencia_codigo'::regclass) then
    v_falhas := v_falhas || array['sequencia_codigo ausente ou sem RLS'];
  end if;
  if has_table_privilege('authenticated', 'public.sequencia_codigo', 'select') then
    v_falhas := v_falhas || array['authenticated le sequencia_codigo'];
  end if;
  if cardinality(v_falhas) > 0 then
    raise exception 'E168 prova: %', array_to_string(v_falhas, '; ');
  end if;
end;
$prova$;

commit;

select public.comex_marcar_etapa('F12', 'E168');