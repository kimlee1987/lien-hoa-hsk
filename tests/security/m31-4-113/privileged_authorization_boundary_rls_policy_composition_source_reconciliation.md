# M31.4.113 — Privileged Authorization Boundary & RLS Policy Composition Source Reconciliation

**Status:** PARTIAL PASS — exact branch-scoped source artifacts retrieved and reconciled at source level; effective deployed grants, policies, function ownership, and migration application order remain unverified.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Prior milestone:** M31.4.112, commit `95c19e3ab92af7e7f473cd897d22887df23c6a3a`
**Scope:** Read-only GitHub source review and documentation-only evidence. No SQL execution, database access, tests, live environment checks, identity/PII access, remediation, or configuration changes.

## 1. Provenance and review set

The security branch exists. M31.4.112 was fetched from the branch and its final correction commit was fetched by immutable SHA. The following files were fetched through the exact branch ref; the returned blob SHAs are recorded here.

| Source path | Blob SHA | Source-level purpose |
|---|---|---|
| `app/superadmin/users/page.tsx` | `4cf5689a186bc3712dd73b48894077f05dbde1cf` | Browser-client role read, upsert, delete |
| `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` | Role helper function, policies, grants artifact |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | Comment-only historical artifact |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | CMS INSERT/UPDATE policy definitions |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | Replaces CMS UPDATE and catalog DELETE policies |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | Replaces CMS and role/subscription SELECT policies |
| `tests/security/m31-4-112/privileged_source_candidate_expansion_mutation_rpc_trigger_edge_traceability.md` | `cbf5da315c4cef87c03c11eb8978eaa51541588d` | Prior bounded evidence and unresolved-gap register |

Blob SHA matches identify the fetched repository objects. They do not prove deployment or database state.

## 2. Source-level authorization boundary map

| Operation / surface | Source evidence | Declared source control | Remaining boundary |
|---|---|---|---|
| SuperAdmin role grant | Browser `user_roles.upsert` | UI confirmation for superadmin; writes paired superadmin/admin rows | Effective INSERT grant, RLS WITH CHECK, helper execution semantics, and server-side approval not verified |
| Role revoke | Browser `user_roles.delete` | UI blocks selected self/admin/superadmin cases | Effective DELETE policy and server-side authorization not verified |
| Role listing | Browser SELECT on `user_roles` | Client displays rows returned by database | Effective SELECT policy composition not verified |
| CMS INSERT | `20261201_editor_draft_admin_publish.sql` | Admin/Editor role predicate; published rows Admin-only | Effective deployed policy and table grants not verified |
| CMS UPDATE | Initial draft/publish migration, then lockdown migration | Later artifact adds draft restriction to Editor in both USING and WITH CHECK | Applied order and effective policy set not verified |
| CMS SELECT | SELECT consolidation migration | Authenticated policy permits published content or Admin/Editor; anon policy limited to published | Effective policy composition and grants not verified |
| Hanzi catalog DELETE | Lockdown migration | Replaces named Editor delete policies with Admin-only policies | Other policies/grants and deployed state not verified |
| Role UPDATE | No UPDATE grant appears in the inspected role helper artifact | No conclusion about repository-wide or deployed grants | Other grants, owners, inherited privileges, and deployed catalog state unknown |

## 3. Policy composition and migration-order observations

### 3.1 Role helper artifact

`docs/superadmin-role-rls.sql` declares:

- `private.is_superadmin()` as SQL `SECURITY DEFINER` with an empty search path.
- Revocation of function execution from PUBLIC and anon, followed by EXECUTE grant to authenticated.
- A named SuperAdmin SELECT policy on `user_roles`.
- A named SuperAdmin INSERT policy using the helper function.
- A named SuperAdmin DELETE policy that excludes SuperAdmin rows and the caller's own row.
- A table grant for SELECT, INSERT, and DELETE to authenticated; no UPDATE grant appears in this artifact's final grant statement.

Important limitation: this is a repository SQL artifact. The function owner, whether its owner bypasses RLS, effective privileges, deployed function body, and all other grants are unknown. A SECURITY DEFINER declaration alone does not establish safe execution or prove that RLS recursion is avoided.

### 3.2 Role SELECT policy replacement

The later SELECT consolidation migration explicitly drops the named `user roles superadmin read all` policy and creates `user roles read self or superadmin`, with a predicate for self-read or `private.is_superadmin()`.

Source-level implication: if this migration was applied after the helper artifact's policy, the named broad SuperAdmin SELECT policy is replaced by the combined policy. The repository files do not establish which migrations were actually applied, in what order, or whether subsequent out-of-band changes occurred.

### 3.3 CMS INSERT and UPDATE composition

The editor-draft/admin-publish migration declares INSERT and UPDATE policies for vocabulary, grammar, HSK levels, units, lessons, and lesson activities.

The later lockdown migration drops and recreates the named CMS UPDATE policies. Its replacement predicates restrict Editor updates to rows that are Draft both before the update (`USING`) and after the update (`WITH CHECK`), while Admin retains broader update rights.

Source-level implication: the later UPDATE policy definition is more restrictive than the earlier definition for Editor access. This is a source-history observation, not proof of effective deployed policy behavior.

The inspected lockdown migration does not replace the corresponding CMS INSERT policies. Their effective status still depends on migration application history, table grants, other permissive/restrictive policies, and any later changes.

