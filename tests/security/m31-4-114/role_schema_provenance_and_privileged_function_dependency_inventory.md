# M31.4.114 — Role Schema Provenance & Privileged Function Dependency Inventory

**Status:** PARTIAL PASS — exact-branch recursive tree and bounded SQL/source retrieval completed. Authoritative `user_roles` table DDL was not located in the reviewed SQL set; deployed schema, function ownership, effective grants, and runtime behavior remain UNKNOWN / NOT TESTED.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed branch head:** `14e8f7cb1a17f7f3e25ad329e1c27c19490c01e8`
**Reviewed tree SHA:** `a44a00df61f91f1ac67a0066e217f2b8e6922a4f`
**Scope:** Read-only GitHub repository review and documentation-only evidence. No database/environment access, SQL execution, tests, identity/PII access, remediation, or configuration changes.

## 1. Branch and tree provenance

The exact branch ref resolved to commit `14e8f7cb1a17f7f3e25ad329e1c27c19490c01e8`. The commit tree SHA is `a44a00df61f91f1ac67a0066e217f2b8e6922a4f`.

A recursive tree was retrieved directly by immutable tree SHA:

| Field | Result |
|---|---:|
| Tree SHA | `a44a00df61f91f1ac67a0066e217f2b8e6922a4f` |
| Entries | 392 |
| Blob entries | 238 |
| Tree entries | 154 |
| Truncated | `false` |

Comparison with `main` at this snapshot: `diverged`, 226 commits ahead and 13 behind. No merge, rebase, reset, force update, or synchronization was performed. Branch metadata reports protection disabled; this is recorded as a governance observation only. No repository settings were changed.

## 2. Exact source retrieval register

The following source artifacts were fetched from immutable commit `14e8f7cb1a17f7f3e25ad329e1c27c19490c01e8`. Blob SHAs are the values returned by GitHub.

| Path | Blob SHA | Observation |
|---|---|---|
| `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` | Role CHECK alteration, helper function, policies, grants |
| `supabase/bootstrap-admin-template.sql` | `9b29600543f2a228874a241f7fab411c29b13a78` | Commented placeholder INSERT only; not table DDL |
| `supabase/migrations/20261129150834_create_hanzi_writing_sessions.sql` | `f275c6b0bd0a5d6ca59aedc47342d45eb71827b2` | Creates writing-session table, not `user_roles` |
| `supabase/migrations/20261129151051_create_hanzi_catalog_and_radicals.sql` | `f697c1db29e4f3b8ff84fd2df3a6eeead261da2f` | Creates Hanzi catalog tables, not `user_roles` |
| `supabase/migrations/20261129151141_seed_hanzi_catalog_examples.sql` | `d8e05d27b84222adcc6a1d1530c75b7075ce2656` | Seed artifact; no role schema |
| `supabase/migrations/20261129151251_refine_hanzi_catalog_rls_and_indexes.sql` | `b249b032086bf0d1177ebb2f90513609e681e061` | Hanzi policies/indexes reference `user_roles`; no role-table DDL |
| `supabase/migrations/20261129162000_seed_hsk1_starter_batch.sql` | `30d5be508daeede3b7fe2f59842f8ef4b8c67058` | Seed artifact; no role schema |
| `supabase/migrations/20261129163000_expand_hsk1_vocabulary_batch.sql` | `90ac73816146c6a26a3e46ba604de8896d1c2080` | Seed artifact; no role schema |
| `supabase/migrations/20261129164000_hsk1_complete_150_curated.sql` | `43c6dc2cbea809677f1510e4d95383827b53799c` | Seed artifact; no role schema |
| `supabase/migrations/20261129_add_missing_fk_indexes.sql` | `31ef393a06c12c03f1c2c12209560ae287fb1e4b` | Index additions; no `user_roles` DDL |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | Comment-only historical artifact |
| `supabase/migrations/20261129_seed_initial_hsk_levels.sql` | `8a506ae8410b037f33b2c506b7bee6519e3095f4` | Seed artifact; no role schema |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | CMS policies query `user_roles`; no role-table DDL |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | CMS/catalog policies query `user_roles`; no role-table DDL |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | Role/subscription SELECT policies call `private.is_superadmin()`; no role-table DDL |
| `tests/security/m31-4-106/role_schema_constraint_index_and_privileged_mutation_route_inventory.md` | `c90bd001a0978c482721a181d76391b1442b7c97` | Prior bounded schema provenance finding |
| `tests/security/m31-4-105/superadmin_role_grant_governance_cross_policy_review.md` | `708cd1911ebc50a6f0a65c8dd1887524e419f682` | Prior governance and policy observations |

