-- E032 - rota de eventos: publicacao na outbox, distribuicao por destino,
-- recebimento sem duplicar e evento sem tratador.
-- Cria os proprios dados e termina em rollback.
begin;

select plan(12);

-- 1. Destino de teste que assina o evento de rota do kit.
insert into public.evento_destinos (nome, url, tipos, segredo_env)
values ('prova.rota', 'https://prova.local/eventos', array['kit.rota.teste'], 'PROMO_EVENTOS_PROVA')
on conflict (nome) do update set tipos = excluded.tipos, ativo = true;

select is((select count(*) from public.evento_destinos where nome = 'prova.rota' and ativo), 1::bigint,
  '1 o destino de teste existe e esta ligado');

-- 2. O teste de rota cria o evento na outbox e a entrega pendente.
select set_config('prova.rota', public.eventos_rota_testar('comex', 'prova.rota')::text, true);
select is(jsonb_array_length(current_setting('prova.rota')::jsonb), 1,
  '2 o teste de rota responde por um destino');
select is((current_setting('prova.rota')::jsonb->0->>'resultado') <> 'desligado', true,
  '3 o destino ligado nao fica de fora');
select is((select count(*) from public.outbox o
            join public.outbox_entregas e on e.evento_id = o.evento_id
           where o.tipo = 'kit.rota.teste' and o.origem = 'comex' and e.destino = 'prova.rota'), 1::bigint,
  '4 a outbox guarda o evento e a entrega pendente do destino');
select is((select e.status from public.outbox_entregas e
            join public.outbox o on o.evento_id = e.evento_id
           where o.tipo = 'kit.rota.teste' and e.destino = 'prova.rota' limit 1), 'pendente',
  '5 a entrega nasce pendente, esperando o despachante');

-- 2b. Rodar o teste de novo nao empilha evento: a entrega que ja espera e
-- reaproveitada.
select public.eventos_rota_testar('comex', 'prova.rota');
select is((select count(*) from public.outbox o
            join public.outbox_entregas e on e.evento_id = o.evento_id
           where o.tipo = 'kit.rota.teste' and o.origem = 'comex' and e.destino = 'prova.rota'), 1::bigint,
  '6 rodar o teste de novo nao empilha evento nem entrega');

-- 3. Destino desligado nao recebe.
update public.evento_destinos set ativo = false where nome = 'prova.rota';
select ok(public.eventos_rota_testar('comex', 'prova.rota')::text like '%desligado%',
  '7 destino desligado responde desligado e nao recebe');
update public.evento_destinos set ativo = true where nome = 'prova.rota';

-- 4. Recebimento: o mesmo evento_id duas vezes deixa uma linha na inbox.
select set_config('prova.evento_id', gen_random_uuid()::text, true);
select ok(public.eventos_receber(current_setting('prova.evento_id')::uuid, 'kit.rota.teste',
          'prova', now(), '{}'::jsonb, '{}'::jsonb),
  '8 o primeiro recebimento do evento e aceito');
select is(public.eventos_receber(current_setting('prova.evento_id')::uuid, 'kit.rota.teste',
          'prova', now(), '{}'::jsonb, '{}'::jsonb), false,
  '9 o segundo recebimento do mesmo evento e recusado por repetido');
select is((select count(*) from public.evento_inbox where evento_id = current_setting('prova.evento_id')::uuid),
          1::bigint,
  '10 a inbox guarda uma linha so, apesar das duas entregas');

-- 5. Evento recebido sem tratador fica com motivo = 'sem_tratador'.
select ok(public.eventos_receber(gen_random_uuid(), 'kit.prova.sem_tratador',
          'prova', now(), '{}'::jsonb, '{}'::jsonb),
  '11 evento de tipo sem tratador e recebido, sem derrubar quem envia');
select is((select motivo from public.evento_inbox where tipo = 'kit.prova.sem_tratador'
            order by recebido_em desc limit 1), 'sem_tratador',
  '12 o evento sem tratador fica com motivo sem_tratador');

select * from finish();
rollback;
