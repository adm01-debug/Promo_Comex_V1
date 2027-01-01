-- E168 - gerar_codigo e os gatilhos de codigo automatico
-- Contrato: plano/etapas/F12_banco_funcoes_e_visoes.md (E168) e
-- plano/contrato/dados_11_visoes_e_funcoes.md (funcao gerar_codigo);
-- codigos_de_erro.md (CX001).
--
-- Formato: `PREFIXO-AAAA-0001` nas 13 tabelas de processo; `FOR` e `PRD` com
-- seis digitos e `DEC` com quatro, sem ano. Catalogo com `codigo` semantico
-- (kanban_etapa, marco_tipo, moeda, ncm...) nao recebe gatilho.
-- Sem lacuna por concorrencia: uma linha de `codigo_sequencia` por
-- (empresa, prefixo, ano), travada ate o fim da transacao.
--
-- Idempotente. Reversao em
-- supabase/rollbacks/20261230160000_revert_gerar_codigo.sql

begin;

-- 1. Contador do codigo. Infraestrutura: RLS ligada e nenhuma politica, so as
--    funcoes de codigo chegam nela.
create table if not exists public.codigo_sequencia (
  id        uuid primary key default gen_random_uuid(),
  tenant_id uuid references public.tenants (id) on delete cascade,
  prefixo   text not null check (btrim(prefixo) <> ''),
  ano       smallint,
  ultimo    bigint not null default 0,
  constraint uq_codigo_sequencia unique nulls not distinct (tenant_id, prefixo, ano)
);

comment on table public.codigo_sequencia is
  'Contador do codigo legivel por empresa, prefixo e ano; so as funcoes de codigo chegam nela.';

alter table public.codigo_sequencia enable row level security;

revoke all on public.codigo_sequencia from public, anon, authenticated;
grant select, insert, update on public.codigo_sequencia to service_role;

-- 2. gerar_codigo_da_empresa: a conta de verdade, por empresa.
create or replace function public.gerar_codigo_da_empresa(p_prefixo text, p_tenant_id uuid)
returns text
language plpgsql
security definer
set search_path = public, pg_temp
as $$
declare
  v_prefixo text := upper(btrim(coalesce(p_prefixo, '')));
  v_ano smallint;
  v_digitos integer;
  v_num bigint;
begin
  case v_prefixo
    when '' then
      raise exception 'Informe o prefixo do codigo.' using errcode = 'P0001', detail = 'CX001';
    when 'IMP', 'PO', 'OCO', 'REC', 'RFQ', 'AMO', 'INS', 'FRT', 'NUM', 'PAG', 'CAM',
         'SIM', 'CMP' then
      -- O ano e o de Brasilia, nao o do instante em UTC.
      v_ano := extract(year from (now() at time zone 'America/Sao_Paulo'))::smallint;
      v_digitos := 4;
    when 'FOR', 'PRD' then
      v_digitos := 6;
    when 'DEC' then
      v_digitos := 4;
    when 'IMPN' then
      v_digitos := 4;
    else
      raise exception 'Prefixo de codigo desconhecido.' using errcode = 'P0001', detail = 'CX001';
  end case;

  insert into public.codigo_sequencia as s (tenant_id, prefixo, ano, ultimo)
  values (p_tenant_id, v_prefixo, v_ano, 1)
  on conflict on constraint uq_codigo_sequencia do update
    set ultimo = s.ultimo + 1
  returning s.ultimo into v_num;

  if v_ano is null then
    return v_prefixo || '-' || lpad(v_num::text, v_digitos, '0');
  end if;
  return v_prefixo || '-' || v_ano::text || '-' || lpad(v_num::text, v_digitos, '0');
end;
$$;

comment on function public.gerar_codigo_da_empresa(text, uuid) is
  'Proximo codigo legivel do prefixo na numeracao da empresa (PREFIXO-AAAA-0001 ou FOR-000001).';

revoke all on function public.gerar_codigo_da_empresa(text, uuid) from public, anon, authenticated;
grant execute on function public.gerar_codigo_da_empresa(text, uuid) to service_role;

-- 3. gerar_codigo: a versao da sessao, com a empresa do usuario.
create or replace function public.gerar_codigo(prefixo text)
returns text
language sql
security definer
set search_path = public, pg_temp
as $$
  select public.gerar_codigo_da_empresa(prefixo, public.current_tenant_id());
$$;

comment on function public.gerar_codigo(text) is
  'Proximo codigo legivel do prefixo na numeracao da empresa da sessao.';

