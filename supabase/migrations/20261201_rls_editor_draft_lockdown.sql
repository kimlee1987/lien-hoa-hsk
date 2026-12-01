-- HSK 1.17.8: RLS hardening draft
-- Editors may update only rows that are Draft both before and after the update.
-- Admins retain update rights across statuses and publishing workflow.
-- Editor DELETE access to Hanzi reference data is removed; Admin-only DELETE.
-- REVIEW ONLY: do not apply to Production. Staging apply requires explicit approval.

begin;

-- CMS content: protect already-published rows from Editor updates.
drop policy if exists "cms vocabulary update" on public.vocabulary;
create policy "cms vocabulary update" on public.vocabulary
for update to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
)
with check (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
);

drop policy if exists "cms grammar update" on public.grammar_points;
create policy "cms grammar update" on public.grammar_points
for update to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
)
with check (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
);

drop policy if exists "cms levels update" on public.hsk_levels;
create policy "cms levels update" on public.hsk_levels
for update to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
)
with check (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
);

drop policy if exists "cms units update" on public.units;
create policy "cms units update" on public.units
for update to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
)
with check (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
);

drop policy if exists "cms lessons update" on public.lessons;
create policy "cms lessons update" on public.lessons
for update to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
)
with check (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
);

drop policy if exists "cms activities update" on public.lesson_activities;
create policy "cms activities update" on public.lesson_activities
for update to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
)
with check (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    is_published=false
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
);

-- curriculum_versions uses status rather than is_published.
drop policy if exists "cms content update" on public.curriculum_versions;
create policy "cms content update" on public.curriculum_versions
for update to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    status='draft'
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
)
with check (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (
    status='draft'
    and exists (select 1 from public.user_roles ur
                where ur.user_id=(select auth.uid()) and ur.role='editor')
  )
);

-- Remove Editor DELETE policies for Hanzi reference data; Admin-only deletion.
drop policy if exists "catalog delete editors" on public.hanzi_character_catalog;
create policy "catalog delete admin" on public.hanzi_character_catalog
for delete to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
);

drop policy if exists "radicals delete editors" on public.hanzi_radicals;
create policy "radicals delete admin" on public.hanzi_radicals
for delete to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
);

drop policy if exists "character map delete editors" on public.hanzi_vocabulary_character_map;
create policy "character map delete admin" on public.hanzi_vocabulary_character_map
for delete to authenticated
using (
  exists (select 1 from public.user_roles ur
          where ur.user_id=(select auth.uid()) and ur.role='admin')
);

commit;
