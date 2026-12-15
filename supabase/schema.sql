-- FORGE v0.3: idempotent security migration for existing v0.2 databases.
-- Run with a privileged database migration role, never with the browser key.
create table if not exists public.user_workout_backups (
  user_id uuid primary key references auth.users(id) on delete cascade,
  payload jsonb not null,
  updated_at timestamptz not null default now()
);
create table if not exists public.exercises (
  id text primary key, name text not null, muscle_group text not null,
  is_cardio boolean not null default false
);
create table if not exists public.workout_sessions (
  id uuid primary key,
  user_id uuid not null references auth.users(id) on delete cascade,
  kind text not null check (kind in ('A','B')),
  started_at timestamptz not null,
  finished_at timestamptz
);
create table if not exists public.set_logs (
  id uuid primary key,
  session_id uuid not null references public.workout_sessions(id) on delete cascade,
  exercise_id text not null references public.exercises(id),
  set_number integer not null check (set_number > 0),
  reps integer check (reps > 0),
  weight_kg numeric(8,2) check (weight_kg >= 0),
  duration_seconds integer check (duration_seconds > 0),
  completed_at timestamptz not null,
  unique(session_id,exercise_id,set_number)
);
create index if not exists idx_workout_sessions_user on public.workout_sessions(user_id,started_at desc);
create index if not exists idx_set_logs_session on public.set_logs(session_id);

alter table public.user_workout_backups enable row level security;
alter table public.exercises enable row level security;
alter table public.workout_sessions enable row level security;
alter table public.set_logs enable row level security;

-- Grants are a separate authorization layer from RLS.
revoke all on public.user_workout_backups,public.exercises,public.workout_sessions,public.set_logs from anon,authenticated;
grant select,insert,update on public.user_workout_backups to authenticated;
grant select on public.exercises to authenticated;
grant select,insert,update on public.workout_sessions to authenticated;
grant select,insert on public.set_logs to authenticated;

-- Drop prior v0.2 policies and any names from this migration so reruns work.
drop policy if exists "read own backup" on public.user_workout_backups;
drop policy if exists "insert own backup" on public.user_workout_backups;
drop policy if exists "update own backup" on public.user_workout_backups;
drop policy if exists "exercise catalog read" on public.exercises;
drop policy if exists "session own read" on public.workout_sessions;
drop policy if exists "session own insert" on public.workout_sessions;
drop policy if exists "session own update" on public.workout_sessions;
drop policy if exists "set own read" on public.set_logs;
drop policy if exists "set own insert" on public.set_logs;
drop policy if exists "backup_select_owner" on public.user_workout_backups;
drop policy if exists "backup_insert_owner" on public.user_workout_backups;
drop policy if exists "backup_update_owner" on public.user_workout_backups;
drop policy if exists "exercise_select_authenticated" on public.exercises;
drop policy if exists "session_select_owner" on public.workout_sessions;
drop policy if exists "session_insert_owner" on public.workout_sessions;
drop policy if exists "session_update_owner" on public.workout_sessions;
drop policy if exists "set_select_owner" on public.set_logs;
drop policy if exists "set_insert_owner" on public.set_logs;

create policy backup_select_owner on public.user_workout_backups
 for select to authenticated using ((select auth.uid()) = user_id);
create policy backup_insert_owner on public.user_workout_backups
 for insert to authenticated with check ((select auth.uid()) = user_id);
create policy backup_update_owner on public.user_workout_backups
 for update to authenticated using ((select auth.uid()) = user_id)
 with check ((select auth.uid()) = user_id);

-- Catalog is readable by signed-in users; no browser writes permitted.
create policy exercise_select_authenticated on public.exercises
 for select to authenticated using (true);

create policy session_select_owner on public.workout_sessions
 for select to authenticated using ((select auth.uid()) = user_id);
create policy session_insert_owner on public.workout_sessions
 for insert to authenticated with check ((select auth.uid()) = user_id);
create policy session_update_owner on public.workout_sessions
 for update to authenticated using ((select auth.uid()) = user_id)
 with check ((select auth.uid()) = user_id);

create policy set_select_owner on public.set_logs
 for select to authenticated using (
   exists(select 1 from public.workout_sessions s
     where s.id = set_logs.session_id and s.user_id = (select auth.uid()))
 );
create policy set_insert_owner on public.set_logs
 for insert to authenticated with check (
   exists(select 1 from public.workout_sessions s
     where s.id = set_logs.session_id and s.user_id = (select auth.uid()))
 );
-- No UPDATE or DELETE policy/grant on set_logs: append-only audit history.
-- service_role bypasses RLS: NEVER ship it in the PWA.