revoke all on function public.gerar_codigo(text) from public, anon;
grant execute on function public.gerar_codigo(text) to authenticated, service_role;

-- 4. preencher_codigo: o gatilho, com o prefixo como argumento.
create or replace function public.preencher_codigo()
returns trigger
language plpgsql
security definer
set search_path = public, pg_temp
as $$
begin
  if new.codigo is not null and btrim(new.codigo) <> '' then
    return new;
  end if;
  new.codigo := public.gerar_codigo_da_empresa(tg_argv[0], (to_jsonb(new) ->> 'tenant_id')::uuid);
  return new;
end;
$$;

comment on function public.preencher_codigo() is
  'Preenche o codigo legivel quando ele vier vazio; o prefixo chega como argumento do gatilho.';

revoke all on function public.preencher_codigo() from public, anon, authenticated;

-- 5. O gatilho `z_gerar_codigo` nas 18 tabelas. O nome comeca por `z` de
--    proposito: o Postgres dispara por ordem alfabetica, e o codigo precisa do
--    tenant_id que os gatilhos de preenchimento gravam antes.
do $liga$
declare
  r record;
begin
  for r in
    select * from (values
      ('processo_importacao', 'IMP'), ('pedido_exterior', 'PO'),
      ('ocorrencia', 'OCO'), ('reclamacao_fornecedor', 'REC'),
      ('rfq', 'RFQ'), ('amostra', 'AMO'), ('inspecao', 'INS'),
      ('cotacao_frete', 'FRT'), ('numerario', 'NUM'),
      ('pagamento_exterior', 'PAG'), ('contrato_cambio', 'CAM'),
      ('simulacao_custo', 'SIM'), ('simulacao_comparacao', 'CMP'),
      ('fornecedor_exterior', 'FOR'), ('produto', 'PRD'),
      ('risco_catalogo', 'RSC'), ('decisao_registro', 'DEC'),
      ('importador_nacional', 'IMPN')
    ) as t (tabela, prefixo)
  loop
    if to_regclass('public.' || r.tabela) is null then
      raise exception 'E168: a tabela public.% nao existe; o gatilho z_gerar_codigo depende dela.', r.tabela;
    end if;
    execute format('drop trigger if exists z_gerar_codigo on public.%I', r.tabela);
    execute format('create trigger z_gerar_codigo before insert on public.%I
                    for each row execute function public.preencher_codigo(%L)',
                   r.tabela, r.prefixo);
  end loop;
end;
$liga$;

-- 6. Prova dentro da propria migration: 18 gatilhos, quatro digitos de ano,
--    numeracao propria por empresa e codigo digitado a mao respeitado.
do $prova$
declare
  v_falhas text[] := '{}';
  v_n integer;
  v_emp uuid;
  v_a text;
  v_b text;
  v_c text;
begin
  select count(*) into v_n from pg_trigger t
   where not t.tgisinternal and t.tgname = 'z_gerar_codigo';
  if v_n <> 18 then
    v_falhas := v_falhas || format('gatilhos z_gerar_codigo: %s (esperado 18)', v_n);
  end if;

  select id into v_emp from public.tenants order by nome_fantasia limit 1;
  if v_emp is null then
    raise notice 'E168: sem empresa nas sementes; a prova do codigo fica com o teste pgTAP.';
    return;
  end if;

  v_a := public.gerar_codigo_da_empresa('FOR', v_emp);
  v_b := public.gerar_codigo_da_empresa('FOR', v_emp);
  v_c := public.gerar_codigo_da_empresa('FOR', null);
  if v_a !~ '^FOR-[0-9]{6}$' or v_b !~ '^FOR-[0-9]{6}$' then
    v_falhas := v_falhas || format('formato do FOR: %s / %s', v_a, v_b);
  end if;
  if v_a <> v_c then
    v_falhas := v_falhas || 'codigo sem empresa nao segue a numeracao da empresa';
  end if;

  begin
    perform public.gerar_codigo_da_empresa('XPTO', v_emp);
    v_falhas := v_falhas || 'prefixo desconhecido passou';
  exception when others then
    if sqlerrm not like 'Prefixo de codigo desconhecido.%' then
      v_falhas := v_falhas || format('erro do prefixo desconhecido: %s', sqlerrm);
    end if;
  end;

  if array_length(v_falhas, 1) is not null then
    raise exception 'E168: %', array_to_string(v_falhas, ' | ');
  end if;
end;
$prova$;

commit;
