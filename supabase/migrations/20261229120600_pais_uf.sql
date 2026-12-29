-- E041 — tabelas de referência `pais` e `uf`, com carga.
--
-- Fase F03. Tabelas [PADRAO SEM TENANT]: sem `tenant_id` e sem `a_fill_tenant_id`.
-- Grupo G01: todos leem; só o administrador cria, altera e cancela.
-- Cargas: 249 países (Anexo A da F03, ISO 3166-1) e as 27 unidades da federação.
--
-- Divergências registradas no PROGRESSO.md:
--   D-40  A E096 (`importador_cnpj`) depende de `uf`; a E041 é a dona da tabela e
--         vem antes dela nesta mesma PR.
--   D-41  `codigo_bacen` e `acordo_preferencial` ficam sem carga: a pesquisa não
--         traz a tabela do Banco Central nem a lista de acordos (achado da E041).

begin;

-- 1. Tabelas.
create table if not exists public.pais (
  id                  uuid        not null default gen_random_uuid(),
  codigo_iso2         text        not null,
  codigo_iso3         text        not null,
  codigo_bacen        text,
  nome_pt             text        not null,
  nome_en             text        not null,
  nome_local          text,
  acordo_preferencial boolean     not null default false,
  observacao          text,
  ativo               boolean     not null default true,
  cancelado_em        timestamptz,
  cancelado_por       uuid,
  motivo_cancelamento text,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_pais primary key (id)
);

comment on table public.pais is
  'Países, com os códigos usados nos documentos e na declaração de importação.';
comment on column public.pais.codigo_iso2 is 'Código de duas letras da ISO 3166-1: CN, IN, BR.';
comment on column public.pais.codigo_iso3 is 'Código de três letras da ISO 3166-1: CHN, IND, BRA.';
comment on column public.pais.codigo_bacen is 'Código de país do Banco Central usado no Siscomex. Ainda sem carga.';
comment on column public.pais.nome_pt is 'Nome do país em português.';
comment on column public.pais.nome_en is 'Nome do país em inglês.';
comment on column public.pais.nome_local is 'Nome do país no idioma local, quando diferente: 中国.';
comment on column public.pais.acordo_preferencial is
  'Verdadeiro quando há preferência tarifária com o Brasil. Nasce falso; a lista de acordos entra pela tela de cadastros.';
comment on column public.pais.observacao is 'Observação livre do administrador.';
comment on column public.pais.ativo is 'Falso quando o país sai da lista, sem apagar o histórico.';
comment on column public.pais.cancelado_em is 'Momento do cancelamento do cadastro.';
comment on column public.pais.cancelado_por is 'Quem cancelou o cadastro.';
comment on column public.pais.motivo_cancelamento is 'Motivo do cancelamento, obrigatório quando há cancelado_em.';
comment on column public.pais.created_at is 'Momento da criação da linha.';
comment on column public.pais.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.pais.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.pais.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

create table if not exists public.uf (
  id                  uuid        not null default gen_random_uuid(),
  sigla               text        not null,
  nome                text        not null,
  regiao              text        not null,
  codigo_ibge         text        not null,
  cancelado_em        timestamptz,
  cancelado_por       uuid,
  motivo_cancelamento text,
  created_at          timestamptz not null default now(),
  updated_at          timestamptz not null default now(),
  created_by          uuid        default auth.uid(),
  updated_by          uuid,
  constraint pk_uf primary key (id)
);

comment on table public.uf is 'Unidades da federação.';
comment on column public.uf.sigla is 'Sigla de duas letras: SP.';
comment on column public.uf.nome is 'Nome do estado.';
comment on column public.uf.regiao is 'Região do IBGE: Norte, Nordeste, Centro-Oeste, Sudeste ou Sul.';
comment on column public.uf.codigo_ibge is 'Código de duas posições do IBGE: 35.';
comment on column public.uf.cancelado_em is 'Momento do cancelamento do cadastro.';
comment on column public.uf.cancelado_por is 'Quem cancelou o cadastro.';
comment on column public.uf.motivo_cancelamento is 'Motivo do cancelamento, obrigatório quando há cancelado_em.';
comment on column public.uf.created_at is 'Momento da criação da linha.';
comment on column public.uf.updated_at is 'Momento da última alteração, gravado pelo gatilho.';
comment on column public.uf.created_by is 'Quem criou a linha, gravado pelo padrão da coluna.';
comment on column public.uf.updated_by is 'Quem alterou por último, gravado pelo gatilho.';

