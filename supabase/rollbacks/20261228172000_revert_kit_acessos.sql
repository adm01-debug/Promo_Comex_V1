begin;

-- Reversao de 20261228172000_kit_acessos.sql (E021).
-- Objetos do modelo na ordem inversa: politicas caem junto com as tabelas.
-- As assinaturas sao as completas (sem os defaults) -- com defaults o drop nao casa.

drop table if exists public.acesso_auditoria;
drop table if exists public.acesso_delegacao;
drop table if exists public.acesso_papeis;
drop table if exists public.acesso_usuario;

drop function if exists public.acesso_meu_time_id();
drop function if exists public.acesso_auditar(text, text, text, uuid, jsonb, jsonb, text, uuid);
drop function if exists public.acesso_pode(text, text, uuid, text, text, text);
drop function if exists public.acesso_tem_papel(text, text);
drop function if exists public.acesso_meus_papeis(text);
drop function if exists public.acesso_chefe_id(text);
drop function if exists public.acesso_minha_conta_id();
drop function if exists public.acesso_meu_colaborador_id();

commit;
