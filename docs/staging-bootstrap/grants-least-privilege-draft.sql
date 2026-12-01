-- DRAFT ONLY: least-privilege table grants for Staging bootstrap.
-- Review and test with the proposed RLS policies before execution.
-- Intended for an EMPTY Staging database only; do not run on Production.
begin;

-- Remove broad grants previously observed in Production from the Staging roles.
revoke all privileges on all tables in schema public from anon, authenticated;

-- Public catalog read. RLS must restrict publication state where applicable.
grant select on public.curriculum_versions, public.hsk_levels, public.units,
  public.lessons, public.lesson_activities, public.vocabulary, public.grammar_points,
  public.hanzi_character_catalog, public.hanzi_radicals, public.hanzi_vocabulary_character_map
to anon;

-- Authenticated users can read public catalog and CMS rows; policies define row access.
grant select on public.curriculum_versions, public.hsk_levels, public.units,
  public.lessons, public.lesson_activities, public.vocabulary, public.grammar_points,
  public.hanzi_character_catalog, public.hanzi_radicals, public.hanzi_vocabulary_character_map
to authenticated;

-- Own-row learner features: DML privileges are required, RLS limits rows to auth.uid().
grant select, insert, update on public.user_profiles, public.lesson_progress,
  public.vocabulary_review_state, public.exam_attempts to authenticated;
grant select, insert on public.hanzi_writing_sessions to authenticated;

-- CMS editor/admin operations; RLS policies restrict roles and publish state.
grant insert, update, delete on public.curriculum_versions, public.hsk_levels, public.units,
  public.lessons, public.lesson_activities, public.vocabulary, public.grammar_points,
  public.hanzi_character_catalog, public.hanzi_radicals, public.hanzi_vocabulary_character_map
to authenticated;

-- Roles and subscriptions: grants are table-level; RLS restricts privileged actions.
grant select, insert, delete on public.user_roles to authenticated;
grant select, insert, update on public.user_subscriptions to authenticated;
grant select on public.subscription_events to authenticated;

-- private.is_superadmin is required by RLS policies. Keep the schema/function narrowly exposed.
grant usage on schema private to authenticated;
revoke all on function private.is_superadmin() from public, anon;
grant execute on function private.is_superadmin() to authenticated;

-- Trigger functions are not exposed as client-callable RPCs.
revoke all on function private.audit_subscription_change() from public, anon, authenticated;
revoke all on function public.guard_vocabulary_publish() from public, anon, authenticated;

commit;

-- Important review items:
-- 1) Check whether any SECURITY DEFINER trigger function needs an owner/grant adjustment.
-- 2) Validate Supabase default grants, PUBLIC ACLs, schema USAGE, and RLS behavior on an empty disposable DB.
-- 3) Do not grant service_role or expose any service-role secret to the browser.
-- 4) No DELETE grant on learner progress, review state, writing sessions, exams, subscriptions, or audit events.