-- 2. Unicidade, domínio e regras.
alter table public.pais drop constraint if exists uq_pais_codigo_iso2;
alter table public.pais add constraint uq_pais_codigo_iso2 unique (codigo_iso2);
alter table public.pais drop constraint if exists uq_pais_codigo_iso3;
alter table public.pais add constraint uq_pais_codigo_iso3 unique (codigo_iso3);
alter table public.pais drop constraint if exists ck_pais_codigo_iso2;
alter table public.pais add constraint ck_pais_codigo_iso2 check (codigo_iso2 ~ '^[A-Z]{2}$');
alter table public.pais drop constraint if exists ck_pais_codigo_iso3;
alter table public.pais add constraint ck_pais_codigo_iso3 check (codigo_iso3 ~ '^[A-Z]{3}$');
alter table public.pais drop constraint if exists ck_pais_cancelamento;
alter table public.pais add constraint ck_pais_cancelamento
  check (cancelado_em is null or btrim(coalesce(motivo_cancelamento, '')) <> '');

alter table public.uf drop constraint if exists uq_uf_sigla;
alter table public.uf add constraint uq_uf_sigla unique (sigla);
alter table public.uf drop constraint if exists uq_uf_codigo_ibge;
alter table public.uf add constraint uq_uf_codigo_ibge unique (codigo_ibge);
alter table public.uf drop constraint if exists ck_uf_sigla;
alter table public.uf add constraint ck_uf_sigla check (sigla ~ '^[A-Z]{2}$');
alter table public.uf drop constraint if exists ck_uf_codigo_ibge;
alter table public.uf add constraint ck_uf_codigo_ibge check (codigo_ibge ~ '^[0-9]{2}$');
alter table public.uf drop constraint if exists ck_uf_regiao;
alter table public.uf add constraint ck_uf_regiao
  check (regiao in ('Norte', 'Nordeste', 'Centro-Oeste', 'Sudeste', 'Sul'));
alter table public.uf drop constraint if exists ck_uf_cancelamento;
alter table public.uf add constraint ck_uf_cancelamento
  check (cancelado_em is null or btrim(coalesce(motivo_cancelamento, '')) <> '');

-- 3. Gatilho padrão de updated_at e autoria (sem a_fill_tenant_id: tabelas sem empresa).
drop trigger if exists trg_pais_updated_at on public.pais;
create trigger trg_pais_updated_at
  before update on public.pais
  for each row execute function public.comex_marcar_atualizacao();

drop trigger if exists trg_uf_updated_at on public.uf;
create trigger trg_uf_updated_at
  before update on public.uf
  for each row execute function public.comex_marcar_atualizacao();

-- 4. RLS e políticas (G01: todos leem; só administrador cria, altera e cancela).
alter table public.pais enable row level security;
alter table public.uf enable row level security;

drop policy if exists pais_leitura on public.pais;
create policy pais_leitura on public.pais
  for select to authenticated using (true);

drop policy if exists pais_insercao on public.pais;
create policy pais_insercao on public.pais
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])) and cancelado_em is null);

drop policy if exists pais_alteracao on public.pais;
create policy pais_alteracao on public.pais
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])) and cancelado_em is null)
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])) and cancelado_em is null);

drop policy if exists pais_cancelamento on public.pais;
create policy pais_cancelamento on public.pais
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

drop policy if exists uf_leitura on public.uf;
create policy uf_leitura on public.uf
  for select to authenticated using (true);

drop policy if exists uf_insercao on public.uf;
create policy uf_insercao on public.uf
  for insert to authenticated
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])) and cancelado_em is null);

drop policy if exists uf_alteracao on public.uf;
create policy uf_alteracao on public.uf
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])) and cancelado_em is null)
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])) and cancelado_em is null);

drop policy if exists uf_cancelamento on public.uf;
create policy uf_cancelamento on public.uf
  for update to authenticated
  using ((select public.comex_papel_em(array['admin']::public.app_role[])))
  with check ((select public.comex_papel_em(array['admin']::public.app_role[])));

-- 5. Privilégios.
revoke all on public.pais from public, anon, authenticated;
revoke all on public.uf from public, anon, authenticated;
grant select, insert, update on public.pais to authenticated;
grant select, insert, update on public.uf to authenticated;
grant all on public.pais to service_role;
grant all on public.uf to service_role;

