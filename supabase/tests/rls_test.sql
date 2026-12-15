-- Run in local Supabase using: supabase test db
-- Requires the schema migration to have been applied.
begin;
create extension if not exists pgtap with schema extensions;
select plan(9);
-- Use existing auth user identities only in this rolled-back test transaction.
insert into auth.users(id,instance_id,aud,role,email,encrypted_password,email_confirmed_at,created_at,updated_at)
values
 ('11111111-1111-4111-8111-111111111111','00000000-0000-0000-0000-000000000000','authenticated','authenticated','forge1@example.test','',now(),now(),now()),
 ('22222222-2222-4222-8222-222222222222','00000000-0000-0000-0000-000000000000','authenticated','authenticated','forge2@example.test','',now(),now(),now());
insert into public.user_workout_backups(user_id,payload) values
 ('11111111-1111-4111-8111-111111111111','{"owner":1}'),
 ('22222222-2222-4222-8222-222222222222','{"owner":2}');
insert into public.exercises(id,name,muscle_group) values ('forge-test','Rosca','Biceps') on conflict do nothing;
insert into public.workout_sessions(id,user_id,kind,started_at) values
 ('aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','11111111-1111-4111-8111-111111111111','A',now()),
 ('bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','22222222-2222-4222-8222-222222222222','B',now());
insert into public.set_logs(id,session_id,exercise_id,set_number,reps,weight_kg,completed_at) values
 ('cccccccc-cccc-4ccc-8ccc-cccccccccccc','aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa','forge-test',1,8,20,now()),
 ('dddddddd-dddd-4ddd-8ddd-dddddddddddd','bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb','forge-test',1,8,30,now());
set local role authenticated;
set local request.jwt.claim.sub = '11111111-1111-4111-8111-111111111111';
select results_eq('select count(*) from public.user_workout_backups',array[1::bigint],'Only own backup visible');
select results_eq('select count(*) from public.workout_sessions',array[1::bigint],'Only own session visible');
select results_eq('select count(*) from public.set_logs',array[1::bigint],'Only own sets visible');
select results_eq('select count(*) from public.exercises where id = ''forge-test''',array[1::bigint],'Authenticated catalog readable');
select throws_ok('insert into public.user_workout_backups(user_id,payload) values (''22222222-2222-4222-8222-222222222222'',''{}'')','42501',null,'Cannot insert backup for another user');
select throws_ok('update public.user_workout_backups set user_id = ''22222222-2222-4222-8222-222222222222'' where user_id = ''11111111-1111-4111-8111-111111111111''','42501',null,'Cannot reassign own backup');
select throws_ok('insert into public.set_logs(id,session_id,exercise_id,set_number,reps,completed_at) values (gen_random_uuid(),''bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb'',''forge-test'',2,8,now())','42501',null,'Cannot write set in another user session');
select throws_ok('delete from public.set_logs where session_id = ''aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa''','42501',null,'Authenticated cannot delete audit sets');
select throws_ok('insert into public.exercises(id,name,muscle_group) values (''forbidden'',''X'',''X'')','42501',null,'Authenticated cannot modify catalog');
select * from finish();
rollback;