### 3.4 CMS SELECT composition

The SELECT consolidation migration drops/recreates named CMS read policies for authenticated users and separately creates anon policies restricted to published content. It also replaces named role/subscription read policies with combined self-or-SuperAdmin policies.

RLS policy composition can depend on policy command, role applicability, permissive/restrictive mode, and all simultaneously existing policies. The inspected source does not provide a complete deployed `pg_policies` snapshot or effective grant inventory.

### 3.5 Historical migration artifact and provenance warning

`20261129_cms_role_based_content_policies.sql` contains comments only; it does not contain executable policy DDL. Its comments state that policy changes were made directly to a Supabase project and recommend reviewing live policies before reapplication. This is a historical source comment, not independently verified deployment evidence.

The role helper SQL file also contains a comment claiming prior remote application. That statement is recorded only as an unverified repository assertion. No Production access was made or is permitted by this review.

## 4. Material gaps and risk register

| ID | Gap / risk | Evidence status | Required evidence class |
|---|---|---|---|
| R113-01 | Authoritative `user_roles` table DDL, PK/unique constraint, FK, indexes, owner, RLS and FORCE RLS | UNKNOWN | Approved schema/catalog evidence |
| R113-02 | Complete grants including UPDATE, TRUNCATE, REFERENCES, role inheritance and ownership | UNKNOWN | Approved privilege/catalog evidence |
| R113-03 | `private.is_superadmin()` owner, deployed body, EXECUTE grants, RLS bypass behavior | UNKNOWN | Function/catalog evidence |
| R113-04 | Effective SELECT/INSERT/UPDATE/DELETE policy set and permissive/restrictive composition | UNKNOWN | Approved `pg_policies` and relation settings evidence |
| R113-05 | Actual migration application order/history and out-of-band changes | UNKNOWN | Migration history plus deployment provenance |
| R113-06 | Server-side authorization for browser-originated privileged writes | OPEN | Complete route/action/RPC call graph and source evidence |
| R113-07 | Durable audit records for role grants/revocations and privileged CMS changes | OPEN | Backend schema, event writer, integrity/retention controls |
| R113-08 | Runtime positive/negative authorization behavior | NOT TESTED | Separately approved synthetic-only test evidence |
| R113-09 | INSERT policy behavior after later lockdown and any subsequent replacement | SOURCE ORDER PARTIAL; DEPLOYED UNKNOWN | Complete migration history and catalog evidence |

## 5. Governance decisions and evidence handling

1. Treat UI checks, confirmation dialogs, disabled controls, and client-side guards as presentation controls, not authorization proof.
2. Treat SQL files and migration source as intended or historical source artifacts, not proof of deployed state.
3. Do not infer that a missing grant in one artifact means the privilege is absent globally.
4. Do not infer that a policy dropped in one migration is absent in the deployed database without migration history and catalog evidence.
5. Require a one-to-one trace between each privileged source mutation, server/database authorization boundary, effective database policy, and durable audit event.
6. Record all future live evidence with project ref, collection timestamp, operator, reviewer, scope, and synthetic-only assurance; do not collect identity/PII in this repository-only phase.
7. Keep source observations, deployment assertions, catalog evidence, and runtime test evidence in separate evidence classes.

## 6. Security boundary

- Production project ref `kpqvmfmcbhqdkhukknfk`: EXCLUDED; no access.
- Staging project ref `nacgwurchpnqdjrnmbaj`: no access and no tests; synthetic-only assurance remains unconfirmed.
- No identities or PII inspected.
- No SQL executed; no database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, active security tests, or synthetic writes.
- No remediation or configuration changes.
- No workflow dispatch or CI/test execution.

Read-only live checks and test execution remain blocked until the owner confirms the exact project, synthetic-only status, testcase scope, execution window, named operator/reviewer, and explicit permission. Remediation/configuration changes require separate approval.


## 8. Prior milestone count reconciliation

The fetched M31.4.112 document states 29 selected files, while its category breakdown states 13 application/component/library files + 13 migrations + 3 supporting SQL/template files + 1 workflow, which arithmetically totals 30 if the categories are disjoint. The document does not state that these categories overlap. Therefore the aggregate count and category breakdown are not fully reconciled. This is a documentation traceability discrepancy only; it does not invalidate the individual source SHA records already listed. M31.4.114 should produce an itemized manifest with one row per unique path and derive all category totals from that manifest before claiming a coverage count.

## 9. Gate and next milestone

**Security gate: NO-GO / SECURITY HOLD.**

M31.4.113 reconciles the inspected role helper, role UI mutation, CMS INSERT/UPDATE/SELECT, and catalog DELETE source artifacts. It identifies policy replacement relationships and key ambiguity around function ownership, table grants, migration provenance, and effective policy composition. It does not prove deployed RLS, effective authorization, or runtime security.

**Next milestone: M31.4.114 — Role Schema Provenance & Privileged Function Dependency Inventory.**

Continue repository-only work by searching the exact branch tree for authoritative `user_roles` DDL, all definitions/references of `private.is_superadmin()`, grants, ownership declarations, and dependent functions. Fetch each candidate by immutable commit and record exact blob SHA. If source evidence is absent, create a bounded closure record rather than infer database state.
