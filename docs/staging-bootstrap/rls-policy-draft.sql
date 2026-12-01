-- DRAFT ONLY: Production RLS policy export, 2026-12-01, with proposed Staging-only Editor publishing restriction.
-- NOTE: curriculum_versions Editor policy intentionally tightened here: Editor may insert/update draft status only; Admin may publish.
-- Review role grants and security semantics before use. Not yet tested on Staging.
begin;

alter table public.curriculum_versions enable row level security;
alter table public.exam_attempts enable row level security;
alter table public.grammar_points enable row level security;
alter table public.hanzi_character_catalog enable row level security;
alter table public.hanzi_radicals enable row level security;
alter table public.hanzi_vocabulary_character_map enable row level security;
alter table public.hanzi_writing_sessions enable row level security;
alter table public.hsk_levels enable row level security;
alter table public.lesson_activities enable row level security;
alter table public.lesson_progress enable row level security;
alter table public.lessons enable row level security;
alter table public.subscription_events enable row level security;
alter table public.units enable row level security;
alter table public.user_profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.user_subscriptions enable row level security;
alter table public.vocabulary enable row level security;
alter table public.vocabulary_review_state enable row level security;

create policy "cms content delete admin" on public.curriculum_versions for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))));
create policy "cms content insert" on public.curriculum_versions for insert to authenticated with check (
  exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor'))
  and (status='draft' or exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin'))
);
create policy "cms content read" on public.curriculum_versions for select to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "cms content update" on public.curriculum_versions for update to authenticated
using (exists (select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role in ('admin','editor')))
with check (
  exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='admin')
  or (status='draft' and exists(select 1 from public.user_roles ur where ur.user_id=(select auth.uid()) and ur.role='editor'))
);
create policy "published curricula readable" on public.curriculum_versions for select to anon, authenticated using ((status = 'published'::text));
create policy "exam insert own" on public.exam_attempts for insert to authenticated with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "exam own rows" on public.exam_attempts for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "exam update own" on public.exam_attempts for update to authenticated using ((( SELECT auth.uid() AS uid) = user_id)) with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "cms grammar delete admin" on public.grammar_points for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))));
create policy "cms grammar insert" on public.grammar_points for insert to authenticated with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))) AND ((is_published = false) OR (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))))));
create policy "cms grammar read" on public.grammar_points for select to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "cms grammar update" on public.grammar_points for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))) OR ((is_published = false) AND (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'editor'::text)))))));
create policy "published grammar readable" on public.grammar_points for select to anon, authenticated using ((is_published = true));
create policy "catalog delete editors" on public.hanzi_character_catalog for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "catalog insert editors" on public.hanzi_character_catalog for insert to authenticated with check ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "catalog readable" on public.hanzi_character_catalog for select to anon, authenticated using (true);
create policy "catalog update editors" on public.hanzi_character_catalog for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "radicals delete editors" on public.hanzi_radicals for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "radicals insert editors" on public.hanzi_radicals for insert to authenticated with check ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "radicals readable" on public.hanzi_radicals for select to anon, authenticated using (true);
create policy "radicals update editors" on public.hanzi_radicals for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "character map delete editors" on public.hanzi_vocabulary_character_map for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "character map insert editors" on public.hanzi_vocabulary_character_map for insert to authenticated with check ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "character map readable" on public.hanzi_vocabulary_character_map for select to anon, authenticated using ((EXISTS ( SELECT 1
   FROM vocabulary v
  WHERE ((v.id = hanzi_vocabulary_character_map.vocabulary_id) AND (v.is_published = true)))));
