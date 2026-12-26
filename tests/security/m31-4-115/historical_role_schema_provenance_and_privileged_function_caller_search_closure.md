# M31.4.115 — Historical Role Schema Provenance & Privileged Function Caller Search Closure

**Status:** PARTIAL PASS — exact-branch historical Git metadata, recursive tree snapshots, and bounded source retrieval completed. No authoritative `public.user_roles` table-creation DDL was found in the reviewed snapshots/history scope. Deployed schema, live grants, function ownership, effective RLS, and runtime behavior remain UNKNOWN / NOT TESTED.

**Repository:** `kimlee1987/lien-hoa-hsk`  
**Branch:** `test/m31-4-4-rls-isolated`  
**Current branch head before this documentation commit:** `239a11072805906c0b90c88fabbd2ee59b4e5d63`  
**Current head tree SHA:** `af8568ebc11ff855058ed8417d600770d53f7662`  
**Current recursive tree:** 394 entries; 239 blobs; 155 tree entries; `truncated=false`.  
**Prior milestone:** M31.4.114  
**Scope:** Read-only GitHub branch history, immutable commit/tree inspection, and bounded role/function source review. Documentation-only output.

## 1. Current branch provenance

GitHub branch search confirmed `test/m31-4-4-rls-isolated` exists. The branch commit history endpoint returned:

| Item | Value |
|---|---|
| Current head | `239a11072805906c0b90c88fabbd2ee59b4e5d63` |
| Head commit message | `docs(security): add M31.4.114 role schema and function provenance inventory` |
| Head parent | `14e8f7cb1a17f7f3e25ad329e1c27c19490c01e8` |
| Head tree | `af8568ebc11ff855058ed8417d600770d53f7662` |
| Recursive tree entries | 394 |
| Blob entries | 239 |
| Tree entries | 155 |
| Truncated | `false` |
| Head signature | Unsigned |

The M31.4.114 document itself is pinned to the preceding source-review commit `14e8f7cb1a17f7f3e25ad329e1c27c19490c01e8`; that commit is the document's stated review baseline, while `239a110...` is the later commit that added the M31.4.114 report. These are distinct provenance facts, not interchangeable branch-head claims.

## 2. Historical snapshot at the introduction of the SuperAdmin SQL artifact

The Git history for `docs/superadmin-role-rls.sql` identifies its first visible addition on the current branch as:

| Field | Value |
|---|---|
| Commit | `9d28d7bf2718b74db70b68be023f8986f6275d09` |
| Date | 2026-11-30 14:48:58 UTC |
| Message | `Split Learner and Super Admin portals` |
| Parent | `84dd2f609a86b31d5574d3c4a7288342b26ec905` |
| Tree | `463843a089cc0894375a3f8013a746939e9cd0d5` |
| GitHub signature verification | `verified=true`, reason `valid` |
| Helper SQL blob | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` |

The historical recursive tree at that commit contains 119 entries and reports `truncated=false`. The helper SQL file and 13 migration-path SQL artifacts are present in that snapshot. No `CREATE TABLE public.user_roles` or equivalent role-table creation artifact was found among the SQL files in that tree.

The helper SQL content fetched at the immutable introduction commit has the same blob SHA as the current branch version. It defines a role CHECK alteration, `private.is_superadmin()`, policies, and grants, but assumes `public.user_roles` already exists.

**Bounded finding:** at the historical SuperAdmin SQL introduction snapshot, the role helper and policy artifact existed, but authoritative `user_roles` table-creation DDL was not present in the reviewed SQL-path inventory. This does not exclude an external/manual schema origin, an earlier source outside the inspected paths, or a database object created outside Git.

## 3. Migration history and missing source provenance

The branch-pinned GitHub commit-history query for `supabase/migrations` returned 13 commits in the available result set. Relevant entries include:

| Date (UTC) | Commit | Message | Source implication |
|---|---|---|---|
| 2026-11-29 14:23:39 | `868ccff554e37a42ddfa1f546d5ba8ca2b4fffbc` | Record `20261129_cms_role_based_content_policies.sql` | The committed file is a documentation stub, not the original policy DDL |
| 2026-11-29 14:23:41–15:14:47 | Multiple commits | Record Hanzi schema/index artifacts | These create Hanzi/writing objects, not `user_roles` |
| 2026-12-01 01:19:27 | `fe9e5fa75a829c66050ff5f22c8d33920f7d7b21` | Add editor draft/admin publish migration | CMS policy source references role lookup; no role-table creation DDL |
| 2026-12-01 11:59:32 | `40918771b1382c7e0be719860614934dedb429ce` | Draft RLS hardening migration | Policy source; not role-table creation DDL |
| 2026-12-01 12:02:25 | `fcdcc4bd991db4d315ca3624030002c14ab3afa2` | Draft consolidate overlapping Staging SELECT policies | Policy source; not role-table creation DDL |

The exact stub file at commit `868ccff...` has blob SHA `ee2e4798a361e013c2f61ef4581a59d91bdde163` and contains only comments stating role-based CMS policies were applied directly to a Supabase project and advising review of `pg_policies` before reuse. It does not contain the original policy SQL.

The helper SQL header states that it was applied remotely to project ref `kpqvmfmcbhqdkhukknfk` through named migrations `superadmin_role_and_rls` and `superadmin_rls_helper`. **This is a claim contained in a repository comment only.** This review did not access, query, verify, or otherwise interact with that Production project. The comment is not deployment evidence and does not authorize Production access.

## 4. Function definition and caller closure

The current and historical helper SQL blob is `c80c358768e7b5a0ee913cfb817f627620b0d9a9`. Its only located function definition in the reviewed SQL set is:

- `private.is_superadmin()`
- SQL language, STABLE, SECURITY DEFINER
- Explicit empty `search_path`
- Function body checks for a `superadmin` row in `public.user_roles` for `auth.uid()`
- Helper artifact revokes EXECUTE from PUBLIC and anon and grants EXECUTE to authenticated

Located SQL references in the reviewed source set:

| Source | Reference |
|---|---|
| `docs/superadmin-role-rls.sql` | SELECT, INSERT, and DELETE policy predicates on `public.user_roles` |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | SELECT policy predicates for role/subscription-related tables |

No additional function definition was found in the 13 current migration files or the historical SQL path inventory. The current recursive tree also contains SuperAdmin UI/guard files, but UI route guards are not database function callers.

**Not established:** exhaustive text-level call closure across every source file, external SQL, deployed routines, dynamically constructed SQL, or runtime dependencies. Function owner, owner privileges/BYPASSRLS, effective EXECUTE grants, deployed function body, and actual RLS composition remain UNKNOWN.

## 5. Source provenance register

| Artifact | Immutable evidence | Finding |
|---|---|---|
| Current branch head | `239a11072805906c0b90c88fabbd2ee59b4e5d63` | Verified head before this report commit |
| Current recursive tree | `af8568ebc11ff855058ed8417d600770d53f7662` | 394 entries, not truncated |
| Historical helper introduction commit | `9d28d7bf2718b74db70b68be023f8986f6275d09` | Signature verified by GitHub |
| Historical helper tree | `463843a089cc0894375a3f8013a746939e9cd0d5` | 119 entries, not truncated |
| Helper SQL | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` | Same blob at introduction and current branch |
| CMS policy stub | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | Comment-only; original direct-change SQL absent |
| Current migration directory | 13 SQL files | No role-table DDL located in this bounded set |