The current recursive tree contains 13 files under `supabase/migrations/`. The table above includes all 13 numbered migration files plus the two role SQL/template artifacts and two prior evidence records. This is a bounded review of the listed source set, not a claim that every repository file or historical commit was semantically searched.

## 3. `user_roles` schema provenance finding

### 3.1 What the reviewed source establishes

- The helper SQL references `public.user_roles` and alters it to add a role CHECK constraint allowing `admin`, `editor`, `teacher`, and `superadmin`.
- The same SQL artifact defines policies on `public.user_roles` and grants SELECT, INSERT, and DELETE to `authenticated`.
- `supabase/bootstrap-admin-template.sql` contains only a commented placeholder INSERT; it does not define the table.
- Several CMS/Hanzi policy migrations query `public.user_roles` as an authorization lookup.
- No `CREATE TABLE public.user_roles` or equivalent table-definition statement was found in the 13 numbered migration files fetched for this review.

### 3.2 What remains unknown

The reviewed source set does not establish the authoritative table definition, primary key, unique constraint backing the application's `(user_id, role)` upsert conflict target, foreign key to the identity table, indexes, owner, RLS enabled state, FORCE RLS state, or complete grants.

**Bounded negative finding:** no role-table creation DDL was located in the exact 13 migration files listed above. This does not prove that the DDL is absent from all repository history, an external migration source, generated schema, or the deployed database.

## 4. Privileged function dependency inventory

### 4.1 Definition

Only one definition was located in the reviewed SQL source:

| Function | Definition source | Blob SHA | Declared attributes |
|---|---|---|---|
| `private.is_superadmin()` | `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` | SQL, STABLE, SECURITY DEFINER, `search_path=''` |

The function body checks whether a row exists in `public.user_roles` for `auth.uid()` with role `superadmin`.

The same artifact revokes function privileges from PUBLIC and anon and grants EXECUTE to authenticated. It also grants USAGE on schema `private` to authenticated after revoking schema privileges from PUBLIC and anon.

### 4.2 Located source references

| Reference source | Use | Evidence boundary |
|---|---|---|
| `docs/superadmin-role-rls.sql` | SuperAdmin SELECT and INSERT/DELETE policy predicates | SQL artifact only |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `user_roles`, `user_subscriptions`, and `subscription_events` self-or-SuperAdmin SELECT predicates | Migration source only |

No additional function definition was found in the reviewed 13 numbered migration files. This does not establish exhaustive repository-wide or deployed dependency closure.

### 4.3 Ownership and execution risks not evidenced

- Function owner and whether that owner has BYPASSRLS or elevated table privileges: UNKNOWN.
- Deployed function body and deployed configuration: UNKNOWN.
- Effective schema USAGE and function EXECUTE privileges: UNKNOWN.
- Whether function execution avoids recursive policy dependencies under the actual deployed policy set: UNKNOWN.
- All callers outside the inspected SQL artifacts: OPEN.
- Runtime positive/negative behavior: NOT TESTED.

A SECURITY DEFINER declaration alone is not evidence of safe ownership, privilege minimization, or correct deployed behavior.

## 5. Constraint / index / grant evidence matrix

