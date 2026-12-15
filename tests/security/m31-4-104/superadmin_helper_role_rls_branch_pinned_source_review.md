# M31.4.104 — Branch-Pinned SuperAdmin Helper & Role-RLS Source Review

**Status:** PARTIAL PASS — static repository evidence only. No database state or deployment was queried.
**Repository:** kimlee1987/lien-hoa-hsk
**Branch:** test/m31-4-4-rls-isolated
**Baseline commit:** c817185dc0ddd583a79cbce3267cf1fc10293152
**Prior milestone:** M31.4.103
**Scope:** Explicit branch recursive tree plus selected SQL blob retrieval. Documentation-only review.

## 1. Branch and inventory verification

The branch ref resolved to commit `c817185dc0ddd583a79cbce3267cf1fc10293152`, whose parent is `fffa4afb2d3324d9b96d951b8e41548748605350` (M31.4.102). Recursive Git tree retrieval for that commit returned 372 entries with `truncated=false`.

Relevant branch-pinned artifacts:

| Path | Blob SHA | Size |
|---|---|---:|
| `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` | 1,985 |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | 5,087 |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | 5,833 |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | 6,583 |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | 230 |

The inventory is complete for the returned recursive tree listing, not a claim that every SQL artifact was semantically reviewed.

## 2. Newly located helper and role-RLS artifact

The file `docs/superadmin-role-rls.sql` contains a complete SQL proposal/artifact with these elements:

- Extends the `public.user_roles.role` CHECK constraint to `admin`, `editor`, `teacher`, and `superadmin`.
- Creates schema `private`, revokes schema privileges from `public` and `anon`, and grants schema USAGE to `authenticated`.
- Defines `private.is_superadmin()` as SQL, STABLE, SECURITY DEFINER, with `search_path=''`.
- Function body checks for a row in `public.user_roles` where `user_id=(select auth.uid())` and `role='superadmin'`.
- Revokes function execution from `public` and `anon`; grants EXECUTE to `authenticated`.
- Defines SELECT and INSERT policies on `user_roles` using the helper.
- Defines a DELETE policy that requires the caller to be SuperAdmin, excludes rows whose role is `superadmin`, and excludes the caller's own row.
- Grants table SELECT, INSERT, and DELETE to `authenticated`.

### Critical provenance limitation

The file header states that the SQL was applied remotely to Supabase project ref `kpqvmfmcbhqdkhukknfk` through migrations named `superadmin_role_and_rls` and `superadmin_rls_helper`.

That is a repository-file assertion only. This review did **not** access, query, authenticate to, or verify that project. The named migrations were not found among the 13 files under `supabase/migrations/` in this branch tree. This does not prove they do not exist in remote migration history or elsewhere.

Production remains strictly excluded. No attempt was made to verify the header's assertion.

## 3. Static role-policy observations

| Operation | Predicate in the located SQL artifact | Static interpretation |
|---|---|---|
| SELECT | `private.is_superadmin()` | SuperAdmin read-all policy; other SELECT policies may compose with it. |
| INSERT | `private.is_superadmin()` | Only caller identity is checked; the proposed policy does not restrict which role value may be inserted. |
| UPDATE | No UPDATE policy in this artifact | This artifact alone supplies no UPDATE policy. Other policies may exist. |
| DELETE | SuperAdmin AND target role is not SuperAdmin AND target user is not caller | Protects SuperAdmin rows and caller's own row under this policy predicate. |

Important caveats:

1. PostgreSQL RLS policies are permissive by default unless declared restrictive; multiple applicable permissive policies can combine with OR. A single artifact cannot establish the effective policy set.
2. Table GRANTs are separate from RLS policies. The artifact grants SELECT/INSERT/DELETE but does not grant UPDATE in its final GRANT statement.
3. The role CHECK constraint includes `superadmin`; combined with the INSERT policy predicate, the static SQL does not show an explicit restriction preventing an existing SuperAdmin from inserting another SuperAdmin role row.
4. No uniqueness constraint, foreign key, table ownership, FORCE ROW LEVEL SECURITY setting, or other role-management policy is established by this file.
5. The function's SECURITY DEFINER, empty search_path, and EXECUTE grant are visible in source; actual owner, deployed definition, dependency ownership, and effective privileges remain unknown.
6. The helper reads `public.user_roles`. Its safety depends on table/function ownership and grants not established by this artifact.

These are source-level observations and review questions, not verified exploit paths or claims about a live database.

## 4. Relationship to the December 1 CMS policies

The SELECT consolidation migration grants authenticated CMS readers access to Published content or rows where the caller has `admin` or `editor` in `user_roles`. It separately uses `private.is_superadmin()` for self-or-SuperAdmin reads of `user_roles`, subscriptions, and subscription events.

The editor/publish migration's CMS INSERT/UPDATE predicates explicitly check `admin` and `editor`; they do not call `private.is_superadmin()` in those predicates. The lockdown migration also explicitly checks `admin` and `editor` for CMS UPDATE.

Therefore the repository contains a separate SuperAdmin helper/role-management artifact, but the reviewed CMS predicates do not explicitly demonstrate SuperAdmin inheritance for publication. Do not infer whether another policy or deployed artifact changes the outcome.

## 5. Evidence and decision register

| Item | Status |
|---|---|
| Helper definition present in repository | CONFIRMED — branch-pinned source |
| SECURITY DEFINER / STABLE / empty search_path in source | CONFIRMED — source only |
| Function owner and deployed privileges | UNKNOWN |
| User_roles role CHECK in artifact | CONFIRMED — source only |
| User_roles SELECT/INSERT/DELETE policies in artifact | CONFIRMED — source only |
| User_roles UPDATE policy in this artifact | NOT PRESENT |
| Table grants in artifact | SELECT, INSERT, DELETE only |
| INSERT restriction on target role | NOT PRESENT in this policy predicate |
| Named remote migration provenance | ASSERTED BY FILE HEADER; NOT VERIFIED |
| Production effective state | EXCLUDED / NOT QUERIED |
| Staging effective state | NOT QUERIED |
| Effective RLS policy composition | UNKNOWN / NOT TESTED |

Owner decisions still required before any remediation proposal: whether SuperAdmin may create another SuperAdmin; whether SuperAdmin inherits CMS publication rights; and which trusted process is authorized to grant/revoke SuperAdmin status. This document does not choose those policies.

## 6. Security boundaries and gate

- No Production access or query.
- No Staging access or query; synthetic-only assurance remains unconfirmed.
- No identity/PII inspection.
- No SQL execution, migration, database write, Auth/account change, provisioning, secrets retrieval, deployment, merge, or active security test.
- No remediation/configuration change.

**Security gate: NO-GO / SECURITY HOLD.** Source review is not runtime verification or security acceptance.

## 7. Next milestone

**M31.4.105 — SuperAdmin Role-Grant Governance & Cross-Policy Composition Decision Package**

Continue with repository-only review of role-management UI/server pathways, available constraints/indexes and all policy artifacts. Produce a least-privilege decision matrix and approval/evidence checklist; do not implement changes or query live environments.
