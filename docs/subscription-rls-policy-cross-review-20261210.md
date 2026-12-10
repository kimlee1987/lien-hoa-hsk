# Subscription RLS policy cross-review — 2026-12-10

## Scope and evidence

Static cross-review only. Compared:
- PR #4 head `5c03f34554379ba7e7e49fcd72959217dbf3a321`: `supabase/migrations/202612010001_subscription_access_control.sql`
- PR #5 head `2e3fb6be3b9cf6d81a781c0878777175a55eda69`: `docs/staging-bootstrap/rls-policy-draft.sql`
- PR #5 review notes: `docs/staging-bootstrap/review-findings-20261201.md`

These are separate draft branches. This matrix records source-level correspondence only; it does not prove that either draft matches the current live database catalog.

## Exact public-policy replacement matrix

| Table | Existing public SELECT policy in PR #5 draft | PR #4 DROP matches exact name | Replacement |
|---|---|---:|---|
| vocabulary | `published vocabulary readable` | Yes | `subscriber vocabulary readable` |
| lessons | `published lessons readable` | Yes | `subscriber lessons readable` |
| units | `published units readable` | Yes | `subscriber units readable` |
| hsk_levels | `published levels readable` | Yes | `subscriber levels readable` |
| grammar_points | `published grammar readable` | Yes | `subscriber grammar readable` |
| lesson_activities | `published activities readable` | Yes | `subscriber activities readable` |
| curriculum_versions | `published curricula readable` | Yes | `subscriber curricula readable` |
| hanzi_character_catalog | `catalog readable` | Yes | `subscriber catalog readable` |
| hanzi_radicals | `radicals readable` | Yes | `subscriber radicals readable` |
| hanzi_vocabulary_character_map | `character map readable` | Yes | `subscriber character map readable` |

The PR #5 policy draft contains the listed public SELECT policy names for these ten tables. The PR #4 migration drops each exact name before creating its authenticated replacement. In that specific draft-to-draft comparison, no additional `TO anon` SELECT policy was found on these ten tables.

## Important PostgreSQL RLS semantics

- Permissive policies for the same command are OR-combined. Dropping one public policy is insufficient if another permissive anon policy remains.
- The PR #5 draft also contains authenticated CMS SELECT policies for curriculum, lessons, units, levels, activities, grammar and vocabulary. Those policies intentionally remain separate from the public policies and are role-filtered to admin/editor in the draft.
- Therefore, a successful static name match is not a substitute for inspecting every installed policy on the target database, including policies added outside this draft.
- The PR #4 migration is not safe to apply solely on the basis of this document. Reconcile against the exact Staging `pg_policies` inventory immediately before any approved migration.

## Additional observations

1. PR #4's middleware is a route-level UX/access gate; it cannot secure direct Supabase Data API requests by itself. Database grants and RLS remain the enforcement boundary.
2. PR #4's `private.has_active_subscription()` is SECURITY DEFINER with an empty search_path and explicitly revokes PUBLIC/anon execution, granting execution to authenticated. Ownership, schema USAGE, table privileges, and behavior under actual JWT roles still require validation.
3. The character-map replacement checks both an active subscription and existence of a published vocabulary row. This dependency should be covered by role-based tests.
4. The PR #5 draft review notes report 71 policies and previous transactional schema smoke testing, but the notes explicitly state that JWT/role behavior and cross-user isolation are still pending. Do not interpret schema creation success as RLS security proof.

## Required gates before merge or application

- Obtain a fresh, read-only Staging policy inventory and compare all SELECT policies on the ten tables; include policy roles, command, permissive/restrictive mode, USING expression, and grants.
- Confirm there are no other anon/PUBLIC SELECT paths through views, functions/RPCs, or grants that bypass the intended product boundary.
- Run approved synthetic-only JWT tests for anon, learner (active/expired), editor, admin and superadmin, including direct Data API access and cross-user isolation.
- Validate the function owner, SECURITY DEFINER execution context, private schema usage, table grants and function ACLs.
- Record test evidence, rollback/stop plan and reviewer approval before any durable Staging change.

## Execution status

- Static source comparison: completed for the two identified PR heads.
- PostgreSQL parser/runtime validation in this run: NOT RUN.
- Staging database inspection or query: NOT RUN.
- JWT/RLS/security tests: NOT RUN; remain SECURITY HOLD.
- Migration application, merge, deployment and Production access: NOT performed.