-- 6. Cargas.
-- 249 países da ISO 3166-1, Anexo A da E041.
insert into public.pais (codigo_iso2, codigo_iso3, nome_pt, nome_en)
values
  ('AD', 'AND', 'Andorra', 'Andorra'),
  ('AE', 'ARE', 'Emirados Árabes Unidos', 'United Arab Emirates'),
  ('AF', 'AFG', 'Afeganistão', 'Afghanistan'),
  ('AG', 'ATG', 'Antígua e Barbuda', 'Antigua and Barbuda'),
  ('AI', 'AIA', 'Anguila', 'Anguilla'),
  ('AL', 'ALB', 'Albânia', 'Albania'),
  ('AM', 'ARM', 'Armênia', 'Armenia'),
  ('AO', 'AGO', 'Angola', 'Angola'),
  ('AQ', 'ATA', 'Antártida', 'Antarctica'),
  ('AR', 'ARG', 'Argentina', 'Argentina'),
  ('AS', 'ASM', 'Samoa Americana', 'American Samoa'),
  ('AT', 'AUT', 'Áustria', 'Austria'),
  ('AU', 'AUS', 'Austrália', 'Australia'),
  ('AW', 'ABW', 'Aruba', 'Aruba'),
  ('AX', 'ALA', 'Ilhas Aland', 'Åland Islands'),
  ('AZ', 'AZE', 'Azerbaijão', 'Azerbaijan'),
  ('BA', 'BIH', 'Bósnia e Herzegovina', 'Bosnia and Herzegovina'),
  ('BB', 'BRB', 'Barbados', 'Barbados'),
  ('BD', 'BGD', 'Bangladesh', 'Bangladesh'),
  ('BE', 'BEL', 'Bélgica', 'Belgium'),
  ('BF', 'BFA', 'Burquina Faso', 'Burkina Faso'),
  ('BG', 'BGR', 'Bulgária', 'Bulgaria'),
  ('BH', 'BHR', 'Barein', 'Bahrain'),
  ('BI', 'BDI', 'Burundi', 'Burundi'),
  ('BJ', 'BEN', 'Benin', 'Benin'),
  ('BL', 'BLM', 'São Bartolomeu', 'Saint Barthélemy'),
  ('BM', 'BMU', 'Bermudas', 'Bermuda'),
  ('BN', 'BRN', 'Brunei', 'Brunei'),
  ('BO', 'BOL', 'Bolívia', 'Bolivia'),
  ('BQ', 'BES', 'Países Baixos Caribenhos', 'Caribbean Netherlands'),
  ('BR', 'BRA', 'Brasil', 'Brazil'),
  ('BS', 'BHS', 'Bahamas', 'Bahamas'),
  ('BT', 'BTN', 'Butão', 'Bhutan'),
  ('BV', 'BVT', 'Ilha Bouvet', 'Bouvet Island'),
  ('BW', 'BWA', 'Botsuana', 'Botswana'),
  ('BY', 'BLR', 'Bielorrússia', 'Belarus'),
  ('BZ', 'BLZ', 'Belize', 'Belize'),
  ('CA', 'CAN', 'Canadá', 'Canada'),
  ('CC', 'CCK', 'Ilhas Cocos', 'Cocos (Keeling) Islands'),
  ('CD', 'COD', 'República Democrática do Congo', 'Democratic Republic of the Congo'),
  ('CF', 'CAF', 'República Centro-Africana', 'Central African Republic'),
  ('CG', 'COG', 'República do Congo', 'Republic of the Congo'),
  ('CH', 'CHE', 'Suíça', 'Switzerland'),
  ('CI', 'CIV', 'Costa do Marfim', 'Côte d''Ivoire'),
  ('CK', 'COK', 'Ilhas Cook', 'Cook Islands'),
  ('CL', 'CHL', 'Chile', 'Chile'),
  ('CM', 'CMR', 'Camarões', 'Cameroon'),
  ('CN', 'CHN', 'China', 'China'),
  ('CO', 'COL', 'Colômbia', 'Colombia'),
  ('CR', 'CRI', 'Costa Rica', 'Costa Rica'),
  ('CU', 'CUB', 'Cuba', 'Cuba'),
  ('CV', 'CPV', 'Cabo Verde', 'Cape Verde'),
  ('CW', 'CUW', 'Curaçao', 'Curaçao'),
  ('CX', 'CXR', 'Ilha Christmas', 'Christmas Island'),
  ('CY', 'CYP', 'Chipre', 'Cyprus'),
  ('CZ', 'CZE', 'Tchéquia', 'Czechia'),
  ('DE', 'DEU', 'Alemanha', 'Germany'),
  ('DJ', 'DJI', 'Djibuti', 'Djibouti'),
  ('DK', 'DNK', 'Dinamarca', 'Denmark'),
  ('DM', 'DMA', 'Dominica', 'Dominica'),
  ('DO', 'DOM', 'República Dominicana', 'Dominican Republic'),
  ('DZ', 'DZA', 'Argélia', 'Algeria'),
  ('EC', 'ECU', 'Equador', 'Ecuador'),
  ('EE', 'EST', 'Estônia', 'Estonia'),
  ('EG', 'EGY', 'Egito', 'Egypt'),
  ('EH', 'ESH', 'Saara Ocidental', 'Western Sahara'),
  ('ER', 'ERI', 'Eritreia', 'Eritrea'),
  ('ES', 'ESP', 'Espanha', 'Spain'),
  ('ET', 'ETH', 'Etiópia', 'Ethiopia'),
  ('FI', 'FIN', 'Finlândia', 'Finland'),
  ('FJ', 'FJI', 'Fiji', 'Fiji'),
  ('FK', 'FLK', 'Ilhas Malvinas (Falkland)', 'Falkland Islands'),
  ('FM', 'FSM', 'Micronésia', 'Micronesia'),
  ('FO', 'FRO', 'Ilhas Faroé', 'Faroe Islands'),
  ('FR', 'FRA', 'França', 'France'),
  ('GA', 'GAB', 'Gabão', 'Gabon'),
  ('GB', 'GBR', 'Reino Unido', 'United Kingdom'),
  ('GD', 'GRD', 'Granada', 'Grenada'),
  ('GE', 'GEO', 'Geórgia', 'Georgia'),
  ('GF', 'GUF', 'Guiana Francesa', 'French Guiana'),
  ('GG', 'GGY', 'Guernsey', 'Guernsey'),
  ('GH', 'GHA', 'Gana', 'Ghana'),
  ('GI', 'GIB', 'Gibraltar', 'Gibraltar'),
  ('GL', 'GRL', 'Groenlândia', 'Greenland'),
  ('GM', 'GMB', 'Gâmbia', 'Gambia'),
  ('GN', 'GIN', 'Guiné', 'Guinea'),
  ('GP', 'GLP', 'Guadalupe', 'Guadeloupe'),
  ('GQ', 'GNQ', 'Guiné Equatorial', 'Equatorial Guinea'),
  ('GR', 'GRC', 'Grécia', 'Greece'),
  ('GS', 'SGS', 'Ilhas Geórgia do Sul e Sandwich do Sul', 'South Georgia and South Sandwich Islands'),
  ('GT', 'GTM', 'Guatemala', 'Guatemala'),
  ('GU', 'GUM', 'Guam', 'Guam'),
  ('GW', 'GNB', 'Guiné-Bissau', 'Guinea-Bissau'),
  ('GY', 'GUY', 'Guiana', 'Guyana'),
  ('HK', 'HKG', 'Hong Kong', 'Hong Kong'),
  ('HM', 'HMD', 'Ilhas Heard e McDonald', 'Heard and McDonald Islands'),
  ('HN', 'HND', 'Honduras', 'Honduras'),
  ('HR', 'HRV', 'Croácia', 'Croatia'),
  ('HT', 'HTI', 'Haiti', 'Haiti'),
  ('HU', 'HUN', 'Hungria', 'Hungary'),
  ('ID', 'IDN', 'Indonésia', 'Indonesia'),
  ('IE', 'IRL', 'Irlanda', 'Ireland'),
  ('IL', 'ISR', 'Israel', 'Israel'),
  ('IM', 'IMN', 'Ilha de Man', 'Isle of Man'),
  ('IN', 'IND', 'Índia', 'India'),
  ('IO', 'IOT', 'Território Britânico do Oceano Índico', 'British Indian Ocean Territory'),
  ('IQ', 'IRQ', 'Iraque', 'Iraq'),
  ('IR', 'IRN', 'Irã', 'Iran'),
  ('IS', 'ISL', 'Islândia', 'Iceland'),
  ('IT', 'ITA', 'Itália', 'Italy'),
  ('JE', 'JEY', 'Jersey', 'Jersey'),
  ('JM', 'JAM', 'Jamaica', 'Jamaica'),
  ('JO', 'JOR', 'Jordânia', 'Jordan'),
  ('JP', 'JPN', 'Japão', 'Japan'),
  ('KE', 'KEN', 'Quênia', 'Kenya'),
  ('KG', 'KGZ', 'Quirguistão', 'Kyrgyzstan'),
  ('KH', 'KHM', 'Camboja', 'Cambodia'),
  ('KI', 'KIR', 'Quiribati', 'Kiribati'),
  ('KM', 'COM', 'Comores', 'Comoros'),
  ('KN', 'KNA', 'São Cristóvão e Névis', 'Saint Kitts and Nevis'),
  ('KP', 'PRK', 'Coreia do Norte', 'North Korea'),
  ('KR', 'KOR', 'Coreia do Sul', 'South Korea'),
  ('KW', 'KWT', 'Kuwait', 'Kuwait'),
  ('KY', 'CYM', 'Ilhas Cayman', 'Cayman Islands'),
  ('KZ', 'KAZ', 'Cazaquistão', 'Kazakhstan'),
  ('LA', 'LAO', 'Laos', 'Laos'),
  ('LB', 'LBN', 'Líbano', 'Lebanon'),
  ('LC', 'LCA', 'Santa Lúcia', 'Saint Lucia'),
  ('LI', 'LIE', 'Liechtenstein', 'Liechtenstein'),
  ('LK', 'LKA', 'Sri Lanka', 'Sri Lanka'),
  ('LR', 'LBR', 'Libéria', 'Liberia'),
  ('LS', 'LSO', 'Lesoto', 'Lesotho'),
  ('LT', 'LTU', 'Lituânia', 'Lithuania'),
  ('LU', 'LUX', 'Luxemburgo', 'Luxembourg'),
  ('LV', 'LVA', 'Letônia', 'Latvia'),
  ('LY', 'LBY', 'Líbia', 'Libya'),
  ('MA', 'MAR', 'Marrocos', 'Morocco'),
  ('MC', 'MCO', 'Mônaco', 'Monaco'),
  ('MD', 'MDA', 'Moldávia', 'Moldova'),
  ('ME', 'MNE', 'Montenegro', 'Montenegro'),
  ('MF', 'MAF', 'São Martinho', 'Saint Martin'),
  ('MG', 'MDG', 'Madagascar', 'Madagascar'),
  ('MH', 'MHL', 'Ilhas Marshall', 'Marshall Islands'),
  ('MK', 'MKD', 'Macedônia do Norte', 'North Macedonia'),
  ('ML', 'MLI', 'Mali', 'Mali'),
  ('MM', 'MMR', 'Mianmar', 'Myanmar'),
  ('MN', 'MNG', 'Mongólia', 'Mongolia'),
  ('MO', 'MAC', 'Macau', 'Macao'),
  ('MP', 'MNP', 'Ilhas Marianas do Norte', 'Northern Mariana Islands'),
  ('MQ', 'MTQ', 'Martinica', 'Martinique'),
  ('MR', 'MRT', 'Mauritânia', 'Mauritania'),
  ('MS', 'MSR', 'Montserrat', 'Montserrat'),
  ('MT', 'MLT', 'Malta', 'Malta'),
  ('MU', 'MUS', 'Maurício', 'Mauritius'),
  ('MV', 'MDV', 'Maldivas', 'Maldives'),
  ('MW', 'MWI', 'Malaui', 'Malawi'),
  ('MX', 'MEX', 'México', 'Mexico'),
  ('MY', 'MYS', 'Malásia', 'Malaysia'),
  ('MZ', 'MOZ', 'Moçambique', 'Mozambique'),
  ('NA', 'NAM', 'Namíbia', 'Namibia'),
  ('NC', 'NCL', 'Nova Caledônia', 'New Caledonia'),
  ('NE', 'NER', 'Níger', 'Niger'),
  ('NF', 'NFK', 'Ilha Norfolk', 'Norfolk Island'),
  ('NG', 'NGA', 'Nigéria', 'Nigeria'),
  ('NI', 'NIC', 'Nicarágua', 'Nicaragua'),
  ('NL', 'NLD', 'Países Baixos', 'Netherlands'),
  ('NO', 'NOR', 'Noruega', 'Norway'),
  ('NP', 'NPL', 'Nepal', 'Nepal'),
  ('NR', 'NRU', 'Nauru', 'Nauru'),
  ('NU', 'NIU', 'Niue', 'Niue'),
  ('NZ', 'NZL', 'Nova Zelândia', 'New Zealand'),
  ('OM', 'OMN', 'Omã', 'Oman'),
  ('PA', 'PAN', 'Panamá', 'Panama'),
  ('PE', 'PER', 'Peru', 'Peru'),
  ('PF', 'PYF', 'Polinésia Francesa', 'French Polynesia'),
  ('PG', 'PNG', 'Papua-Nova Guiné', 'Papua New Guinea'),
  ('PH', 'PHL', 'Filipinas', 'Philippines'),
  ('PK', 'PAK', 'Paquistão', 'Pakistan'),
  ('PL', 'POL', 'Polônia', 'Poland'),
  ('PM', 'SPM', 'São Pedro e Miquelão', 'Saint Pierre and Miquelon'),
  ('PN', 'PCN', 'Ilhas Pitcairn', 'Pitcairn Islands'),
  ('PR', 'PRI', 'Porto Rico', 'Puerto Rico'),
  ('PS', 'PSE', 'Palestina', 'Palestine'),
  ('PT', 'PRT', 'Portugal', 'Portugal'),
  ('PW', 'PLW', 'Palau', 'Palau'),
  ('PY', 'PRY', 'Paraguai', 'Paraguay'),
  ('QA', 'QAT', 'Catar', 'Qatar'),
  ('RE', 'REU', 'Reunião', 'Réunion'),
  ('RO', 'ROU', 'Romênia', 'Romania'),
  ('RS', 'SRB', 'Sérvia', 'Serbia'),
  ('RU', 'RUS', 'Rússia', 'Russia'),
  ('RW', 'RWA', 'Ruanda', 'Rwanda'),
  ('SA', 'SAU', 'Arábia Saudita', 'Saudi Arabia'),
  ('SB', 'SLB', 'Ilhas Salomão', 'Solomon Islands'),
  ('SC', 'SYC', 'Seicheles', 'Seychelles'),
  ('SD', 'SDN', 'Sudão', 'Sudan'),
  ('SE', 'SWE', 'Suécia', 'Sweden'),
  ('SG', 'SGP', 'Singapura', 'Singapore'),
  ('SH', 'SHN', 'Santa Helena', 'Saint Helena'),
  ('SI', 'SVN', 'Eslovênia', 'Slovenia'),
  ('SJ', 'SJM', 'Svalbard e Jan Mayen', 'Svalbard and Jan Mayen'),
  ('SK', 'SVK', 'Eslováquia', 'Slovakia'),
  ('SL', 'SLE', 'Serra Leoa', 'Sierra Leone'),
  ('SM', 'SMR', 'San Marino', 'San Marino'),
  ('SN', 'SEN', 'Senegal', 'Senegal'),
  ('SO', 'SOM', 'Somália', 'Somalia'),
  ('SR', 'SUR', 'Suriname', 'Suriname'),
  ('SS', 'SSD', 'Sudão do Sul', 'South Sudan'),
  ('ST', 'STP', 'São Tomé e Príncipe', 'São Tomé and Príncipe'),
  ('SV', 'SLV', 'El Salvador', 'El Salvador'),
  ('SX', 'SXM', 'Sint Maarten', 'Sint Maarten'),
  ('SY', 'SYR', 'Síria', 'Syria'),
  ('SZ', 'SWZ', 'Essuatíni', 'Eswatini'),
  ('TC', 'TCA', 'Ilhas Turcas e Caicos', 'Turks and Caicos Islands'),
  ('TD', 'TCD', 'Chade', 'Chad'),
  ('TF', 'ATF', 'Territórios Franceses do Sul', 'French Southern Territories'),
  ('TG', 'TGO', 'Togo', 'Togo'),
  ('TH', 'THA', 'Tailândia', 'Thailand'),
  ('TJ', 'TJK', 'Tadjiquistão', 'Tajikistan'),
  ('TK', 'TKL', 'Tokelau', 'Tokelau'),
  ('TL', 'TLS', 'Timor-Leste', 'Timor-Leste'),
  ('TM', 'TKM', 'Turcomenistão', 'Turkmenistan'),
  ('TN', 'TUN', 'Tunísia', 'Tunisia'),
  ('TO', 'TON', 'Tonga', 'Tonga'),
  ('TR', 'TUR', 'Turquia', 'Türkiye'),
  ('TT', 'TTO', 'Trinidad e Tobago', 'Trinidad and Tobago'),
  ('TV', 'TUV', 'Tuvalu', 'Tuvalu'),
  ('TW', 'TWN', 'Taiwan', 'Taiwan'),
  ('TZ', 'TZA', 'Tanzânia', 'Tanzania'),
  ('UA', 'UKR', 'Ucrânia', 'Ukraine'),
  ('UG', 'UGA', 'Uganda', 'Uganda'),
  ('UM', 'UMI', 'Ilhas Menores Distantes dos EUA', 'U.S. Outlying Islands'),
  ('US', 'USA', 'Estados Unidos', 'United States'),
  ('UY', 'URY', 'Uruguai', 'Uruguay'),
  ('UZ', 'UZB', 'Uzbequistão', 'Uzbekistan'),
  ('VA', 'VAT', 'Cidade do Vaticano', 'Vatican City'),
  ('VC', 'VCT', 'São Vicente e Granadinas', 'Saint Vincent and Grenadines'),
  ('VE', 'VEN', 'Venezuela', 'Venezuela'),
  ('VG', 'VGB', 'Ilhas Virgens Britânicas', 'British Virgin Islands'),
  ('VI', 'VIR', 'Ilhas Virgens Americanas', 'U.S. Virgin Islands'),
  ('VN', 'VNM', 'Vietnã', 'Vietnam'),
  ('VU', 'VUT', 'Vanuatu', 'Vanuatu'),
  ('WF', 'WLF', 'Wallis e Futuna', 'Wallis and Futuna'),
  ('WS', 'WSM', 'Samoa', 'Samoa'),
  ('YE', 'YEM', 'Iêmen', 'Yemen'),
  ('YT', 'MYT', 'Mayotte', 'Mayotte'),
  ('ZA', 'ZAF', 'África do Sul', 'South Africa'),
  ('ZM', 'ZMB', 'Zâmbia', 'Zambia'),
  ('ZW', 'ZWE', 'Zimbábue', 'Zimbabwe')
