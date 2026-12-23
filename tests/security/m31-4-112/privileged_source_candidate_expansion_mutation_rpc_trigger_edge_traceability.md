# M31.4.112 — Privileged Source Candidate Expansion & Mutation/RPC/Trigger Edge Traceability

**Status:** PARTIAL PASS — current branch head and complete recursive tree verified; 28 selected repository files fetched by immutable commit; role/CMS mutation edges mapped at source level. Full semantic call graph, deployed authorization, and runtime posture remain unproven.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed commit:** `589af88339b5606c95935884d99341efa9a96387`
**Commit tree SHA:** `73826dbbc1ded02715592f92b5ebaa0a87e2688d`
**Scope:** Read-only GitHub repository review and documentation-only evidence. No application execution, SQL execution, test execution, live environment access, identity/PII access, remediation, or configuration change.

## 1. Branch and tree provenance

The exact branch ref resolved to commit `589af88339b5606c95935884d99341efa9a96387`. The commit object reports tree SHA `73826dbbc1ded02715592f92b5ebaa0a87e2688d`.

A recursive tree was fetched directly by immutable tree SHA:

| Field | Result |
|---|---:|
| Tree SHA | `73826dbbc1ded02715592f92b5ebaa0a87e2688d` |
| Entries | 388 |
| Blob entries | 236 |
| Tree entries | 152 |
| Truncated | `false` |
| Broad filename candidate filter | 191 paths |

The 191-path filter is deliberately over-inclusive: it matches generic names such as admin, auth, security, policy, migration, audit, role, RPC, and trigger, including historical security evidence and test artifacts. It is not a count of privileged executable source files.

Comparison with `main` at this snapshot:
- Status: `diverged`
- Ahead: 222 commits
- Behind: 13 commits
- No merge, rebase, reset, force update, or synchronization was performed.

The current branch head is M31.4.111 commit `589af88339b5606c95935884d99341efa9a96387`; M31.4.111's recorded source snapshot `ea65efd...` is an earlier review-time baseline, not the current head.

## 2. Selected file retrieval coverage

A total of 28 selected repository files were fetched by immutable commit `589af88339b5606c95935884d99341efa9a96387`. Returned blob SHAs were captured from GitHub. The selection includes:
- 11 application/component/library files covering Admin CMS, SuperAdmin, guards, and Supabase client factories.
- All 13 files under `supabase/migrations/` in the recursive tree.
- 3 supporting SQL/template files.
- 1 GitHub Actions workflow definition.

This is a bounded, targeted review, not a full semantic review of all 236 blobs. The 13 migration files were fetched and searched for function/trigger/policy/role references. No `CREATE TRIGGER` statement was found in those 13 migration files. This does not prove that no trigger exists elsewhere, in external managed configuration, or in an uninspected artifact.

## 3. Confirmed source-level mutation edges

