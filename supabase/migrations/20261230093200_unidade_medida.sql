-- E044 - tabela de referencia `unidade_medida`, com carga
--
-- Fase F03. Tabela [PADRAO SEM TENANT]: sem `tenant_id`.
-- Grupo G01: todos os autenticados leem; so o administrador cria, altera e cancela.
-- Carga: as unidades comerciais e estatisticas do Siscomex mais usadas no Comex.

begin;

create table if not exists public.unidade_medida (
  id                  uuid        not null default gen_random_uuid(),
  codigo                text          not null,
  nome                  text          not null,
  tipo                  text          not null,
  codigo_siscomex       text,
  fator_para_base       numeric(18,8),
  ativo                 boolean       not null default true,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_unidade_medida primary key (id)
);

comment on table public.unidade_medida is
  'Unidades de medida comerciais e estatisticas usadas no pedido e na declaracao de importacao.';

comment on column public.unidade_medida.codigo is 'Sigla da unidade: UN, KG, M3, CX, PAR, DZ.';
comment on column public.unidade_medida.nome is 'Nome da unidade em portugues.';
comment on column public.unidade_medida.tipo is 'Familia da unidade: quantidade, peso, volume ou comprimento.';
comment on column public.unidade_medida.codigo_siscomex is 'Codigo da unidade estatistica no Siscomex, quando houver.';
comment on column public.unidade_medida.fator_para_base is 'Fator de conversao para a unidade base do tipo: PAR vale 2 em relacao a UN.';
comment on column public.unidade_medida.ativo is 'Falso quando a unidade sai da lista, sem apagar o historico.';

alter table public.unidade_medida drop constraint if exists uq_unidade_medida_codigo;
alter table public.unidade_medida add constraint uq_unidade_medida_codigo unique (codigo);
alter table public.unidade_medida drop constraint if exists ck_unidade_medida_tipo;
alter table public.unidade_medida add constraint ck_unidade_medida_tipo
  check (tipo in ('quantidade','peso','volume','comprimento'));
alter table public.unidade_medida drop constraint if exists ck_unidade_medida_fator;
alter table public.unidade_medida add constraint ck_unidade_medida_fator
  check (fator_para_base is null or fator_para_base > 0);

drop trigger if exists trg_unidade_medida_updated_at on public.unidade_medida;
create trigger trg_unidade_medida_updated_at
  before update on public.unidade_medida
  for each row execute function public.comex_marcar_atualizacao();

alter table public.unidade_medida enable row level security;

drop policy if exists unidade_medida_leitura on public.unidade_medida;
create policy unidade_medida_leitura on public.unidade_medida
  for select to authenticated using (true);

drop policy if exists unidade_medida_insercao on public.unidade_medida;
create policy unidade_medida_insercao on public.unidade_medida
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists unidade_medida_alteracao on public.unidade_medida;
create policy unidade_medida_alteracao on public.unidade_medida
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

revoke all on public.unidade_medida from public, anon, authenticated;
grant select, insert, update on public.unidade_medida to authenticated;
grant all on public.unidade_medida to service_role;

-- Carga das unidades mais usadas no Comex.
insert into public.unidade_medida
  (codigo, nome, tipo, codigo_siscomex, fator_para_base)
values
  ('UN', 'Unidade', 'quantidade', 'UN', 1),
  ('PAR', 'Par', 'quantidade', 'PAR', 2),
  ('DZ', 'Duzia', 'quantidade', 'DZ', 12),
  ('CENTO', 'Cento', 'quantidade', 'CEN', 100),
  ('MIL', 'Milheiro', 'quantidade', 'MIL', 1000),
  ('CX', 'Caixa', 'quantidade', 'CX', null),
  ('KG', 'Quilograma', 'peso', 'KG', 1),
  ('G', 'Grama', 'peso', 'G', 0.001),
  ('TON', 'Tonelada', 'peso', 'TON', 1000),
  ('M3', 'Metro cubico', 'volume', 'M3', 1),
  ('L', 'Litro', 'volume', 'L', 0.001),
  ('M', 'Metro', 'comprimento', 'M', 1),
  ('CM', 'Centimetro', 'comprimento', 'CM', 0.01)
on conflict (codigo) do nothing;

do $prova$
declare
  v text;
  v_n integer;
begin
  if to_regclass('public.unidade_medida') is null then raise exception 'E044 incompleta: unidade_medida ausente'; end if;
  if not exists (select 1 from pg_class c join pg_namespace n on n.oid=c.relnamespace
                  where n.nspname='public' and c.relname='unidade_medida' and c.relrowsecurity) then
    raise exception 'E044 incompleta: unidade_medida sem RLS';
  end if;
  select count(*) into v_n from pg_policies where schemaname='public' and tablename='unidade_medida';
  if v_n <> 3 then raise exception 'E044 incompleta: unidade_medida tem % politicas (esperado 3)', v_n; end if;
  if has_table_privilege('anon','public.unidade_medida','select')
     or not has_table_privilege('authenticated','public.unidade_medida','select')
     or not has_table_privilege('service_role','public.unidade_medida','select') then
    raise exception 'E044 incompleta: privilegios de unidade_medida';
  end if;
  if not (exists (select 1 from public.unidade_medida having count(*) >= 13)) then raise exception 'E044 incompleta: carga incompleta'; end if;
  if not (exists (select 1 from public.unidade_medida where codigo='PAR' and fator_para_base = 2)) then raise exception 'E044 incompleta: PAR diferente de 2'; end if;
  if not (exists (select 1 from public.unidade_medida where codigo='KG' and tipo='peso' and fator_para_base = 1)) then raise exception 'E044 incompleta: KG ausente'; end if;
end
$prova$;

commit;