## 6. Findings and unresolved provenance

| ID | Finding | Status | Closure evidence required |
|---|---|---|---|
| H115-01 | Historical SuperAdmin helper exists from 2026-11-30 commit | SOURCE/HISTORY VERIFIED | None for source existence; deployment still unknown |
| H115-02 | Historical tree at helper introduction lacks role-table DDL in reviewed SQL paths | BOUNDED NEGATIVE FINDING | External/manual schema origin or authoritative DDL source |
| H115-03 | CMS role policy migration is a comment-only stub | SOURCE VERIFIED | Original SQL and provenance, if recoverable |
| H115-04 | Helper header claims remote Production application | REPOSITORY COMMENT ONLY | Do not verify against Production under this workstream |
| H115-05 | Known helper SQL policy references located | PARTIAL | Exhaustive repository and external caller evidence |
| H115-06 | Function owner/effective privileges unknown | UNKNOWN | Approved catalog evidence in a separately authorized process |
| H115-07 | Migration history does not expose original role DDL in returned path history | BOUNDED HISTORY REVIEW | Any external migration ledger or original schema source |
| H115-08 | Current branch has 394-entry complete tree | VERIFIED | Recompute on future branch snapshots |

## 7. Required owner/governance decisions

1. Identify the authoritative origin of `public.user_roles`: prior manual SQL, external migration system, another repository, or an untracked schema artifact.
2. Identify the original SQL for the direct-applied CMS role policies, if retained.
3. Decide whether the repository should receive a source-only historical provenance note or a separately approved migration reconstruction. No reconstruction or schema edit is authorized by this milestone.
4. Assign an owner to reconcile the repository comment that names a Production project with the missing committed migration provenance. This does not permit access to Production.
5. Decide the accepted audit record and independent approval process for SuperAdmin lifecycle changes.

## 8. Security boundary

- Production ref `kpqvmfmcbhqdkhukknfk`: EXCLUDED; not accessed or queried.
- Staging ref `nacgwurchpnqdjrnmbaj`: not accessed; synthetic-only assurance remains unconfirmed.
- No identities or PII inspected.
- No SQL executed; no database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, active security tests, or synthetic writes.
- No test/build/lint/type-check/live check executed.
- No remediation or repository configuration changes.

Read-only live checks and test execution remain blocked until exact project, synthetic-only status, testcase scope, execution window, operator, reviewer, and explicit permission are confirmed. Remediation/configuration changes require separate approval.

## 9. Gate and next milestone

**Security gate: NO-GO / SECURITY HOLD.** Historical Git provenance strengthens the finding that the repository's SuperAdmin helper assumes a pre-existing role table whose authoritative DDL is not in the reviewed migration history. It does not establish deployed schema, effective grants, RLS, function ownership, or runtime authorization.

**Next milestone: M31.4.116 — Role Schema External-Origin Decision Package & Complete SQL Artifact Provenance Manifest.**

Continue repository-only evidence consolidation, identify any remaining SQL-bearing paths in the exact branch tree, reconcile all unique-path counts, and document external/manual schema provenance as an unresolved owner decision. Do not access live environments or reconstruct/apply SQL.