create policy "character map update editors" on public.hanzi_vocabulary_character_map for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "writing sessions insert own" on public.hanzi_writing_sessions for insert to authenticated with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "writing sessions select own" on public.hanzi_writing_sessions for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "cms levels delete admin" on public.hsk_levels for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))));
create policy "cms levels insert" on public.hsk_levels for insert to authenticated with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))) AND ((is_published = false) OR (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))))));
create policy "cms levels read" on public.hsk_levels for select to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "cms levels update" on public.hsk_levels for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))) OR ((is_published = false) AND (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'editor'::text)))))));
create policy "published levels readable" on public.hsk_levels for select to anon, authenticated using ((is_published = true));
create policy "cms activities delete admin" on public.lesson_activities for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))));
create policy "cms activities insert" on public.lesson_activities for insert to authenticated with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))) AND ((is_published = false) OR (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))))));
create policy "cms activities read" on public.lesson_activities for select to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "cms activities update" on public.lesson_activities for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))) OR ((is_published = false) AND (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'editor'::text)))))));
create policy "published activities readable" on public.lesson_activities for select to anon, authenticated using ((is_published = true));
create policy "progress insert own" on public.lesson_progress for insert to authenticated with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "progress own rows" on public.lesson_progress for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "progress update own" on public.lesson_progress for update to authenticated using ((( SELECT auth.uid() AS uid) = user_id)) with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "cms lessons delete admin" on public.lessons for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))));
create policy "cms lessons insert" on public.lessons for insert to authenticated with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))) AND ((is_published = false) OR (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))))));
create policy "cms lessons read" on public.lessons for select to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "cms lessons update" on public.lessons for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))) OR ((is_published = false) AND (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'editor'::text)))))));
create policy "published lessons readable" on public.lessons for select to anon, authenticated using ((is_published = true));
create policy "subscription events own read" on public.subscription_events for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "subscription events superadmin read" on public.subscription_events for select to authenticated using (private.is_superadmin());
create policy "cms units delete admin" on public.units for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))));
create policy "cms units insert" on public.units for insert to authenticated with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))) AND ((is_published = false) OR (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))))));
create policy "cms units read" on public.units for select to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "cms units update" on public.units for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))) OR ((is_published = false) AND (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'editor'::text)))))));
create policy "published units readable" on public.units for select to anon, authenticated using ((is_published = true));
create policy "profile self insert" on public.user_profiles for insert to authenticated with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "profile self read" on public.user_profiles for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "profile self update" on public.user_profiles for update to authenticated using ((( SELECT auth.uid() AS uid) = user_id)) with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "user roles self read" on public.user_roles for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "user roles superadmin delete non superadmin" on public.user_roles for delete to authenticated using ((private.is_superadmin() AND (role <> 'superadmin'::text) AND (user_id <> ( SELECT auth.uid() AS uid))));
create policy "user roles superadmin insert" on public.user_roles for insert to authenticated with check (private.is_superadmin());
create policy "user roles superadmin read all" on public.user_roles for select to authenticated using (private.is_superadmin());
create policy "subscription own read" on public.user_subscriptions for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "subscription superadmin insert" on public.user_subscriptions for insert to authenticated with check (private.is_superadmin());
create policy "subscription superadmin read" on public.user_subscriptions for select to authenticated using (private.is_superadmin());
create policy "subscription superadmin update" on public.user_subscriptions for update to authenticated using (private.is_superadmin()) with check (private.is_superadmin());
create policy "cms vocabulary delete admin" on public.vocabulary for delete to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))));
create policy "cms vocabulary insert" on public.vocabulary for insert to authenticated with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))) AND ((is_published = false) OR (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))))));
create policy "cms vocabulary read" on public.vocabulary for select to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text]))))));
create policy "cms vocabulary update" on public.vocabulary for update to authenticated using ((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = ANY (ARRAY['admin'::text, 'editor'::text])))))) with check (((EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'admin'::text)))) OR ((is_published = false) AND (EXISTS ( SELECT 1
   FROM user_roles ur
  WHERE ((ur.user_id = ( SELECT auth.uid() AS uid)) AND (ur.role = 'editor'::text)))))));
create policy "published vocabulary readable" on public.vocabulary for select to anon, authenticated using ((is_published = true));
create policy "review insert own" on public.vocabulary_review_state for insert to authenticated with check ((( SELECT auth.uid() AS uid) = user_id));
create policy "review own rows" on public.vocabulary_review_state for select to authenticated using ((( SELECT auth.uid() AS uid) = user_id));
create policy "review update own" on public.vocabulary_review_state for update to authenticated using ((( SELECT auth.uid() AS uid) = user_id)) with check ((( SELECT auth.uid() AS uid) = user_id));

commit;
-- Do not apply until reviewed; policies depend on functions/schema and grants.