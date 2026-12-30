-- E024 — Modelo de chaves mestras do kit promo-tarefas.
--
-- O texto abaixo, entre as duas linhas de marcacao, e copia literal de
-- supabase/promo-tarefas/modelo_chaves_mestras.sql (kit 0.23.1, commit c2a0753).
-- Nao edite: o que faltar vira pedido de mudanca no repositorio do kit.
--
-- Ordem obrigatoria do kit: acessos (E021) -> eventos (E022) -> tarefas (E023) ->
-- chaves mestras (este arquivo). Com ele o dono passa a ter UM lugar que diz
-- qual coluna de cada sistema carrega a chave da entidade — e o Comex para de
-- inventar chave propria (o que hoje amarra os sistemas e o id do Bitrix24).
--
-- Aqui so nascem o catalogo das nove entidades e a declaracao de alvo. Nenhuma
-- tabela do Comex e declarada ainda: `produto`, `importador_nacional`,
-- `parceiro` e `empresa` chegam nas E061/E063/E068/E095, e `chaves_mestras_aplicar()`
-- so cria coluna em tabela que existe. Declarar antes seria declarar no vazio.

-- INICIO modelo do kit: modelo_chaves_mestras.sql (kit 0.23.1, commit c2a0753)
-- =============================================================================
-- promo-tarefas — CHAVES MESTRAS, migration-MODELO (E039)
--
-- O problema medido (11/12/2026, por MCP nos bancos): Promo Finance V2 e Promo
-- Supply V2 têm ZERO colunas `singu_*`, e o Finance tem DUAS colunas de CNPJ na
-- mesma tabela (`clientes.cnpj_cpf` com 12 linhas e `clientes.cpf_cnpj` vazia).
-- Cada sistema inventou a própria chave, ou nenhuma — e o que amarra 10 sistemas
-- hoje é o id do Bitrix24, que vai ser desligado.
--
-- Este modelo não adivinha o nome das tabelas de cada sistema. Ele traz:
--   1. `chave_mestra_registro` — o catálogo das 9 chaves do dono (quem é dono de
--      cada entidade, que coluna leva a chave, de que tipo, com que comentário);
--   2. `chave_mestra_alvo` — cada sistema DECLARA qual tabela sua é cliente,
--      fornecedor, transportadora, produto, variante, técnica, contato ou
--      colaborador. É a única parte que muda de repo para repo;
--   3. `chaves_mestras_aplicar()` — cria coluna + índice + comentário de cada
--      alvo declarado, idempotente (roda de novo sem efeito);
--   4. `vw_chaves_sem_dono` — uma linha por tabela declarada com a contagem de
--      registros sem a chave do dono. É o relatório que diz o tamanho do rombo
--      antes de qualquer migração de dado.
--
-- Nada aqui apaga ou altera dado existente: só adiciona coluna nula e índice.
--
-- Como o sistema adota (na PR de adoção de cada repo):
--   insert into chave_mestra_alvo (tabela, entidade) values ('public.clientes','cliente');
--   select * from chaves_mestras_aplicar();
--   select * from vw_chaves_sem_dono;
-- =============================================================================

create table if not exists public.chave_mestra_registro (
  entidade    text primary key,
  coluna      text        not null,
  tipo        text        not null,
  dono        text        not null,
  comentario  text        not null,
  criado_em   timestamptz not null default now()
);

comment on table public.chave_mestra_registro is
  'Catálogo das chaves do dono (E039). Uma linha por entidade do ecossistema: qual coluna leva a chave, de que tipo e de qual sistema-dono.';

insert into public.chave_mestra_registro (entidade, coluna, tipo, dono, comentario) values
  ('empresa',         'singu_empresa_id',         'uuid', 'Singu',  'Chave do dono: id da empresa no Singu (cadastro mestre de empresas).'),
  ('contato',         'singu_contato_id',         'uuid', 'Singu',  'Chave do dono: id do contato no Singu.'),
  ('fornecedor',      'singu_fornecedor_id',      'uuid', 'Singu',  'Chave do dono: id do fornecedor no Singu.'),
  ('transportadora',  'singu_transportadora_id',  'uuid', 'Singu',  'Chave do dono: id da transportadora no Singu.'),
  ('cliente',         'cnpj',                     'text', 'Singu',  'Chave do dono: CNPJ alfanumérico de 14 posições (IN RFB 2.229/2024). NUNCA apagar os nao-digitos ao gravar: a letra faz parte da chave.'),
  ('produto',         'gifts_produto_id',         'uuid', 'Gifts',  'Chave do dono: id do produto no Gifts (catálogo mestre).'),
  ('variante',        'gifts_variante_id',        'uuid', 'Gifts',  'Chave do dono: id da variante no Gifts.'),
  ('tecnica',         'gifts_tecnica_id',         'uuid', 'Gifts',  'Chave do dono: id da técnica de personalização no Gifts.'),
  ('colaborador',     'dp_colaborador_id',        'uuid', 'DP V3',  'Chave do dono: id do colaborador no Departamento Pessoal V3. Identidade de pessoa em todos os sistemas.')