on conflict (codigo_iso2) do nothing;

-- Nome local só da China (exemplo do contrato).
update public.pais set nome_local = '中国' where codigo_iso2 = 'CN';

-- 27 unidades da federação, lista da E041.
insert into public.uf (sigla, nome, regiao, codigo_ibge)
values
  ('AC', 'Acre', 'Norte', '12'),
  ('AL', 'Alagoas', 'Nordeste', '27'),
  ('AP', 'Amapá', 'Norte', '16'),
  ('AM', 'Amazonas', 'Norte', '13'),
  ('BA', 'Bahia', 'Nordeste', '29'),
  ('CE', 'Ceará', 'Nordeste', '23'),
  ('DF', 'Distrito Federal', 'Centro-Oeste', '53'),
  ('ES', 'Espírito Santo', 'Sudeste', '32'),
  ('GO', 'Goiás', 'Centro-Oeste', '52'),
  ('MA', 'Maranhão', 'Nordeste', '21'),
  ('MT', 'Mato Grosso', 'Centro-Oeste', '51'),
  ('MS', 'Mato Grosso do Sul', 'Centro-Oeste', '50'),
  ('MG', 'Minas Gerais', 'Sudeste', '31'),
  ('PA', 'Pará', 'Norte', '15'),
  ('PB', 'Paraíba', 'Nordeste', '25'),
  ('PR', 'Paraná', 'Sul', '41'),
  ('PE', 'Pernambuco', 'Nordeste', '26'),
  ('PI', 'Piauí', 'Nordeste', '22'),
  ('RJ', 'Rio de Janeiro', 'Sudeste', '33'),
  ('RN', 'Rio Grande do Norte', 'Nordeste', '24'),
  ('RS', 'Rio Grande do Sul', 'Sul', '43'),
  ('RO', 'Rondônia', 'Norte', '11'),
  ('RR', 'Roraima', 'Norte', '14'),
  ('SC', 'Santa Catarina', 'Sul', '42'),
  ('SP', 'São Paulo', 'Sudeste', '35'),
  ('SE', 'Sergipe', 'Nordeste', '28'),
  ('TO', 'Tocantins', 'Norte', '17')
