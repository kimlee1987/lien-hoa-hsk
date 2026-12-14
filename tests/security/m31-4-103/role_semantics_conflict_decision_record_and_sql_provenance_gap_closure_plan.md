# M31.4.103 — Role Semantics Conflict Decision Record & SQL Provenance Gap Closure Plan

**Status:** PARTIAL PASS — branch-pinned source review and governance decision package only. No policy decision is presumed approved.

**Repository:** kimlee1987/lien-hoa-hsk  
**Branch:** test/m31-4-4-rls-isolated  
**Baseline commit:** fffa4afb2d3324d9b96d951b8e41548748605350  
**Prior milestone:** M31.4.102  
**Review mode:** Explicit-ref GitHub file retrieval; documentation only.

## 1. Evidence reviewed

| Path | Blob SHA | Direct observation |
|---|---|---|
| supabase/migrations/20261201_editor_draft_admin_publish.sql | c06c6c87cbb4830a0e1ac8f79f18cb4eec101548 | Header says Admin/SuperAdmin required for publishing. Predicates explicitly admit admin/editor for Draft inserts and require role='admin' for Published inserts; UPDATE WITH CHECK permits admin or editor only when is_published=false. |
| supabase/migrations/20261201_rls_editor_draft_lockdown.sql | 15459e640114c81c9dcf6137d9299662e94ecc2c | Replaces named CMS UPDATE policies with admin OR editor-on-Draft predicates in both USING and WITH CHECK. Admin-only DELETE policies are created for three Hanzi reference tables. |
| supabase/migrations/20261201_rls_select_policy_consolidation.sql | c44443d505ed02730c0039105cf2735a3306edce | CMS authenticated SELECT allows Published or admin/editor; user_roles, subscriptions and subscription events SELECT allow self or private.is_superadmin(). |
| supabase/migrations/20261129_cms_role_based_content_policies.sql | ee2e4798a361e013c2f61ef4581a59d91bdde163 | Documentation stub says policies were applied directly to a Supabase project and directs reviewers to compare live policies before re-applying; original SQL is not present in this file. |
| tests/security/m31-4-102/security_branch_sql_source_inventory_migration_provenance_index.md | 3062a76e1407de78ee0d81e1777ca462b518b3f2 | Records scoped inventory and unresolved deployment/function/privilege evidence. |

## 2. Conflict record

### C-103-01 — Header versus explicit predicates

The header in 20261201_editor_draft_admin_publish.sql says “Admin/SuperAdmin role is required for publishing.” The actual predicates shown in that file check ur.role='admin' for Published inserts and role admin in the UPDATE WITH CHECK branch. No explicit superadmin predicate appears in those CMS INSERT/UPDATE definitions.

**Classification:** Documentation-to-predicate inconsistency, confirmed in the fetched source.

**Not established:** Whether SuperAdmin is intended to inherit Admin, whether private.is_superadmin() has another relevant effect, whether another policy applies, or which artifact is deployed/effective. RLS policy composition and deployed state cannot be inferred from this isolated file.

### C-103-02 — Same policy names are replaced by later artifacts

The editor/publish and lockdown SQL both drop and recreate policy names such as cms vocabulary update. The predicates differ: the earlier artifact's UPDATE USING admits admin/editor while its WITH CHECK constrains the resulting row; the lockdown artifact constrains both old-row and new-row conditions to admin or editor-on-Draft.

**Classification:** Migration ordering/deployment provenance dependency.

**Not established:** Which artifact ran last on any database, whether either was applied, or the current effective policy set.

### C-103-03 — SuperAdmin helper remains opaque

The SELECT consolidation references private.is_superadmin() but the reviewed artifacts do not define its body or establish owner, security mode, search_path, EXECUTE ACL, or grants.

**Classification:** Missing source/privilege evidence.

## 3. Owner decision record — UNDECIDED

No role inheritance decision is made by this milestone. The following alternatives require an explicit owner decision before SQL remediation:

| Decision dimension | Option A | Option B | Current decision |
|---|---|---|---|
| SuperAdmin inherits Admin CMS permissions | Yes, explicitly specified and enforced | No, separate capabilities | UNDECIDED |
| SuperAdmin may publish CMS content | Yes | No / separate approval path | UNDECIDED |
| SuperAdmin may manage user_roles | Yes, narrowly scoped | No, delegated role administrator | UNDECIDED |
| SuperAdmin read scope on account/subscription tables | All rows via approved helper | Separate scoped access | UNDECIDED |
| Editor may publish | No; Draft-only | Limited content-specific publishing | UNDECIDED |

A future approved decision must specify each action independently; a general statement that SuperAdmin is “higher” is insufficient. It must define role assignment constraints, self-escalation prevention, audit expectations, and database enforcement boundary. UI guards are not authorization evidence.

## 4. SQL provenance gap closure plan

| Gap | Required repository evidence | Closure status |
|---|---|---|
| Original 2026-11-29 direct-change SQL | Attributable original SQL or approved change record with author/date/hash | OPEN |
| user_roles table definition | Exact branch-pinned DDL and blob SHA | UNKNOWN |
| private.is_superadmin() | Exact function DDL and blob SHA | UNKNOWN |
| Function owner and security attributes | Source DDL plus attributable privilege/ownership record | UNKNOWN |
| search_path and EXECUTE ACL | Exact function configuration and GRANT/REVOKE evidence | UNKNOWN |
| user_roles INSERT/UPDATE/DELETE policies | Complete branch-pinned policy definitions | UNKNOWN |
| Migration execution ordering | Attributable migration/deployment record | OPEN |
| Effective deployed RLS/grants | Separate authorized evidence process; not established by repository files | NOT VERIFIED |

Do not reconstruct missing SQL from policy names, UI behavior, comments, prior reports, or memory. Do not treat a repository artifact as proof of deployment.

## 5. Required acceptance criteria for a future remediation proposal

1. Owner-approved role/action matrix, with explicit SuperAdmin inheritance choice.
2. Source-of-truth DDL for user_roles and private.is_superadmin().
3. Full policy inventory for relevant tables and commands, including permissive/restrictive policy semantics.
4. Function owner, SECURITY DEFINER/INVOKER, safe search_path, and EXECUTE grants reviewed.
5. Migration ordering and direct-change provenance reconciled.
6. A separately reviewed remediation proposal with rollback plan; this document authorizes no changes.
7. Any live verification requires a separate explicit approval covering exact project/ref, synthetic-only assurance, test cases, time window, operator, reviewer, and permission. Remediation/config changes require separate approval again.

## 6. Security boundary

- Production ref kpqvmfmcbhqdkhukknfk: EXCLUDED — DO NOT ACCESS.
- Staging ref nacgwurchpnqdjrnmbaj: not accessed; synthetic-only assurance remains unconfirmed.
- No identities or PII inspected.
- No database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployment, merge, publishing, active tests, or synthetic writes.
- No test, build, lint, type-check, or live environment check executed.

**Security gate: NO-GO / SECURITY HOLD.** Source review is not runtime verification. Unknown, blocked, missing, and untested are not PASS.

## 7. Next milestone

**M31.4.104 — Branch-Pinned user_roles / private.is_superadmin() Search and Negative-Evidence Register**

Continue read-only repository tree and exact-ref inspection to locate authoritative DDL and all relevant policy/function/grant artifacts. Record search scope and completeness. A no-result search is not proof of absence unless the full branch tree and relevant history have been inspected.