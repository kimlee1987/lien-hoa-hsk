# Staging Bootstrap Review Findings — 2026-12-01

## Status
Review-only notes on the bootstrap draft in PR #5. No SQL was executed on Production or Staging. Staging is still reported empty by the owner-run SQL check. This document is not a migration or executable SQL.

## Confirmed defects in the draft files
- `schema-ddl-draft.sql`: index statements were missing semicolons, and the two unique partial-index statements were stored with literal escaped newlines. These syntax defects have been corrected in the draft file on this branch.
- `functions-triggers-draft.sql`: both CREATE TRIGGER statements lacked terminating semicolons. Corrected earlier. A further critical defect was found during follow-up inspection: the subscription audit function had a second, duplicated function body (including full-row JSON) appended after its first body, making the SQL malformed and reintroducing the privacy risk. The draft has now been replaced with one coherent INSERT/UPDATE-only privacy-minimized function body; still unvalidated.
- Draft remains unvalidated by PostgreSQL parser/runner. Do not execute yet.

## Application access review (source inspected)
The app uses only the public anon key through browser/server Supabase clients. There is no service-role client in the inspected client/server helpers.
Observed operations:
- Public catalog: SELECT published curriculum_versions, hsk_levels, units, lessons, lesson_activities, vocabulary, grammar_points; public read of hanzi_character_catalog and hanzi_radicals. Published-only filters are in the UI and must be enforced by RLS, not trusted as security.
- Authenticated learner: SELECT/UPSERT user_profiles own row; SELECT/INSERT/UPDATE own lesson_progress; SELECT/INSERT/UPDATE own vocabulary_review_state; SELECT/INSERT/UPDATE own exam_attempts; INSERT/SELECT own hanzi_writing_sessions; SELECT own user_subscriptions and subscription_events.
- CMS: SELECT/INSERT/UPDATE vocabulary and grammar_points; SELECT and UPDATE lessons; role lookup SELECT user_roles for current user. Admin course code currently only updates lessons. CMS writes are role/publish constrained by RLS.
- Superadmin operations in this inspected UI are mostly placeholders; role provisioning should be privileged and must not be self-service.

## Least-privilege grant plan (proposed; not finalized)
- anon: SELECT only on public catalog tables (curriculum_versions, hsk_levels, units, lessons, lesson_activities, vocabulary, grammar_points, hanzi_character_catalog, hanzi_radicals, and character-map only if the public map RLS is retained). RLS must filter publication state and dependencies. No DML.
- authenticated: SELECT on public catalog and own-row tables; narrowly scoped INSERT/UPDATE on learner-owned tables (user_profiles, lesson_progress, vocabulary_review_state, exam_attempts, hanzi_writing_sessions); role-appropriate DML for CMS tables only after policy review; SELECT on user_roles with own-role RLS; SELECT on subscription tables with own/superadmin RLS; UPDATE user_subscriptions only for authorized superadmin activation/renewal path. Avoid broad DELETE grants unless app features and policy tests require them.
- service_role: no application-side usage found in inspected client/server helpers; do not expose or configure it in browser. Keep Supabase's server-side service-role use out of this baseline unless a separately reviewed server function needs it.
- private schema: grant authenticated USAGE only if required by policy/function evaluation; function EXECUTE on private.is_superadmin only to authenticated where needed; keep audit trigger function inaccessible to client roles. Validate function grants and search_path before bootstrap.

## Production catalog observations (read-only)
- Confirmed installed extensions include `pgcrypto` (1.3) and `uuid-ossp` (1.1); the schema uses `gen_random_uuid()`.

## Production function privilege observations (read-only)
- private.audit_subscription_change: SECURITY DEFINER, search_path pg_catalog,public; ACL only postgres execute.
- private.is_superadmin: SECURITY DEFINER, empty search_path; authenticated has EXECUTE.
- public.guard_vocabulary_publish: SECURITY INVOKER; EXECUTE granted to PUBLIC, anon, authenticated, service_role in current Production catalog.
- Production schema ACLs, extensions, Auth/Storage dependencies, and full function body review remain outstanding.

## Privacy/security blockers
- Subscription audit currently serializes entire OLD/NEW subscription rows into details JSON. This can include provider_reference and other fields. For Staging, prefer a minimized audit payload (plan/status/dates/actor only; never provider credentials or payment tokens), after product requirements review.
- Do not blindly copy Production broad table CRUD grants. RLS does not substitute for a least-privilege table grant matrix.
- Policies need syntax/semantic validation and negative tests for anonymous, learner, editor, admin and superadmin.
- Existing role bootstrap/admin provisioning must not allow a user to promote themselves.

## Next safe sequence
1. Validate corrected SQL with a PostgreSQL parser or disposable local Supabase/Postgres environment; do not use Production.
2. Review policy definitions and required grants/schema ACLs, including SECURITY DEFINER/search_path and function execution.
3. Add reviewed least-privilege grants and privacy-minimized audit function draft.
4. Produce one ordered Staging-only bootstrap script and verification queries.
5. Owner executes in Staging SQL Editor because connector access to the Staging project is denied; then verify catalog metadata.
6. Only after Staging validation, configure Preview environment to Staging and run integration/security tests.