on conflict (sigla) do nothing;

-- 7. Prova.
do $prova$
declare
  v_faltando text;
  v_pol      integer;
  v_paises   integer;
  v_ufs      integer;
begin
  select count(*) into v_paises from public.pais;
  select count(*) into v_ufs from public.uf;

  select string_agg(item, '; ') into v_faltando
    from (select 'tabela pais' as item where to_regclass('public.pais') is null
          union all
          select 'tabela uf' where to_regclass('public.uf') is null
          union all
          select 'gatilho trg_pais_updated_at' where not exists (
            select 1 from pg_trigger
             where tgrelid = 'public.pais'::regclass and tgname = 'trg_pais_updated_at')
          union all
          select 'gatilho trg_uf_updated_at' where not exists (
            select 1 from pg_trigger
             where tgrelid = 'public.uf'::regclass and tgname = 'trg_uf_updated_at')
          union all
          select 'RLS em pais' where not (
            select relrowsecurity from pg_class where oid = 'public.pais'::regclass)
          union all
          select 'RLS em uf' where not (
            select relrowsecurity from pg_class where oid = 'public.uf'::regclass)
          union all
          select 'restringe ' || nome from (
            select conname as nome from pg_constraint
             where conrelid = 'public.pais'::regclass
               and conname in ('uq_pais_codigo_iso2', 'uq_pais_codigo_iso3', 'ck_pais_codigo_iso2',
                               'ck_pais_codigo_iso3', 'ck_pais_cancelamento')
            union all
            select conname from pg_constraint
             where conrelid = 'public.uf'::regclass
               and conname in ('uq_uf_sigla', 'uq_uf_codigo_ibge', 'ck_uf_sigla',
                               'ck_uf_codigo_ibge', 'ck_uf_regiao', 'ck_uf_cancelamento')
          ) as existentes
         where not exists (
           select 1 from pg_constraint k
            where k.conrelid in ('public.pais'::regclass, 'public.uf'::regclass)
              and k.conname = existentes.nome)
          union all
          select 'carga de pais incompleta: ' || v_paises where v_paises < 249
          union all
          select 'carga de uf incompleta: ' || v_ufs where v_ufs < 27
          union all
          select 'pais BR/CN/IN/HK ausente' where not exists (
            select 1 from public.pais
             where codigo_iso2 = 'BR' and codigo_iso3 = 'BRA')
            or not exists (select 1 from public.pais where codigo_iso2 = 'CN' and codigo_iso3 = 'CHN')
            or not exists (select 1 from public.pais where codigo_iso2 = 'IN' and codigo_iso3 = 'IND')
            or not exists (select 1 from public.pais where codigo_iso2 = 'HK' and codigo_iso3 = 'HKG')
          union all
          select 'uf SP com codigo_ibge 35 ausente' where not exists (
            select 1 from public.uf where sigla = 'SP' and codigo_ibge = '35')
         ) as faltas;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'pais';
  if v_pol <> 4 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas em pais: ' || v_pol || ' (esperado 4)';
  end if;

  select count(*) into v_pol from pg_policies
   where schemaname = 'public' and tablename = 'uf';
  if v_pol <> 4 then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politicas em uf: ' || v_pol || ' (esperado 4)';
  end if;

  if exists (select 1 from pg_policies where schemaname = 'public'
              and tablename in ('pais', 'uf') and permissive = 'RESTRICTIVE') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'politica restritiva inesperada';
  end if;

  if has_table_privilege('anon', 'public.pais', 'select')
     or has_table_privilege('anon', 'public.uf', 'select')
     or not has_table_privilege('authenticated', 'public.pais', 'select')
     or not has_table_privilege('authenticated', 'public.uf', 'select')
     or has_table_privilege('authenticated', 'public.pais', 'delete')
     or has_table_privilege('authenticated', 'public.uf', 'delete')
     or not has_table_privilege('service_role', 'public.pais', 'select')
     or not has_table_privilege('service_role', 'public.uf', 'select') then
    v_faltando := coalesce(v_faltando || '; ', '') || 'privilegios';
  end if;

  if v_faltando is not null then
    raise exception 'E041 incompleta: %', v_faltando;
  end if;
end
$prova$;

commit;