on conflict (entidade) do update
  set coluna = excluded.coluna,
      tipo = excluded.tipo,
      dono = excluded.dono,
      comentario = excluded.comentario;

create table if not exists public.chave_mestra_alvo (
  tabela     text primary key,
  entidade   text        not null references public.chave_mestra_registro (entidade),
  criado_em  timestamptz not null default now(),
  constraint chave_mestra_alvo_tabela_qualificada check (tabela ~ '^[a-z_][a-z0-9_]*\.[a-z_][a-z0-9_]*$')
);

create index if not exists chave_mestra_alvo_entidade_idx on public.chave_mestra_alvo (entidade);

comment on table public.chave_mestra_alvo is
  'Declaração deste sistema (E039): qual tabela local é qual entidade do ecossistema. Só esta tabela muda de repo para repo.';

-- Cria coluna + índice + comentário de cada alvo declarado. Idempotente.
create or replace function public.chaves_mestras_aplicar()
returns table (tabela text, coluna text, acao text)
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
declare
  alvo record;
  indice text;
  existe boolean;
begin
  for alvo in
    select a.tabela, r.coluna, r.tipo, r.comentario
      from public.chave_mestra_alvo a
      join public.chave_mestra_registro r on r.entidade = a.entidade
     order by a.tabela
  loop
    if to_regclass(alvo.tabela) is null then
      return query select alvo.tabela, alvo.coluna, 'tabela_inexistente'::text;
      continue;
    end if;

    select exists (
      select 1 from pg_attribute
       where attrelid = to_regclass(alvo.tabela)
         and attname = alvo.coluna
         and attnum > 0
         and not attisdropped
    ) into existe;

    if existe then
      return query select alvo.tabela, alvo.coluna, 'ja_existia'::text;
    else
      execute format('alter table %s add column %I %s', alvo.tabela, alvo.coluna, alvo.tipo);
      return query select alvo.tabela, alvo.coluna, 'coluna_criada'::text;
    end if;

    indice := format('ix_%s_%s', replace(alvo.tabela, '.', '_'), alvo.coluna);
    execute format('create index if not exists %I on %s (%I)', indice, alvo.tabela, alvo.coluna);
    execute format('comment on column %s.%I is %L', alvo.tabela, alvo.coluna, alvo.comentario);
  end loop;
end;
$$;

comment on function public.chaves_mestras_aplicar() is
  'E039: para cada alvo declarado em chave_mestra_alvo, garante coluna da chave do dono, índice e comentário. Não altera dado.';

-- Quantos registros de cada tabela declarada estão sem a chave do dono.
create or replace function public.chaves_sem_dono()
returns table (tabela text, entidade text, coluna text, dono text, sem_chave bigint, total bigint)
language plpgsql
security invoker
set search_path = pg_catalog, public
as $$
declare
  alvo record;
  faltam bigint;
  tudo bigint;
begin
  for alvo in
    select a.tabela, a.entidade, r.coluna, r.dono
      from public.chave_mestra_alvo a
      join public.chave_mestra_registro r on r.entidade = a.entidade
     order by a.tabela
  loop
    if to_regclass(alvo.tabela) is null then
      continue;
    end if;
    if not exists (
      select 1 from pg_attribute
       where attrelid = to_regclass(alvo.tabela)
         and attname = alvo.coluna
         and attnum > 0
         and not attisdropped
    ) then
      continue;
    end if;
    execute format('select count(*) filter (where %I is null), count(*) from %s', alvo.coluna, alvo.tabela)
       into faltam, tudo;
    return query select alvo.tabela, alvo.entidade, alvo.coluna, alvo.dono, faltam, tudo;
  end loop;
end;
$$;

comment on function public.chaves_sem_dono() is
  'E039: uma linha por tabela declarada, com quantos registros estão sem a chave do dono.';

create or replace view public.vw_chaves_sem_dono as
  select tabela, entidade, coluna, dono, sem_chave, total,
         case when total = 0 then 0::numeric
              else round(100.0 * sem_chave / total, 2)
         end as pct_sem_chave
    from public.chaves_sem_dono();

comment on view public.vw_chaves_sem_dono is
  'E039: relatório do rombo de chaves — por tabela declarada, quantos registros não têm a chave do dono.';