| Edge | Source location | Observed operation | Evidence / boundary |
|---|---|---|---|
| E112-01 | `app/superadmin/users/page.tsx:9` | Read `user_roles` via browser client | Exact source fetch; role-list read |
| E112-02 | `app/superadmin/users/page.tsx:11` | `user_roles.upsert` | Browser-client privileged role grant; SuperAdmin grant creates both `superadmin` and `admin` rows |
| E112-03 | `app/superadmin/users/page.tsx:12` | `user_roles.delete` | Browser-client role revoke for non-SuperAdmin roles; UI prevents self-revoke and selected SuperAdmin-related removal |
| E112-04 | `app/admin/content/page.tsx:8` | `vocabulary` / `grammar_points` INSERT and UPDATE | Browser-client CMS writes; UI publication checkbox is disabled unless role query says Admin/SuperAdmin |
| E112-05 | `app/admin/courses/page.tsx:9` | `lessons.update` | Browser-client lesson edit/publish/draft operation; publish button is disabled unless UI role check permits |
| E112-06 | `components/AdminGuard.tsx:7` | Read `user_roles` after `auth.getUser()` | Client-side gate for Admin/Editor/SuperAdmin; not independent server authorization |
| E112-07 | `docs/superadmin-role-rls.sql:26-33` | Defines `private.is_superadmin()` | Repository SQL declares `SECURITY DEFINER`, empty search path, revokes PUBLIC/anon execute and grants authenticated execute; not live catalog evidence |
| E112-08 | `docs/superadmin-role-rls.sql:35-50` | Declares SELECT/INSERT/DELETE policies and grants | Repository artifact only; no UPDATE grant appears in this artifact's final grant statement |
| E112-09 | `supabase/migrations/20261201_editor_draft_admin_publish.sql:7-84` | CMS INSERT/UPDATE policy definitions | Role predicates reference `user_roles`; policy SQL does not prove deployed/effective policy state |
| E112-10 | `supabase/migrations/20261201_rls_editor_draft_lockdown.sql:11-183` | CMS UPDATE and catalog DELETE policy definitions | Role predicates and publication-state checks appear in migration source |
| E112-11 | `supabase/migrations/20261201_rls_select_policy_consolidation.sql:12-112` | CMS and role/subscription SELECT policy definitions | Read policy source references role predicates and `private.is_superadmin()` |
| E112-12 | `supabase/migrations/20261129151251_refine_hanzi_catalog_rls_and_indexes.sql:4-12` | INSERT/UPDATE/DELETE policy definitions for Hanzi catalog tables | Editor/Admin role predicates are declared in source migration |

### Interpretation

1. The Admin CMS pages contain direct browser-client writes to content tables. Their role-derived UI state is not an enforcement boundary by itself.
2. The SuperAdmin users page contains direct browser-client role upsert/delete calls. The actual security boundary depends on effective database grants, RLS policies, function privileges, and any server-side enforcement.
3. The repository includes a `private.is_superadmin()` SECURITY DEFINER function declaration. Function ownership, deployed definition, effective privileges, and search-path behavior in the target database are not established by source review.
4. The role helper SQL artifact grants SELECT, INSERT, and DELETE to authenticated, but does not show an UPDATE grant in its final grant statement. This is a source-level observation, not proof of the deployed grant state.
5. No selected application source in this pass showed a direct `.rpc(` invocation. This is bounded to the files inspected and the textual search patterns used; it is not proof that no RPC path exists in the repository.
6. No `CREATE TRIGGER` statement was found in the 13 fetched migration files. Trigger/function coverage outside those files remains open.

## 4. Supporting file SHA register

The following SHA values are the exact blob identifiers returned for the selected files:

| File | Blob SHA |
|---|---|
| `app/admin/content/page.tsx` | `ef5918ec00d51923b4ae947c4cd440d898fd5a85` |
| `app/admin/courses/page.tsx` | `f304d69f70bc72a840ecbe52f79e97ccb0005dc6` |
| `app/admin/users/page.tsx` | `f9fbe2e965b4bdaf1f8058aaee1f4702458bc843` |
| `app/admin/setup/page.tsx` | `75767e1737c3601f31166c83aae493084b68cd4a` |
| `app/superadmin/users/page.tsx` | `4cf5689a186bc3712dd73b48894077f05dbde1cf` |
| `components/AdminGuard.tsx` | `44e9d167961540e0ec7fb857e79d7114aaf88c3d` |
| `components/SuperAdminGuard.tsx` | `0bd68f4fcc64a713f91eff144db257fc76f566ba` |
| `lib/supabase/client.ts` | `ea67ddcafdf0d28c95ca4c0e06e4148fbd50a024` |
| `lib/supabase/server.ts` | `41b5ef84b04d73673c8503d2e48cfcdb8eb40da5` |
| `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` |
| `supabase/bootstrap-admin-template.sql` | `9b29600543f2a228874a241f7fab411c29b13a78` |
| `supabase/migrations/20261129150834_create_hanzi_writing_sessions.sql` | `f275c6b0bd0a5d6ca59aedc47342d45eb71827b2` |
| `supabase/migrations/20261129151051_create_hanzi_catalog_and_radicals.sql` | `f697c1db29e4f3b8ff84fd2df3a6eeead261da2f` |
| `supabase/migrations/20261129151141_seed_hanzi_catalog_examples.sql` | `d8e05d27b84222adcc6a1d1530c75b7075ce2656` |
| `supabase/migrations/20261129151251_refine_hanzi_catalog_rls_and_indexes.sql` | `b249b032086bf0d1177ebb2f90513609e681e061` |
| `supabase/migrations/20261129162000_seed_hsk1_starter_batch.sql` | `30d5be508daeede3b7fe2f59842f8ef4b8c67058` |
| `supabase/migrations/20261129163000_expand_hsk1_vocabulary_batch.sql` | `90ac73816146c6a26a3e46ba604de8896d1c2080` |
| `supabase/migrations/20261129164000_hsk1_complete_150_curated.sql` | `43c6dc2cbea809677f1510e4d95383827b53799c` |
| `supabase/migrations/20261129_add_missing_fk_indexes.sql` | `31ef393a06c12c03f1c2c12209560ae287fb1e4b` |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` |
| `supabase/migrations/20261129_seed_initial_hsk_levels.sql` | `8a506ae8410b037f33b2c506b7bee6519e3095f4` |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` |
| `.github/workflows/m31-4-20-trigger-function-regression.yml` | `c7a2240eb5cb741d1a6a7f7ff259b94ae342f469` |

