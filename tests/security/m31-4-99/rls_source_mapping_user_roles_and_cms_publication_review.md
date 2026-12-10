# M31.4.99 — RLS Source Mapping: user_roles & CMS Publication

**Status:** PARTIAL PASS — two repository SQL artifacts and three application pages reviewed; observations are source-only. No deployed-state equivalence or authorization outcome is claimed.
**Repository:** kimlee1987/lien-hoa-hsk
**Branch:** test/m31-4-4-rls-isolated
**Prior milestone:** M31.4.98
**Scope:** Read-only GitHub source/document review. No database/environment access, SQL execution, migration, writes, identities/PII inspection, secrets, remediation, deployment, merge, publishing, or Production access.

## 1. Source artifacts and provenance

| Artifact | Repository path | Git blob SHA | What it is | Deployment mapping |
|---|---|---|---|---|
| Editor draft lockdown | supabase/migrations/20261201_rls_editor_draft_lockdown.sql | 15459e640114c81c9dcf6137d9299662e94ecc2c | SQL artifact labeled HSK 1.17.8; transaction and policy DDL | NOT ESTABLISHED |
| SELECT consolidation | supabase/migrations/20261201_rls_select_policy_consolidation.sql | c44443d505ed02730c0039105cf2735a3306edce | SQL artifact labeled HSK 1.17.10; transaction and policy DDL | NOT ESTABLISHED |
| HSK 1.17.3 draft | docs/migrations/drafts/hsk-1.17.3-quiz-attempts-writing-submissions-staging-draft.sql | 4150942eea9ca3adadbee4cd4616721e7ef477af | Explicit DRAFT ONLY artifact; says not yet a Supabase migration | NOT APPLICABLE / NOT ESTABLISHED |

Blob SHAs are Git object identifiers, not SHA-256 hashes of original SQL bytes and not deployment proofs. The HSK 1.17.3 file explicitly says it is a draft, not a Supabase migration. The two files under supabase/migrations are repository artifacts only; their presence does not prove they were applied or correspond to any migration history identifier.

## 2. Editor draft-lockdown policy semantics (source inspection)

The HSK 1.17.8 artifact drops/recreates UPDATE policies for:
- vocabulary
- grammar_points
- hsk_levels
- units
- lessons
- lesson_activities
- curriculum_versions (uses status='draft' rather than is_published=false)

For each listed CMS table, the recreated policy allows an admin role branch, or an editor branch conditioned on the row being draft in both USING and WITH CHECK. At source level this is intended to prevent an Editor from updating an already-published row or changing a Draft row to Published through that UPDATE policy. It does not establish behavior of other policies, grants, triggers, RPCs, service-role paths, or deployed policy composition.

The same artifact replaces DELETE policies for hanzi_character_catalog, hanzi_radicals, and hanzi_vocabulary_character_map with policies checking user_roles.role='admin'.

**Role distinction requiring review:** These predicates explicitly test role='admin'; they do not directly include role='superadmin'. Whether SuperAdmin is also represented by an Admin role row, or authorized through another applicable policy/function, is not established. Do not infer equivalence between role labels.

## 3. SELECT consolidation semantics (source inspection)

The HSK 1.17.10 artifact:
- Creates authenticated CMS SELECT policies for Published rows or users with admin/editor roles across curriculum versions, vocabulary, grammar, levels, units, lessons and lesson activities.
- Creates separate anon SELECT policies restricted to Published rows for those same content areas.
- Replaces separate self-read/SuperAdmin-read policies on user_roles, user_subscriptions, and subscription_events with combined policies using user_id=auth.uid() OR private.is_superadmin().

These are definitions in a repository SQL file only. Function existence, ownership, SECURITY DEFINER/search_path, grants, RLS enablement/force state, permissive-policy OR composition, table grants, and actual deployed behavior were not checked.

## 4. Application call-site cross-reference

