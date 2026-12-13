# M31.4.102 — Security-Branch SQL Source Inventory & Migration Provenance Index

**Status:** PARTIAL PASS — five branch-pinned artifacts inspected (four SQL files and one prior evidence report); this is a scoped inventory, not an exhaustive recursive-tree inventory and not evidence of deployed database state.

**Repository:** kimlee1987/lien-hoa-hsk  
**Branch:** test/m31-4-4-rls-isolated  
**Prior milestone:** M31.4.101  
**Review mode:** GitHub file retrieval by explicit branch ref; documentation only. No live Supabase/database access, tests, migrations, identity/PII access, or remediation.

## 1. Branch baseline and reconciliation

- Security branch existence: confirmed by GitHub branch search.
- M31.4.101 artifact fetched from the named branch; blob SHA: 5404c570fd37c68388702a715b79072364778478.
- Its commit is c60921af1953c05fd6c11a53df390270a2ab0bf4.
- Current GitHub compare main...test/m31-4-4-rls-isolated: **210 ahead / 13 behind**, status diverged, merge base fe9e5fa75a829c66050ff5f22c8d33920f7d7b21.
- M31.4.101 recorded 209 ahead / 13 behind. The current compare response reports 210 ahead. Use the latest compare response as the current observation; historical count is not silently rewritten.
- No merge, rebase, reset, or force update was performed.

## 2. Branch-pinned SQL artifact index

The following four SQL files and one prior evidence report were fetched using the explicit security branch ref. Blob SHAs are the GitHub file response values.

| Artifact | Blob SHA | Source classification | Provenance conclusion |
|---|---|---|---|
| supabase/migrations/20261129_cms_role_based_content_policies.sql | ee2e4798a361e013c2f61ef4581a59d91bdde163 | Documentation stub | States that role-based CMS policies were applied directly to a Supabase project; original SQL is not present in this artifact. |
| supabase/migrations/20261201_editor_draft_admin_publish.sql | c06c6c87cbb4830a0e1ac8f79f18cb4eec101548 | SQL policy artifact | Defines CMS INSERT/UPDATE predicates for vocabulary, grammar_points, hsk_levels, units, lessons and lesson_activities. |
| supabase/migrations/20261201_rls_editor_draft_lockdown.sql | 15459e640114c81c9dcf6137d9299662e94ecc2c | Review-only SQL artifact | Replaces CMS UPDATE policies, adds curriculum_versions UPDATE policy and Admin-only DELETE policies for three Hanzi reference tables. Header says do not apply to Production and Staging requires separate approval. |
| supabase/migrations/20261201_rls_select_policy_consolidation.sql | c44443d505ed02730c0039105cf2735a3306edce | SQL policy artifact | Defines SELECT policies for published content and authenticated readers; includes self-or-private.is_superadmin() SELECT on role/subscription tables. |
| tests/security/m31-4-100/user_roles_policy_grant_superadmin_source_traceability.md | fbe2b374d98dda4d3f0aaab086a5591b83e37cae | Prior evidence report | Records unresolved function, write-policy, grant and deployment provenance gaps; not an authoritative SQL source. |

**Scope limitation:** These are five individually fetched paths, not a verified complete listing of every SQL file on the branch. No repository-wide absence claim is made for user_roles DDL, private.is_superadmin(), GRANT/REVOKE statements, or other policies.

## 3. Predicate and documentation consistency finding

The header of 20261201_editor_draft_admin_publish.sql says: “Admin/SuperAdmin role is required for publishing.” The inspected INSERT and UPDATE predicates explicitly check role admin for published rows; they do not explicitly check superadmin.

This is a **source/header inconsistency** requiring owner clarification. It does not prove effective SuperAdmin denial or access because other policies, helper behavior, grants, ownership, RLS bypass attributes and deployed state are not established.

The later lockdown artifact also names admin in its broad update branch and editor in its Draft-only branch. It does not expressly define SuperAdmin inheritance.

Decision: do not rewrite policy SQL or infer intended inheritance. Record the role semantics as **UNDECIDED** until an owner-approved role-action specification exists.

## 4. Provenance and evidence status

| Evidence item | Status | Closure requirement |
|---|---|---|
| Four named migration artifacts | FETCHED — branch-pinned | Preserve blob SHA and reviewed source |
| Original 2026-11-29 direct-change SQL | MISSING FROM STUB | Recover attributable original SQL/change record |
| Authoritative user_roles DDL | UNKNOWN | Locate exact branch file and history |
| Complete user_roles INSERT/UPDATE/DELETE policies | UNKNOWN | Exhaustive branch-source inventory; live catalog only under separately approved conditions |
| private.is_superadmin() definition | UNKNOWN | Exact function DDL and blob SHA |
| Function owner/security mode/search_path/EXECUTE ACL | UNKNOWN | Full source and privilege evidence |
| Schema/table GRANT and REVOKE history | UNKNOWN | Versioned SQL and attributable deployment mapping |
| Whether reviewed SQL was applied | UNKNOWN | Deployment/change record; repository presence is insufficient |
| Effective deployed policy/grant state | NOT VERIFIED | Separate owner-authorized, synthetic-only evidence process |

## 5. Required governance decisions

1. Owner must approve an explicit role/action matrix for Editor, Admin and SuperAdmin before any implementation decision.
2. The header-vs-predicate mismatch in the 2026-12-01 artifact must be resolved in source documentation through a separately reviewed change.
3. Missing historical direct-change SQL must not be reconstructed from policy names, UI behavior, or memory.
4. Every future evidence record must identify repository, branch/ref, path, blob SHA, retrieval date, reviewer, and whether it is source evidence or deployed-state evidence.
5. A fetched file list must never be described as exhaustive unless a complete, non-truncated branch tree or equivalent authoritative inventory has actually been obtained.

## 6. Security boundary and gate

- Production ref kpqvmfmcbhqdkhukknfk: **EXCLUDED — DO NOT ACCESS**.
- Staging ref nacgwurchpnqdjrnmbaj: not accessed; synthetic-only assurance remains unconfirmed.
- No database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, active security tests, or synthetic writes.
- No identities or PII inspected.
- No tests, build, lint, type-check, or live environment checks executed.

**Security gate: NO-GO / SECURITY HOLD.** Repository source presence does not prove deployed state. Unknown, unavailable, blocked, and untested evidence is not a pass.

## 7. Next milestone

**M31.4.103 — Role Semantics Conflict Decision Record & SQL Provenance Gap Closure Plan**

Continue repository-only review of available branch-pinned evidence, formalize the owner decision required for SuperAdmin inheritance, and maintain separate status for source facts, intended policy, and deployed-state evidence. Do not change SQL or configuration.
