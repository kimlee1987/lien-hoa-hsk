-- DRAFT ONLY — HSK 1.17.3
-- Intended target: Supabase STAGING only. Do not apply to Production.
-- Schema was reviewed against Staging on 2026-12-01.
-- This draft is not yet a Supabase migration (CLI unavailable in the workspace).
-- Before converting to a migration: generate via `supabase migration new`,
-- review role/policy names, then test on Staging.

create table if not exists public.quiz_attempts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  activity_id uuid not null references public.lesson_activities(id) on delete cascade,
  correct_answers integer not null check (correct_answers >= 0),
  total_questions integer not null check (total_questions > 0 and correct_answers <= total_questions),
  score_percent numeric(5,2) generated always as
    (round(correct_answers * 100.0 / total_questions, 2)) stored,
  answers jsonb not null default '[]'::jsonb check (jsonb_typeof(answers) = 'array'),
  started_at timestamptz not null default now(),
  submitted_at timestamptz not null default now(),
  constraint quiz_attempts_activity_lesson_fk
    foreign key (activity_id, lesson_id)
    references public.lesson_activities(id, lesson_id)
);

create index if not exists quiz_attempts_user_submitted_idx
  on public.quiz_attempts(user_id, submitted_at desc);
create index if not exists quiz_attempts_activity_idx
  on public.quiz_attempts(activity_id, submitted_at desc);

alter table public.quiz_attempts enable row level security;
create policy "quiz attempts select own"
  on public.quiz_attempts for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "quiz attempts insert own"
  on public.quiz_attempts for insert to authenticated
  with check ((select auth.uid()) = user_id);
create policy "quiz attempts staff read"
  on public.quiz_attempts for select to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid()) and ur.role in ('admin','editor')
  ));
grant select, insert on public.quiz_attempts to authenticated;

create table if not exists public.writing_submissions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  lesson_id uuid not null references public.lessons(id) on delete cascade,
  activity_id uuid not null references public.lesson_activities(id) on delete cascade,
  prompt text,
  content text not null check (length(trim(content)) > 0),
  status text not null default 'submitted'
    check (status in ('submitted','reviewed','returned')),
  feedback jsonb,
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  submitted_at timestamptz not null default now(),
  constraint writing_submissions_activity_lesson_fk
    foreign key (activity_id, lesson_id)
    references public.lesson_activities(id, lesson_id),
  constraint writing_submissions_review_state_check
    check (
      (status = 'submitted' and reviewed_by is null and reviewed_at is null)
      or (status in ('reviewed','returned') and reviewed_at is not null)
    )
);

create index if not exists writing_submissions_user_submitted_idx
  on public.writing_submissions(user_id, submitted_at desc);
create index if not exists writing_submissions_activity_idx
  on public.writing_submissions(activity_id, submitted_at desc);

alter table public.writing_submissions enable row level security;
create policy "writing submissions select own"
  on public.writing_submissions for select to authenticated
  using ((select auth.uid()) = user_id);
create policy "writing submissions insert own"
  on public.writing_submissions for insert to authenticated
  with check ((select auth.uid()) = user_id and status = 'submitted'
    and reviewed_by is null and reviewed_at is null and feedback is null);
create policy "writing submissions staff read"
  on public.writing_submissions for select to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid()) and ur.role in ('admin','editor')
  ));
create policy "writing submissions staff update"
  on public.writing_submissions for update to authenticated
  using (exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid()) and ur.role in ('admin','editor')
  ))
  with check (exists (
    select 1 from public.user_roles ur
    where ur.user_id = (select auth.uid()) and ur.role in ('admin','editor')
  ));
grant select, insert on public.writing_submissions to authenticated;
grant update (status, feedback, reviewed_by, reviewed_at) on public.writing_submissions to authenticated;

-- QA note: quiz scores are client-reported in the current app. These tables
-- provide attempt history and row ownership, not tamper-proof scoring.
-- Before launch, validate quiz answers server-side or via a trusted backend.
-- Also validate activity_type ('quiz' / 'writing') in trusted application code
-- or add a trigger before allowing submissions; FK only guarantees activity exists.
