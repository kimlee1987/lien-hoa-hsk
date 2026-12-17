# M31.4.106 — Role Schema / Constraint / Index Provenance & Privileged Mutation Route Inventory

**Status:** PARTIAL PASS — branch-pinned repository-only static inventory. No runtime/database access or tests.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed head:** `cbc082f068bebd73ac2bb223d7bfd24a3bd6277a`
**Prior milestone:** M31.4.105
**Scope:** Recursive Git tree and all SQL files under `supabase/migrations/` plus `docs/migrations/`; targeted role-management UI and route-name inventory.

## 1. Branch and tree provenance

The branch ref resolved to commit `cbc082f068bebd73ac2bb223d7bfd24a3bd6277a`. Its recursive Git tree contained 376 entries and `truncated=false`.

The branch comparison against `main` reported 216 commits ahead and 13 behind, status `diverged`. No merge, rebase or reset was performed.

The recursive tree did not contain this milestone path before creation:
`tests/security/m31-4-106/role_schema_constraint_index_and_privileged_mutation_route_inventory.md`.

## 2. SQL inventory result

Fourteen SQL files were identified under the two scoped directories: thirteen under `supabase/migrations/` and one draft under `docs/migrations/drafts/`. All fourteen were fetched using the explicit security-branch ref and their blob SHAs recorded.

| Path | Blob SHA | `user_roles` mention | `is_superadmin` mention | Role-table DDL found |
|---|---|---:|---:|---:|
| `docs/migrations/drafts/hsk-1.17.3-quiz-attempts-writing-submissions-staging-draft.sql` | `4150942eea9ca3adadbee4cd4616721e7ef477af` | Yes | No | No |
| `supabase/migrations/20261129150834_create_hanzi_writing_sessions.sql` | `f275c6b0bd0a5d6ca59aedc47342d45eb71827b2` | No | No | No |
| `supabase/migrations/20261129151051_create_hanzi_catalog_and_radicals.sql` | `f697c1db29e4f3b8ff84fd2df3a6eeead261da2f` | No | No | No |
| `supabase/migrations/20261129151141_seed_hanzi_catalog_examples.sql` | `d8e05d27b84222adcc6a1d1530c75b7075ce2656` | No | No | No |
| `supabase/migrations/20261129151251_refine_hanzi_catalog_rls_and_indexes.sql` | `b249b032086bf0d1177ebb2f90513609e681e061` | Yes | No | No |
| `supabase/migrations/20261129162000_seed_hsk1_starter_batch.sql` | `30d5be508daeede3b7fe2f59842f8ef4b8c67058` | No | No | No |
| `supabase/migrations/20261129163000_expand_hsk1_vocabulary_batch.sql` | `90ac73816146c6a26a3e46ba604de8896d1c2080` | No | No | No |
| `supabase/migrations/20261129164000_hsk1_complete_150_curated.sql` | `43c6dc2cbea809677f1510e4d95383827b53799c` | No | No | No |
| `supabase/migrations/20261129_add_missing_fk_indexes.sql` | `31ef393a06c12c03f1c2c12209560ae287fb1e4b` | No | No | No |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | No | No | No |
| `supabase/migrations/20261129_seed_initial_hsk_levels.sql` | `8a506ae8410b037f33b2c506b7bee6519e3095f4` | No | No | No |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | Yes | No | No |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | Yes | No | No |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | Yes | Yes | No |

**Finding:** No `CREATE TABLE public.user_roles` or equivalent table-definition statement was found in the fourteen SQL files fetched. This is a bounded negative finding for those exact paths, not proof that the table DDL does not exist elsewhere or that the deployed table lacks constraints.

The only located explicit role CHECK constraint and helper/function definition remain in `docs/superadmin-role-rls.sql` (blob `c80c358768e7b5a0ee913cfb817f627620b0d9a9`), which is a documentation SQL artifact rather than a numbered file in `supabase/migrations/`. Its header claims remote application through two migration names, but this inventory does not establish those migration artifacts or deployment history.

## 3. Constraint, index and ownership evidence

