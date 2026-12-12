# M31.4.101 — Role/Privilege Evidence Provenance & CMS Permission Matrix Consolidation

**Status:** PARTIAL PASS — verified source excerpts and provenance boundaries only. No effective database permissions or deployed-state equivalence are asserted.

**Repository:** kimlee1987/lien-hoa-hsk  
**Branch:** test/m31-4-4-rls-isolated  
**Prior milestone:** M31.4.100  
**Scope:** Read-only review of the exact SQL artifacts fetched from the security branch and reconciliation of their predicates. No live Supabase/database access, identity access, PII inspection, test execution, or remediation.

## 1. Branch and evidence baseline

The security branch exists. GitHub compare currently reports the branch as diverged from `main`: 209 commits ahead and 13 behind, with merge base `fe9e5fa75a829c66050ff5f22c8d33920f7d7b21`. This is a repository comparison only; no merge/rebase is proposed.

The following files were fetched by explicit branch ref and their blob SHAs rechecked against M31.4.100:

| Source | Blob SHA | Evidence |
|---|---|---|
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | Documentation stub only; says policies were applied directly to a Supabase project and directs future reviewers to compare live `pg_policies`. Original policy SQL is absent. |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | Defines INSERT/UPDATE policies for vocabulary, grammar_points, hsk_levels, units, lessons and lesson_activities. |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | Review-only UPDATE policy replacement for those CMS tables plus curriculum_versions; Admin/Editor predicates; Admin-only DELETE for three Hanzi reference tables. Header explicitly prohibits Production application and requires separate Staging approval. |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | SELECT policies for published content and authenticated CMS readers; self-or-SuperAdmin SELECT policies on user_roles and subscription tables. |

The GitHub code-search endpoint used during this run indexes the default branch, not this security branch. Its empty search results are therefore **not** evidence that a symbol or migration is absent from the security branch. No exhaustive branch-tree search was available in this review. Claims of repository-wide absence remain UNKNOWN.

## 2. Predicate-level CMS reconciliation

### 2.1 INSERT policies in 20261201_editor_draft_admin_publish.sql

For each of the six CMS tables, the INSERT check requires an authenticated row in `public.user_roles` with role `admin` or `editor`, and additionally requires either an unpublished row or an `admin` role.

Source-level implication: the reviewed INSERT predicate allows Editor creation of Draft/unpublished content and restricts creation of published content to Admin. It does not explicitly include `superadmin`.

### 2.2 UPDATE policies and lockdown replacement

The initial artifact creates UPDATE policies whose row visibility admits Admin or Editor and whose new-row check admits Admin or an Editor row that remains Draft/unpublished.

The later lockdown artifact drops and recreates the UPDATE policies for the same six tables. Its `USING` and `WITH CHECK` clauses admit Admin, or Editor only when the existing/new row is Draft/unpublished. It also adds the analogous Draft-status restriction for `curriculum_versions`, which uses `status='draft'`.

These are source-file predicates, not proof that either artifact is currently applied. Policy composition, other policies, grants, table ownership, RLS bypass attributes and deployment history may affect effective behavior.

### 2.3 DELETE and SuperAdmin distinction

The lockdown artifact creates Admin-only DELETE policies for `hanzi_character_catalog`, `hanzi_radicals`, and `hanzi_vocabulary_character_map`. It does not establish DELETE permissions for all CMS tables.

The reviewed CMS INSERT/UPDATE predicates name `admin` and `editor`; they do not explicitly name `superadmin`. Do not infer that SuperAdmin inherits Admin permissions or that it is effectively denied. The helper/function and complete deployed policy context are not established.

## 3. Consolidated role/action matrix — source evidence only

| Resource/action | Editor | Admin | SuperAdmin |
|---|---|---|---|
| CMS INSERT (six tables) | Draft/unpublished predicate | Draft or published predicate | Not explicitly named |
| CMS UPDATE (six tables, lockdown artifact) | Existing and resulting row must remain Draft/unpublished | Broader update predicate | Not explicitly named |
| curriculum_versions UPDATE (lockdown artifact) | Existing and resulting status must be draft | Broader update predicate | Not explicitly named |
| Hanzi reference DELETE (three tables) | Not admitted by the new Admin-only predicate | Admitted by predicate | Not explicitly named |
| user_roles SELECT | Self-read branch | Self-read branch; all-row access depends on helper | All-row branch depends on helper returning true |
| user_roles INSERT/UPDATE/DELETE | Unknown | Unknown | Unknown |

“Admitted by predicate” does not imply the SQL role has the required table privilege or that the policy is deployed. PostgreSQL RLS policy evaluation and SQL privileges are separate controls.

## 4. Provenance and unresolved evidence register

| ID | Unresolved item | State | Safe closure evidence required |
|---|---|---|---|
| UROLE-01 | Authoritative user_roles table DDL, constraints and indexes | UNKNOWN | Exact branch file, blob SHA and source history |
| UROLE-02 | Complete user_roles INSERT/UPDATE/DELETE policies | UNKNOWN | Complete branch-source inventory; separately approved synthetic-only Staging catalog evidence if needed |
| UROLE-03 | Schema/table GRANT and REVOKE history | UNKNOWN | Versioned source SQL and attributable deployment mapping |
| SUPER-01 | Definition of private.is_superadmin() | UNKNOWN | Exact function DDL and blob SHA |
| SUPER-02 | Function owner, security mode, search_path, object qualification and EXECUTE ACL | UNKNOWN | Full function definition and privilege source; effective-state evidence only under separate authorization |
| CMS-01 | Intended SuperAdmin inheritance for CMS actions | UNDECIDED | Owner-approved role-action specification |
| PROV-01 | Original 2026-11-29 directly applied CMS policy SQL | MISSING FROM STUB | Original reviewed SQL and provenance/change record |
| PROV-02 | Whether 2026-12-01 SQL artifacts were applied | UNKNOWN | Deployment record; repository presence alone is insufficient |

## 5. Decision and required next evidence

1. Preserve `private.is_superadmin()`, user_roles write policies, grants and deployment status as UNKNOWN until authoritative source is located.
2. Do not reconstruct missing SQL from policy names or application UI behavior.
3. Do not treat the two December 1 artifacts as proof of deployed state or as approved remediation instructions.
4. Obtain owner sign-off on whether SuperAdmin is intended to inherit Admin CMS capabilities, and document the intended matrix before implementation.
5. Any live evidence collection or testing remains blocked until the owner reconfirms the exact Staging project, synthetic-only assurance, testcase scope, time window, operator/reviewer and explicit permission. Do not inspect identities or PII.
6. Any remediation/configuration change requires separate scoped approval.

## 6. Security boundary

- Production ref `kpqvmfmcbhqdkhukknfk`: **EXCLUDED — DO NOT ACCESS**.
- Staging ref `nacgwurchpnqdjrnmbaj`: not accessed; synthetic-only assurance remains unconfirmed.
- No database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing or active security tests.
- No identities or PII inspected.
- No tests, build, lint or type-check executed.

**Security gate: NO-GO / SECURITY HOLD.** This milestone is repository-only documentation and source reconciliation. Unknown, unavailable, blocked or untested evidence is not a pass.

## 7. Next milestone

**M31.4.102 — Security-Branch SQL Source Inventory & Migration Provenance Index**

Continue with branch-pinned file retrieval and source inventory where supported. Explicitly separate files fetched by path from a complete tree inventory. Reconcile every located schema, policy, function and grant artifact with blob SHA and provenance; preserve UNKNOWN for any item that cannot be exhaustively located without live access.