-- -----------------------------------------------------------------------------
-- GRANT + RLS + policy: mesmo modelo do kit de eventos — catálogo e relatório
-- são de service_role (edges e gatilhos). O app não lê nem escreve aqui.
-- -----------------------------------------------------------------------------
alter table public.chave_mestra_registro enable row level security;
alter table public.chave_mestra_alvo     enable row level security;
revoke all on public.chave_mestra_registro, public.chave_mestra_alvo from anon, authenticated;
grant all on public.chave_mestra_registro, public.chave_mestra_alvo to service_role;
revoke all on function public.chaves_mestras_aplicar() from public, anon, authenticated;
grant execute on function public.chaves_mestras_aplicar() to service_role;
revoke all on function public.chaves_sem_dono() from public, anon, authenticated;
grant execute on function public.chaves_sem_dono() to service_role;
revoke all on public.vw_chaves_sem_dono from anon, authenticated;
grant select on public.vw_chaves_sem_dono to service_role;
-- Sem policy para anon/authenticated = nenhuma linha (deny por padrão); service_role ignora RLS.
-- FIM modelo do kit

-- -----------------------------------------------------------------------------
-- Prova do hospedeiro: o catalogo chegou inteiro e o Comex nao declarou nada
-- -----------------------------------------------------------------------------
do $prova$
declare
  v_faltando text[] := '{}';
  v_tabela   text;
  v_funcao   text;
  v_n        integer;
begin
  foreach v_tabela in array array['chave_mestra_registro', 'chave_mestra_alvo'] loop
    if to_regclass('public.' || v_tabela) is null then
      v_faltando := v_faltando || ('tabela ' || v_tabela);
    elsif not (select c.relrowsecurity from pg_class c
                where c.oid = to_regclass('public.' || v_tabela)) then
      v_faltando := v_faltando || ('RLS desligada em ' || v_tabela);
    end if;
  end loop;

  foreach v_funcao in array array['chaves_mestras_aplicar()', 'chaves_sem_dono()'] loop
    if to_regprocedure('public.' || v_funcao) is null then
      v_faltando := v_faltando || ('funcao ' || v_funcao);
    end if;
  end loop;

  if to_regclass('public.vw_chaves_sem_dono') is null then
    v_faltando := v_faltando || 'view vw_chaves_sem_dono';
  end if;

  -- As nove entidades do dono, com a coluna de cada uma. Conferir so a contagem
  -- deixaria passar registro trocado (empresa com a coluna do cliente).
  select count(*) into v_n
    from (values
      ('empresa',        'singu_empresa_id',        'uuid'),
      ('contato',        'singu_contato_id',        'uuid'),
      ('fornecedor',     'singu_fornecedor_id',     'uuid'),
      ('transportadora', 'singu_transportadora_id', 'uuid'),
      ('cliente',        'cnpj',                    'text'),
      ('produto',        'gifts_produto_id',        'uuid'),
      ('variante',       'gifts_variante_id',       'uuid'),
      ('tecnica',        'gifts_tecnica_id',        'uuid'),
      ('colaborador',    'dp_colaborador_id',       'uuid')
    ) as e(entidade, coluna, tipo)
    join public.chave_mestra_registro r
      on r.entidade = e.entidade and r.coluna = e.coluna and r.tipo = e.tipo;

  if v_n <> 9 then
    v_faltando := v_faltando || format('registro com %s das 9 entidades', v_n);
  end if;

  select count(*) into v_n from public.chave_mestra_registro;
  if v_n <> 9 then
    v_faltando := v_faltando || format('registro com %s linhas (esperado 9)', v_n);
  end if;

  -- Nada declarado ainda: as tabelas do Comex que usam chave so existem depois.
  -- Os alvos sao declarados pelas migrations que criam as tabelas protegidas
  -- (a primeira e a importador_nacional). O que a prova exige e que todo alvo
  -- aponte para uma chave existente, nunca que a lista esteja vazia.
  select count(*) into v_n
    from public.chave_mestra_alvo a
   where to_regclass(a.tabela) is null;
  if v_n <> 0 then
    v_faltando := v_faltando || format('alvo apontando para chave inexistente: %s linhas', v_n);
  end if;

  -- O app nao le nem escreve o catalogo; edges e gatilhos usam service_role.
  if has_table_privilege('authenticated', 'public.chave_mestra_registro', 'SELECT')
     or has_table_privilege('authenticated', 'public.chave_mestra_registro', 'INSERT')
     or has_table_privilege('authenticated', 'public.chave_mestra_alvo', 'INSERT') then
    v_faltando := v_faltando || 'authenticated com privilegio no catalogo';
  end if;
  if has_function_privilege('authenticated', 'public.chaves_mestras_aplicar()', 'EXECUTE')
     or has_function_privilege('authenticated', 'public.chaves_sem_dono()', 'EXECUTE') then
    v_faltando := v_faltando || 'authenticated executa funcao do catalogo';
  end if;

  if array_length(v_faltando, 1) > 0 then
    raise exception 'E024: modelo de chaves mestras incompleto: %', array_to_string(v_faltando, '; ');
  end if;
end $prova$;