| Evidence item | Repository result | Status |
|---|---|---|
| Authoritative `user_roles` table DDL | Not found in the 13 numbered migrations or one scoped draft | UNKNOWN |
| Role CHECK constraint | Present in `docs/superadmin-role-rls.sql` | Documentation artifact only |
| Unique key backing `(user_id, role)` upsert conflict target | Not established by the reviewed SQL set | UNKNOWN |
| Foreign key from `user_roles.user_id` | Not established by the reviewed SQL set | UNKNOWN |
| Index definitions specifically for `user_roles` | Not established by the reviewed SQL set | UNKNOWN |
| Table owner / RLS enabled / FORCE RLS | Not established by repository source reviewed | UNKNOWN |
| Function owner / deployed grants | Not established | UNKNOWN |

Do not infer that the application upsert's `onConflict: "user_id,role"` proves a corresponding unique constraint exists. That must be traced to authoritative schema source or separately authorized environment evidence.

## 4. Privileged mutation route inventory

The recursive tree identified `app/auth/callback/route.ts` as a Next.js route handler. No route handler with an obvious role-management name was identified by path. The reviewed `app/superadmin/users/page.tsx` performs direct browser-client `user_roles.upsert` and DELETE operations.

This path-based check is not a complete semantic inventory of all server actions, RPCs, indirect helpers, generated clients, or routes whose filenames do not mention roles. No claim is made that no other privileged mutation path exists.

Role-management UI source previously reviewed:
- `app/superadmin/users/page.tsx`, blob `4cf5689a186bc3712dd73b48894077f05dbde1cf`.
- `docs/superadmin-role-rls.sql`, blob `c80c358768e7b5a0ee913cfb817f627620b0d9a9`.

The UI's browser confirmation is not independent approval. The UI submits role mutations through the browser client; effective protection depends on the complete deployed grants and RLS policy set, which remains unverified.

## 5. Risk and evidence-gap register

1. **P0 — Authoritative role schema absent from scoped migration set:** obtain the original schema/migration source and provenance; do not reconstruct or apply DDL based on assumptions.
2. **P0 — Upsert uniqueness and FK assumptions unproven:** identify authoritative constraint/index definitions before treating UI upsert behavior as schema-backed.
3. **P0 — Privileged mutation enforcement unresolved:** establish complete policy and grant composition from repository provenance before any runtime verification.
4. **P1 — Mutation route inventory bounded:** expand static tracing across server actions, RPC calls and shared data-access helpers in a separate source-only review.
5. **P1 — Auditability unresolved:** no authoritative role-change audit event design/evidence established in the reviewed scope.
6. **P1 — Migration provenance unresolved:** correlate the two migration names claimed in `docs/superadmin-role-rls.sql` with actual branch artifacts and approved change records.

## 6. Required evidence before remediation or acceptance

- Authoritative `user_roles` DDL including constraints, indexes, owner and RLS settings.
- Complete policy inventory for every command and applicable database role, including permissive/restrictive mode, `USING`, and `WITH CHECK`.
- Complete grants/revokes and helper-function ownership/security attributes.
- Full static inventory of server routes, server actions, RPCs and indirect role mutation helpers.
- Owner-approved role lifecycle and independent approval/audit requirements.
- Migration provenance linking reviewed source to a specifically identified environment.
- Separate scoped authorization before any Staging read or test. Staging ref `nacgwurchpnqdjrnmbaj` must be reconfirmed, synthetic-only assurance established, and testcase scope, window, operator, reviewer and explicit permission recorded. No such authorization is inferred here.

## 7. Security boundaries and gate

- Production ref `kpqvmfmcbhqdkhukknfk` was not accessed.
- Staging ref `nacgwurchpnqdjrnmbaj` was not accessed.
- No identities or PII were inspected.
- No SQL was executed; no migration, database write, Auth/account change, provisioning, secrets retrieval, deployment, merge, active security test, or remediation/configuration change occurred.

**Security gate: NO-GO / SECURITY HOLD.** Repository source inventory does not establish deployed schema, effective privileges, runtime authorization, or security acceptance.

## 8. Next milestone

**M31.4.107 — Full Static Role-Mutation Dataflow & Auditability Inventory**

Continue repository-only tracing from the role UI through browser/server factories, RPCs, route handlers, server actions and shared data-access modules. Record source paths and blob SHAs, distinguish direct and indirect mutation paths, and identify whether an auditable actor/approver/reason record is represented in source. Do not execute tests or access live environments.
