# M31.4.111 — Branch-Pinned Recursive Tree & Source Retrieval Coverage Register

**Status:** PARTIAL PASS — exact branch head, recursive tree, and bounded source fetches verified; complete privileged call graph and runtime security posture remain unproven.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Branch head at review:** `ea65efd5189982b78e15a14ebbb91f31f6ff2327`
**Commit tree SHA:** `e2f6b961a2dd8dd27f0e7efd6bf5ccfedb533a28`
**Scope:** Read-only Git object and source review; documentation-only output.

## 1. Branch-pinned provenance

Fetched the exact branch reference and confirmed its head commit:

- Branch: `test/m31-4-4-rls-isolated`
- Head commit: `ea65efd5189982b78e15a14ebbb91f31f6ff2327`
- Parent commit: `3c138e2b1cbcca7b80bb107cdf5f7baf5e9f2d83`
- Commit tree: `e2f6b961a2dd8dd27f0e7efd6bf5ccfedb533a28`
- GitHub reports branch protection disabled for this branch. This is repository metadata only; no settings were changed.

The recursive Git tree was retrieved directly by immutable tree SHA, rather than relying on default-branch code search.

## 2. Recursive tree result

| Field | Verified result |
|---|---:|
| Tree SHA | `e2f6b961a2dd8dd27f0e7efd6bf5ccfedb533a28` |
| Total entries (files + directories) | 386 |
| Blob entries | 235 |
| Tree entries | 151 |
| Truncated | `false` |
| Source snapshot commit | `ea65efd5189982b78e15a14ebbb91f31f6ff2327` |

This establishes a complete Git tree response for this exact commit. It does not establish that every file was fetched, semantically reviewed, or that every dynamic call edge has been resolved.

A broad candidate-name filter returned 183 paths. That count is intentionally not treated as a privileged-source count: the filter includes generic terms such as security, migration, audit, and role and therefore over-approximates the candidate set.

## 3. Exact-branch source retrieval checks

The following 12 files were fetched by the immutable branch-head commit. Each returned blob SHA matched the blob SHA recorded in the recursive tree.

| Path | Blob SHA | Result |
|---|---|---|
| `app/superadmin/users/page.tsx` | `4cf5689a186bc3712dd73b48894077f05dbde1cf` | MATCH |
| `app/superadmin/audit/page.tsx` | `de3e84691c26db57556c6434268aafd9fcaa2c53` | MATCH |
| `components/SuperAdminGuard.tsx` | `0bd68f4fcc64a713f91eff144db257fc76f566ba` | MATCH |
| `lib/supabase/server.ts` | `41b5ef84b04d73673c8503d2e48cfcdb8eb40da5` | MATCH |
| `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` | MATCH |
| `lib/security/environment-guard.mjs` | `6511e4b831c6502496d35cd7369e9b2d2fd9e922` | MATCH |
| `lib/security/supabase-runtime-config.mjs` | `d3148124fb9bff8deebf2f75dc6a3c9512d59994` | MATCH |
| `supabase/bootstrap-admin-template.sql` | `9b29600543f2a228874a241f7fab411c29b13a78` | MATCH |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | MATCH |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | MATCH |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | MATCH |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | MATCH |

A SHA match confirms that the fetched file corresponds to the blob referenced by this tree snapshot. It does not confirm that a migration was applied to any database.

## 4. Bounded source observations

- The SuperAdmin users page contains browser-client reads, role upsert, and role delete operations against `user_roles`.
- The SuperAdmin guard checks the current user and reads `user_roles` using the browser client; this is a UI guard, not independent proof of server-side enforcement.
- The server Supabase factory exists, but its existence alone does not prove that privileged mutations are routed through it or independently authorized.
- The audit page explicitly states that the audit table and event recorder are not connected.
- `docs/superadmin-role-rls.sql` contains the helper function and role policies previously reviewed; it remains a repository artifact, not live catalog evidence.
- The CMS migration artifacts contain policy definitions and comments describing direct project changes. Repository content is not deployment provenance.
- The SELECT consolidation migration defines policies for CMS reads and role/subscription reads. Effective policy composition still requires authoritative database evidence and is not inferred here.

## 5. Remaining coverage gaps

The following are still OPEN:

1. Exhaustive semantic inventory of all role mutations, aliases, wrappers, imports, re-exports, RPC calls, triggers, jobs, and indirect call paths.
2. Full line-level review of every candidate source file in the 386-entry tree.
3. Authoritative `user_roles` DDL, constraints, indexes, owner, grants, and RLS state.
4. Function ownership and effective privileges for `private.is_superadmin()`.
5. Migration application history and deployed policy provenance.
6. Server-side authorization for every privileged operation.
7. Backend audit persistence, integrity, retention, and independent reviewer access.
8. Effective deployed RLS and runtime behavior.

The 12-file fetch set is a bounded evidence sample, not an exhaustive review of all 235 blobs.

## 6. Security boundary

- Production project ref `kpqvmfmcbhqdkhukknfk`: EXCLUDED; no access.
- Staging project ref `nacgwurchpnqdjrnmbaj`: no access and no tests; synthetic-only assurance remains unconfirmed.
- No identities or PII inspected.
- No SQL executed; no database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, active security tests, or synthetic writes.
- No remediation or configuration changes.

Read-only live checks and test execution remain blocked pending exact project confirmation, synthetic-only assurance, testcase scope, execution window, named operator/reviewer, and explicit permission. Remediation requires separate approval.

## 7. Gate and next milestone

**Security gate: NO-GO / SECURITY HOLD.**

This milestone closes the recursive-tree retrieval blocker for the captured branch head and verifies 12 exact-commit file/blob correspondences. It does not close the complete call-graph, server authorization, audit, migration provenance, or effective-RLS gaps.

**Next milestone: M31.4.112 — Privileged Source Candidate Expansion & Mutation/RPC/Trigger Edge Traceability.**

Continue source-only work by enumerating remaining exact-tree candidates, fetching them by immutable commit, and recording each confirmed and unresolved edge. Do not execute SQL or tests.