## Validation environment check
- No `psql`, `pg_format`, Docker, or Python `pglast` parser is available in the current execution environment. Node is available, but no PostgreSQL parser package was preinstalled. Therefore PostgreSQL syntax validation is NOT PASS; the DDL and policies remain unvalidated.
- Read-only verification script added at `docs/staging-bootstrap/verify-staging-metadata.sql`. It checks table/RLS metadata, policies, function security settings, required extensions and grants after bootstrap; it does not inspect learner rows.
- Do not execute bootstrap until a parser or disposable PostgreSQL/Supabase environment validates all SQL. The Staging connector access-denial prevents direct validation here.

## RLS manual review — identified policy design questions
- The export contains 71 policies across all 18 tables (confirmed by counting CREATE POLICY statements).
- CMS policies generally restrict publishing to admin, but `curriculum_versions` insert/update policies allow both admin and editor and do not constrain `status`. This may allow an Editor to set a curriculum version to `published`. The draft must be adjusted or explicitly approved before staging bootstrap.
- `user_roles` policies: authenticated users can read their own roles; superadmins can read all, insert roles, and delete non-superadmin roles but cannot delete their own role through that policy. This still needs negative tests and a trusted bootstrap path for the first superadmin (never allow self-escalation).
- `hanzi_character_catalog`, `hanzi_radicals`, and character-map editing allow editor/admin changes; review whether editors should be able to delete and whether catalog metadata needs draft/review/publish states before productionizing.
- These are manual review findings only; policies have not been run or tested against a disposable database.

## Proposed Staging-only policy correction made in draft
- The `curriculum_versions` INSERT and UPDATE policies in `rls-policy-draft.sql` are now tightened: Editor may write only rows whose status is `draft`; Admin may publish. This is a proposed Staging baseline and intentionally differs from the extracted Production policy behavior. It has not been SQL-parser validated or tested.

## Grants draft added
- `grants-least-privilege-draft.sql` revokes broad table grants from `anon`/`authenticated` in Staging, then proposes public catalog SELECT, own-row learner DML, CMS DML constrained by RLS, and privileged role/subscription access constrained by policies.
- This is an unexecuted proposal. Review schema USAGE, function ACLs, trigger execution, default privileges, and any PUBLIC grants on a disposable database before applying. No service-role grants are included.

## Audit privacy improvement in Staging draft
- The trigger function draft now records only subscription plan/status/start/end dates in OLD/NEW details and omits provider_reference and full-row JSON. This is a proposed Staging-only minimization and has not been tested; trigger function SQL and owner privileges still require validation.


## PostgreSQL 17 transaction smoke test — 2026-12-01

- Connected to the actual `Lien Hoa HSK Staging` project (ref `nacgwurchpnqdjrnmbaj`).
- Executed the combined bootstrap SQL (schema DDL, functions/triggers, RLS policies, least-privilege grants) inside a single transaction and explicitly rolled it back. No lasting database changes were intended or retained.
- First attempt failed with PostgreSQL error `42830`: a foreign key was added before the referenced `lessons` table's primary key. This was a dependency-order issue, not a production change.
- Corrected DDL constraint ordering: primary/unique constraints first, then CHECK constraints, then foreign keys; also cleaned duplicate terminators.
- Second transaction smoke test completed without SQL errors and returned empty query results (normal for DDL); transaction rollback retained the empty Staging state.
- This validates SQL parse/execution and dependencies within the tested transaction, not application-level RLS behavior. Authenticated role simulation, cross-user negative tests, and preview integration remain pending.


## Transactional structure validation — 2026-12-01 (connector)

Combined bootstrap bundle was executed on the real Staging database inside a transaction and rolled back. A follow-up structure query within the same transaction reported:
- 18 tables created in the transaction
- RLS enabled on all 18
- 71 policies created
- 0 anon privileges on learner/private table set
- 1 role-insert policy (restricted to private.is_superadmin)

The transaction was rolled back. A separate metadata check confirmed Staging remains empty (0 public tables, 0 policies, no private schema/functions/triggers). This is a SQL/structure smoke test only. It does NOT prove real role/JWT behavior, cross-user isolation, Editor publish restrictions, or Auth/Preview integration; those tests remain blockers before durable bootstrap.


## Durable Staging bootstrap — 2026-12-01

After the combined transaction/rollback smoke test, the reviewed bootstrap SQL was applied as a Supabase migration to **Staging only**:
- Migration `staging_bootstrap_schema_audit_20261201` applied successfully.
- Metadata confirms 18 public tables, RLS on all 18, 71 policies, 3 functions, and 2 triggers.
- No anon INSERT/UPDATE/DELETE grants on the learner/private table set.
- Auth users = 0; Storage objects = 0; no content seed/data copied.
- Migration recorded in Staging migration history.

Security linter initially reported mutable search_path for `public.guard_vocabulary_publish`. Draft and Staging function were updated to set empty search_path, and security issue check rerun returned no findings. No Production changes were made.

Remaining validation: real JWT/role RLS tests (learner/editor/admin/superadmin), cross-user isolation, Editor publish restrictions, Auth signup/login and app Preview integration. Staging schema bootstrap is complete; these tests are still gates before Preview configuration.


## Vercel Preview isolation — 2026-12-01

- Created branch-scoped Preview env overrides for branch staging-schema-audit-20261201: NEXT_PUBLIC_SUPABASE_URL points to Staging and NEXT_PUBLIC_SUPABASE_ANON_KEY is the Staging publishable/anon key. Verified metadata without decrypting values.
- Existing Production and general Preview variables were not changed.
- Deployment attempt was blocked by Vercel Free daily deployment API quota: over 100 deployments, retry after 24 hours. No plan upgrade or quota settings were changed. Current Preview build has not yet consumed the branch-scoped env values; redeploy is pending quota reset.
