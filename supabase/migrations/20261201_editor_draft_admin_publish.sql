-- Editor can create/edit Draft content only. Admin/SuperAdmin role is required for publishing.
-- Idempotent policy update matching the direct Supabase change performed 2026-12-01.

begin;

drop policy if exists "cms vocabulary insert" on public.vocabulary;
create policy "cms vocabulary insert" on public.vocabulary for insert to authenticated
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
  and (is_published=false or exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'))
);
drop policy if exists "cms vocabulary update" on public.vocabulary;
create policy "cms vocabulary update" on public.vocabulary for update to authenticated
using (exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor')))
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (is_published=false and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor'))
);

drop policy if exists "cms grammar insert" on public.grammar_points;
create policy "cms grammar insert" on public.grammar_points for insert to authenticated
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
  and (is_published=false or exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'))
);
drop policy if exists "cms grammar update" on public.grammar_points;
create policy "cms grammar update" on public.grammar_points for update to authenticated
using (exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor')))
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (is_published=false and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor'))
);

drop policy if exists "cms levels insert" on public.hsk_levels;
create policy "cms levels insert" on public.hsk_levels for insert to authenticated
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
  and (is_published=false or exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'))
);
drop policy if exists "cms levels update" on public.hsk_levels;
create policy "cms levels update" on public.hsk_levels for update to authenticated
using (exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor')))
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (is_published=false and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor'))
);

drop policy if exists "cms units insert" on public.units;
create policy "cms units insert" on public.units for insert to authenticated
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
  and (is_published=false or exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'))
);
drop policy if exists "cms units update" on public.units;
create policy "cms units update" on public.units for update to authenticated
using (exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor')))
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (is_published=false and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor'))
);

drop policy if exists "cms lessons insert" on public.lessons;
create policy "cms lessons insert" on public.lessons for insert to authenticated
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
  and (is_published=false or exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'))
);
drop policy if exists "cms lessons update" on public.lessons;
create policy "cms lessons update" on public.lessons for update to authenticated
using (exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor')))
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (is_published=false and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor'))
);

drop policy if exists "cms activities insert" on public.lesson_activities;
create policy "cms activities insert" on public.lesson_activities for insert to authenticated
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
  and (is_published=false or exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'))
);
drop policy if exists "cms activities update" on public.lesson_activities;
create policy "cms activities update" on public.lesson_activities for update to authenticated
using (exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor')))
with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (is_published=false and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor'))
);

commit;
