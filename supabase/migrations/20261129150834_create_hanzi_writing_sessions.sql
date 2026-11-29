create table if not exists public.hanzi_writing_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  character text not null check (char_length(character) = 1),
  vocabulary_id uuid null references public.vocabulary(id) on delete set null,
  hsk_level integer null check (hsk_level is null or (hsk_level between 1 and 9)),
  practice_mode text not null default 'free' check (practice_mode in ('free','copy','memory','quiz')),
  mistakes integer not null default 0 check (mistakes >= 0),
  elapsed_seconds integer not null default 0 check (elapsed_seconds >= 0),
  completed boolean not null default true,
  created_at timestamptz not null default now()
);
create index if not exists hanzi_writing_sessions_user_created_idx on public.hanzi_writing_sessions(user_id, created_at desc);
create index if not exists hanzi_writing_sessions_character_idx on public.hanzi_writing_sessions(character);
alter table public.hanzi_writing_sessions enable row level security;
create policy "writing sessions select own" on public.hanzi_writing_sessions for select to authenticated using ((select auth.uid()) = user_id);
create policy "writing sessions insert own" on public.hanzi_writing_sessions for insert to authenticated with check ((select auth.uid()) = user_id);
grant select, insert on public.hanzi_writing_sessions to authenticated;