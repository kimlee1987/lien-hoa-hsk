-- HSK 1.17.10: consolidate overlapping SELECT policies.
-- Preserve anon access to Published curriculum/content; authenticated may read
-- Published rows plus Draft CMS rows for Admin/Editor.
-- Combine self-read + SuperAdmin-read policies on role/subscription tables.
-- Intended for Staging review/application only; Production is not targeted.

begin;

-- CMS tables: authenticated receives a single combined policy.
-- Public Published policy remains separate but is narrowed to anon.
drop policy if exists "cms content read" on public.curriculum_versions;
create policy "cms content read" on public.curriculum_versions
for select to authenticated
using (
  status='published'
  or exists (select 1 from public.user_roles ur
             where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
);
drop policy if exists "published curricula readable" on public.curriculum_versions;
create policy "published curricula readable" on public.curriculum_versions
for select to anon using (status='published');

drop policy if exists "cms vocabulary read" on public.vocabulary;
create policy "cms vocabulary read" on public.vocabulary
for select to authenticated
using (
  is_published=true
  or exists (select 1 from public.user_roles ur
             where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
);
drop policy if exists "published vocabulary readable" on public.vocabulary;
create policy "published vocabulary readable" on public.vocabulary
for select to anon using (is_published=true);

drop policy if exists "cms grammar read" on public.grammar_points;
create policy "cms grammar read" on public.grammar_points
for select to authenticated
using (
  is_published=true
  or exists (select 1 from public.user_roles ur
             where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
);
drop policy if exists "published grammar readable" on public.grammar_points;
create policy "published grammar readable" on public.grammar_points
for select to anon using (is_published=true);

drop policy if exists "cms levels read" on public.hsk_levels;
create policy "cms levels read" on public.hsk_levels
for select to authenticated
using (
  is_published=true
  or exists (select 1 from public.user_roles ur
             where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
);
drop policy if exists "published levels readable" on public.hsk_levels;
create policy "published levels readable" on public.hsk_levels
for select to anon using (is_published=true);

drop policy if exists "cms units read" on public.units;
create policy "cms units read" on public.units
for select to authenticated
using (
  is_published=true
  or exists (select 1 from public.user_roles ur
             where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
);
drop policy if exists "published units readable" on public.units;
create policy "published units readable" on public.units
for select to anon using (is_published=true);

drop policy if exists "cms lessons read" on public.lessons;
create policy "cms lessons read" on public.lessons
for select to authenticated
using (
  is_published=true
  or exists (select 1 from public.user_roles ur
             where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
);
drop policy if exists "published lessons readable" on public.lessons;
create policy "published lessons readable" on public.lessons
for select to anon using (is_published=true);

drop policy if exists "cms activities read" on public.lesson_activities;
create policy "cms activities read" on public.lesson_activities
for select to authenticated
using (
  is_published=true
  or exists (select 1 from public.user_roles ur
             where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
);
drop policy if exists "published activities readable" on public.lesson_activities;
create policy "published activities readable" on public.lesson_activities
for select to anon using (is_published=true);

-- Combine self-read and SuperAdmin read for three account data tables.
drop policy if exists "user roles self read" on public.user_roles;
drop policy if exists "user roles superadmin read all" on public.user_roles;
create policy "user roles read self or superadmin" on public.user_roles
for select to authenticated
using (user_id=(select auth.uid()) or private.is_superadmin());

drop policy if exists "subscription own read" on public.user_subscriptions;
drop policy if exists "subscription superadmin read" on public.user_subscriptions;
create policy "subscription read self or superadmin" on public.user_subscriptions
for select to authenticated
using (user_id=(select auth.uid()) or private.is_superadmin());

drop policy if exists "subscription events own read" on public.subscription_events;
drop policy if exists "subscription events superadmin read" on public.subscription_events;
create policy "subscription events read self or superadmin" on public.subscription_events
for select to authenticated
using (user_id=(select auth.uid()) or private.is_superadmin());

commit;