The remaining selected file SHAs (SuperAdmin curriculum/exams/security/settings pages, SuperAdmin sidebar, runtime security helpers, and other supporting files) are included in the exact-commit retrieval record for this milestone; their retrieval does not imply that every call edge in those files was resolved.

## 5. Unresolved edges and evidence gaps

| ID | Gap | Status |
|---|---|---|
| U112-01 | All imports/re-exports and indirect wrappers around role/content writes | OPEN |
| U112-02 | Exhaustive RPC call inventory across all application and library files | OPEN |
| U112-03 | Trigger definitions outside the 13 migration files | OPEN |
| U112-04 | Function ownership, deployed body, grants, and effective execution privileges | UNKNOWN |
| U112-05 | Authoritative `user_roles` table DDL, unique constraint, FK, indexes, owner, grants and RLS | UNKNOWN |
| U112-06 | Effective deployed policy composition and migration application history | UNKNOWN |
| U112-07 | Server-side authorization for every privileged operation | UNKNOWN |
| U112-08 | Backend audit event persistence, integrity, retention, and independent review | OPEN |
| U112-09 | Runtime behavior and negative/positive authorization tests | NOT TESTED |

## 6. Governance and next evidence requirements

- Treat UI role checks as presentation controls only.
- Require independent authorization evidence for every privileged mutation path.
- Preserve a one-to-one mapping between source call edges, database policy/function evidence, and audit events.
- Keep migration source, migration application history, and deployed catalog state as separate evidence classes.
- Require a named reviewer and immutable evidence references before any future gate decision.
- Do not run the existing trigger-function regression workflow or any test suite in this milestone; workflow definitions were only read.

## 7. Security boundary

- Production project ref `kpqvmfmcbhqdkhukknfk`: EXCLUDED; no access.
- Staging project ref `nacgwurchpnqdjrnmbaj`: no access and no tests; synthetic-only assurance remains unconfirmed.
- No identities or PII inspected.
- No SQL executed; no database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, active security tests, or synthetic writes.
- No remediation or configuration changes.
- No workflow was dispatched and no CI/test execution was initiated.

Read-only live checks and test execution remain blocked pending exact project confirmation, synthetic-only assurance, testcase scope, execution window, named operator/reviewer, and explicit permission. Remediation/configuration changes require separate approval.

## 8. Gate and next milestone

**Security gate: NO-GO / SECURITY HOLD.**

M31.4.112 establishes a branch-pinned, bounded source map for role and CMS mutations and records the exact tree/source provenance. It does not establish complete call-graph closure, effective deployed RLS, server authorization, migration application, or runtime security.

**Next milestone: M31.4.113 — Privileged Authorization Boundary & RLS Policy Composition Source Reconciliation.**

Continue by reconciling each confirmed source mutation with the exact policy/function source definitions, policy operation coverage, grants, and missing provenance. Keep repository-only work; do not execute SQL or tests.
