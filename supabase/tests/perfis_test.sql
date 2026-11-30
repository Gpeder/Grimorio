begin;
create extension if not exists pgtap with schema extensions;

select plan(16);

-- usuarios do cadastro, do google e da apple; o trigger cria os perfis
insert into auth.users (id, email, raw_user_meta_data)
values
  ('11111111-1111-1111-1111-111111111111', 'a@teste.com', '{"nome": "Ana"}'),
  ('22222222-2222-2222-2222-222222222222', 'b@teste.com', '{"nome": "Bruno"}'),
  ('44444444-4444-4444-4444-444444444444', 'lia@teste.com', '{}'),
  ('55555555-5555-5555-5555-555555555555', 'bl@teste.com',
   '{"full_name": "Bruno Lima", "name": "Outro"}'),
  ('66666666-6666-6666-6666-666666666666', 'cal@teste.com', '{"name": "Cal"}'),
  ('77777777-7777-7777-7777-777777777777', 'longo@teste.com',
   '{"nome": "Abcdefghijklmnopqrstuvwxyzabcdefghijklmnopqrstuvwxyzabcdefgh"}'),
  ('88888888-8888-8888-8888-888888888888', 'x@privaterelay.appleid.com', null);

select is(
  (select count(*)::int from public.perfis where id in (
    '11111111-1111-1111-1111-111111111111',
    '22222222-2222-2222-2222-222222222222',
    '44444444-4444-4444-4444-444444444444',
    '55555555-5555-5555-5555-555555555555',
    '66666666-6666-6666-6666-666666666666',
    '77777777-7777-7777-7777-777777777777',
    '88888888-8888-8888-8888-888888888888'
  )),
  7,
  'trigger cria um perfil por usuario'
);

select is(
  (select nome from public.perfis
   where id = '44444444-4444-4444-4444-444444444444'),
  null,
  'sem nome no cadastro fica null'
);

select is(
  (select nome from public.perfis
   where id = '88888888-8888-8888-8888-888888888888'),
  null,
  'sem metadata nenhum a conta nasce com nome null'
);

select is(
  (select nome from public.perfis
   where id = '55555555-5555-5555-5555-555555555555'),
  'Bruno Lima',
  'nome do google vem do full_name'
);

select is(
  (select nome from public.perfis
   where id = '66666666-6666-6666-6666-666666666666'),
  'Cal',
  'sem full_name usa o name'
);

select is(
  (select nome from public.perfis
   where id = '77777777-7777-7777-7777-777777777777'),
  'Abcdefghijklmnopqrstuvwxyzabcdefghijklmn',
  'nome longo corta em 40'
);

select is(
  (select nome from public.perfis
   where id = '11111111-1111-1111-1111-111111111111'),
  'Ana',
  'nome vem do cadastro'
);

-- entra como A
set local role authenticated;
select set_config(
  'request.jwt.claims',
  '{"sub": "11111111-1111-1111-1111-111111111111", "role": "authenticated"}',
  true
);

select is(
  (select count(*)::int from public.perfis),
  1,
  'A so enxerga o proprio perfil'
);

select is(
  (select nome from public.perfis),
  'Ana',
  'A le o proprio perfil'
);

select is_empty(
  $$ select * from public.perfis
     where id = '22222222-2222-2222-2222-222222222222' $$,
  'A nao le o perfil de B'
);

update public.perfis set nome = 'Ana Lima'
where id = '11111111-1111-1111-1111-111111111111';

select is(
  (select nome from public.perfis),
  'Ana Lima',
  'A edita o proprio perfil'
);

-- update no perfil de B nao acha linha
update public.perfis set nome = 'Hacker'
where id = '22222222-2222-2222-2222-222222222222';

select throws_ok(
  $$ update public.perfis set nome = 'A'
     where id = '11111111-1111-1111-1111-111111111111' $$,
  '23514',
  null,
  'nome com 1 letra falha'
);

select lives_ok(
  $$ update public.perfis set nome = 'Ana'
     where id = '11111111-1111-1111-1111-111111111111' $$,
  'nome com 3 letras passa'
);

select throws_ok(
  $$ insert into public.perfis (id, nome)
     values ('33333333-3333-3333-3333-333333333333', 'Caio') $$,
  '42501',
  null,
  'app nao cria perfil'
);

select throws_ok(
  $$ delete from public.perfis $$,
  '42501',
  null,
  'app nao apaga perfil'
);

-- volta para o dono do banco e confere B
reset role;

select is(
  (select nome from public.perfis
   where id = '22222222-2222-2222-2222-222222222222'),
  'Bruno',
  'A nao edita o perfil de B'
);

select * from finish();
rollback;