| Source file | Observed application surface | Source-level concern |
|---|---|---|
| app/superadmin/users/page.tsx | Browser client; role management UI with role choices including admin/editor/teacher/superadmin | UI role guard and browser-side mutation do not prove server/database authorization. Correlate INSERT/UPDATE/DELETE policies and grants. |
| app/admin/content/page.tsx | Browser client; vocabulary and grammar CMS | Map INSERT/UPDATE/publish paths to every applicable RLS policy and table grant. |
| app/admin/courses/page.tsx | Browser client; levels, units and lessons CMS | Map lifecycle actions to policies and ensure no alternate RPC/trigger path bypasses assumptions. |

This review does not assert an exploit or prove an authorization bypass. It records missing evidence and source relationships only.

## 5. Authorization matrix — evidence status

| Actor / operation | Intended source rule observed | Evidence status |
|---|---|---|
| Editor UPDATE Draft CMS row | Draft predicate in USING and WITH CHECK | Defined in candidate SQL; not executed |
| Editor UPDATE Published CMS row | Draft predicate should not match | Defined in candidate SQL; not executed |
| Editor publish by UPDATE | WITH CHECK requires Draft | Defined in candidate SQL; other paths unknown |
| Admin UPDATE CMS row | role='admin' branch | Defined in candidate SQL; not executed |
| SuperAdmin UPDATE CMS row | No direct role='superadmin' predicate in reviewed update policies | UNKNOWN; role mapping/function path unresolved |
| Editor DELETE Hanzi reference data | Recreated DELETE policies check admin only | Defined in candidate SQL; not executed |
| SuperAdmin read user_roles | private.is_superadmin() in SELECT policy | Defined in candidate SQL; function/grants/deployment unverified |
| SuperAdmin mutate user_roles | Not established by reviewed SELECT policy | UNKNOWN; separate write policy/grant required |

## 6. Required repository-only follow-up evidence

1. Locate migrations that create/alter user_roles, constraints, role enum/check constraints, and write policies; preserve exact path, branch, commit and blob SHA.
2. Locate definition and grants for private.is_superadmin(); review owner, SECURITY DEFINER, fixed search_path, execute grants, and role source without executing it.
3. Inventory every policy and grant on user_roles for INSERT, UPDATE and DELETE; include permissive/restrictive semantics and policy roles.
4. Inventory every policy and grant on each CMS table for INSERT, UPDATE, DELETE and SELECT; include older policy names that may coexist.
5. Trace all UI actions and RPC/server paths for role assignment and publishing; distinguish browser UI checks from database/server enforcement.
6. Obtain trusted migration-runner/source mapping before describing any candidate as deployed.

## 7. Risk register update

| ID | Risk | Status |
|---|---|---|
| RLS-ROLE-01 | Admin and SuperAdmin role predicates may not be equivalent | OPEN / NEEDS MAPPING |
| RLS-ROLE-02 | SuperAdmin role mutation authorization not established by reviewed SELECT policy | OPEN / UNKNOWN |
| RLS-CMS-01 | CMS publication protection depends on complete policy/grant composition | OPEN / SOURCE CANDIDATE ONLY |
| RLS-PROV-01 | Candidate SQL files not mapped to deployed migration IDs | OPEN / UNMAPPED |
| RLS-FUNC-01 | private.is_superadmin() definition and execute grants not reviewed in this milestone | OPEN |
| RLS-APP-01 | UI/browser mutations are not proof of backend authorization | OPEN / NEEDS TRACEABILITY |

## 8. Hard boundaries and decision

- Production ref kpqvmfmcbhqdkhukknfk is excluded.
- Staging ref nacgwurchpnqdjrnmbaj was not accessed or reconfirmed.
- No identities/PII were inspected.
- No SQL was executed; no migrations, database writes, Auth/account changes, provisioning, secrets, remediation, deployment, merge, or publishing occurred.
- No active security tests were run.

**Security Gate: NO-GO / SECURITY HOLD.** Reviewed SQL is repository source, not live database evidence. No policy is marked operationally verified.

## 9. Milestone result and next step

**PARTIAL PASS — repository source mapping and semantic review documented; deployed RLS, role mapping, function safety and policy composition remain unverified.**

Next milestone: **M31.4.100 — user_roles Policy/Grant & private.is_superadmin() Source Traceability**. Continue repository-only review of migration definitions, policy inventory, function definition and grants; preserve unknowns where exact sources cannot be established.