| Control | Source evidence | Status |
|---|---|---|
| Role CHECK constraint | Present in helper SQL artifact | SOURCE VERIFIED; deployment UNKNOWN |
| Primary key | Not located in reviewed migration set | UNKNOWN |
| Unique `(user_id, role)` | Not located in reviewed migration set | UNKNOWN |
| Foreign key | Not located in reviewed migration set | UNKNOWN |
| Role-table indexes | Not located in reviewed migration set | UNKNOWN |
| Table owner | Not present in reviewed source | UNKNOWN |
| RLS enabled / FORCE RLS | No authoritative role-table DDL in reviewed set | UNKNOWN |
| SELECT/INSERT/DELETE grant | Present in helper SQL artifact | SOURCE VERIFIED; effective grant UNKNOWN |
| UPDATE grant | Not shown in helper artifact's final grant statement | BOUNDED SOURCE OBSERVATION; global/deployed state UNKNOWN |
| Function EXECUTE grant | Present in helper SQL artifact | SOURCE VERIFIED; effective grant UNKNOWN |

Do not infer that an omitted grant in one SQL artifact proves the privilege is absent globally. Do not infer that the application's upsert conflict target proves a matching unique constraint exists.

## 6. Prior milestone count reconciliation

M31.4.112 states 29 selected files, while its category breakdown totals 30 if disjoint. M31.4.113 records this discrepancy. The present milestone does not retroactively rewrite either artifact. Future aggregate coverage claims must derive from an itemized unique-path manifest.

## 7. Risk register and required closure evidence

| ID | Gap | Status | Evidence needed |
|---|---|---|---|
| R114-01 | Authoritative `user_roles` DDL | OPEN | Original migration/schema source with immutable provenance |
| R114-02 | PK, unique key, FK and indexes | UNKNOWN | Authoritative schema source; catalog evidence only under separate approval |
| R114-03 | Table owner, RLS and FORCE RLS | UNKNOWN | Authoritative schema/deployment evidence |
| R114-04 | Function owner and effective security context | UNKNOWN | Function definition and owner/privilege provenance |
| R114-05 | Complete function call graph | OPEN | Repository-wide exact-branch search and path/SHA manifest |
| R114-06 | Effective grants and policy composition | UNKNOWN | Complete source plus separately authorized catalog evidence |
| R114-07 | Migration application history | UNKNOWN | Approved migration history and change records |
| R114-08 | Runtime authorization behavior | NOT TESTED | Separately approved synthetic-only test evidence |

## 8. Security boundary

- Production ref `kpqvmfmcbhqdkhukknfk`: EXCLUDED; no access.
- Staging ref `nacgwurchpnqdjrnmbaj`: no access and no tests; synthetic-only assurance remains unconfirmed.
- No identities or PII inspected.
- No SQL executed; no database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, active security tests, or synthetic writes.
- No remediation or configuration changes.
- No workflow dispatch or CI/test execution.

Read-only live checks and tests remain blocked until the owner confirms the exact project, synthetic-only status, testcase scope, execution window, named operator/reviewer, and explicit permission. Remediation/configuration changes require separate approval.

## 9. Gate and next milestone

**Security gate: NO-GO / SECURITY HOLD.**

M31.4.114 establishes a bounded, branch-pinned source finding: the reviewed migration set does not contain authoritative `user_roles` table DDL, while a separate helper SQL artifact assumes the table already exists and defines the CHECK, helper function, policies, and grants. It also identifies the only located `private.is_superadmin()` definition and its known SQL artifact references. It does not establish deployed schema, function ownership, effective grants, RLS, or runtime authorization.

**Next milestone: M31.4.115 — Repository-Wide Role Schema Historical Provenance & Privileged Function Caller Search Closure.**

Continue read-only repository history/source review, locate any authoritative schema artifact outside the current migration subset, expand caller references by exact branch and immutable commit, and record unresolved provenance without accessing live environments.
