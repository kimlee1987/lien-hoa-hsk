# M31.4.109 — Branch-Pinned Privileged Entry-Point, RPC/Trigger Call-Graph Search Scope & Evidence Plan

**Status:** PARTIAL PASS — branch provenance reconciled; call-graph closure remains incomplete.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Verified prior milestone commit:** `0c1ea4fc6a75bdf1c5ce8e42e5834328e1f9b477`
**Prior milestone:** M31.4.108
**Scope:** GitHub branch-pinned document/commit verification and definition of a bounded source-search protocol. No live environment access, SQL execution, tests, identity lookup, or remediation.

## 1. Branch and evidence reconciliation

The named branch exists. The M31.4.108 document was fetched directly from that branch and returned blob SHA `5b3da6c50aa0ac37fe6d8f2ff8d5b4e279d3ae67`.

The M31.4.108 commit was independently fetched by full SHA:
- Commit: `0c1ea4fc6a75bdf1c5ce8e42e5834328e1f9b477`
- Message: `docs(security): add M31.4.108 enforcement and audit evidence matrix`
- Canonical commit: https://github.com/kimlee1987/lien-hoa-hsk/commit/0c1ea4fc6a75bdf1c5ce8e42e5834328e1f9b477

The M31.4.108 document records its **reviewed branch head** as M31.4.107 commit `235cf91f763f5f0a46727c6611ebb53e3a8db748`. This is a review-time baseline, not a claim that the branch remained at that SHA after the M31.4.108 documentation commit. The compare operation currently reports the security branch as diverged from `main`, **219 commits ahead and 13 behind**. No merge, rebase, reset, or synchronization was performed.

A direct fetch of the proposed M31.4.109 path before creation returned NOT_FOUND. Therefore this milestone is the next sequential documentation artifact in the observed branch state.

## 2. Source evidence carried forward

The M31.4.108 record identifies these source blobs:
- `app/superadmin/users/page.tsx`: `4cf5689a186bc3712dd73b48894077f05dbde1cf`
- `components/SuperAdminGuard.tsx`: `0bd68f4fcc64a713f91eff144db257fc76f566ba`
- `lib/supabase/server.ts`: `41b5ef84b04d73673c8503d2e48cfcdb8eb40da5`
- `app/auth/callback/route.ts`: `4da3ebae70fc4f867436310b6981173bbddb2654`
- `app/superadmin/audit/page.tsx`: `de3e84691c26db57556c6434268aafd9fcaa2c53`

These references are carried forward as evidence recorded by M31.4.108. They are not represented here as a fresh exhaustive re-read of every source file.

## 3. Call-graph closure status

| Search domain | Required source-level coverage | Status |
|---|---|---|
| Role table references | All references to `user_roles`, including aliases and shared data-access helpers | OPEN |
| Mutation verbs | `insert`, `upsert`, `update`, `delete` and wrapped helper calls | OPEN |
| RPC invocation | `.rpc(` and typed/wrapped RPC helpers | OPEN |
| Database functions | Function definitions and invocation sites in repository SQL | OPEN |
| Triggers | Trigger definitions, attached tables, and invoked functions | OPEN |
| Server entry points | Route handlers, server actions, API handlers, middleware and jobs | OPEN |
| Indirect call paths | Imports/re-exports and shared service modules leading to privileged writes | OPEN |
| Audit paths | Event creation, storage, read access, retention and integrity | OPEN |

**Important limitation:** The GitHub code-search connector searches the default branch, not an arbitrary named branch. Search results from that facility cannot be treated as security-branch evidence. This run therefore does not claim that the call graph is complete or that no additional path exists.

## 4. Required branch-pinned search procedure

For the next source inventory pass, use only source objects resolved from the exact security branch or its immutable commit SHA:

1. Obtain the recursive Git tree for the pinned branch commit; record tree SHA, entry count and truncation flag.
2. Enumerate candidate source files by path, including application routes, server actions, libraries, middleware, SQL, scripts and generated/configuration entry points where relevant.
3. Fetch candidate files by exact branch ref or immutable commit SHA; record blob SHA for each file actually inspected.
4. Search the fetched source locally for table identifiers, mutation verbs, RPC calls, trigger/function names and imports/re-exports.
5. Follow call edges manually and record source location, caller, callee, authorization check, data client, and evidence boundary.
6. Mark every uninspected file, dynamic dispatch, generated artifact, external dependency and unresolved edge as OPEN or UNKNOWN.
7. Do not use absence from a partial search result as proof of absence from the repository.
8. Do not execute SQL, tests, migrations, scripts, or application code as part of this static inventory.

## 5. Evidence record template

Each confirmed call path must capture:

| Field | Required value |
|---|---|
| Path ID | Stable identifier |
| Source file | Exact repository path |
| Blob SHA | SHA returned by branch-pinned fetch |
| Source location | Function/component and line range where available |
| Entry point | UI, route, action, job, RPC or trigger |
| Operation | SELECT/INSERT/UPSERT/UPDATE/DELETE/RPC |
| Target | Table/function/resource |
| Client context | Browser, SSR/session, service role, unknown |
| Authorization | Exact source predicate or UNKNOWN |
| RLS dependency | Source artifact reference; deployed state separate |
| Audit | Event path and evidence, or UNKNOWN |
| Reachability | Direct, indirect, dynamic, unresolved |
| Review status | VERIFIED SOURCE / PARTIAL / OPEN / UNKNOWN / NOT TESTED |

Do not include user identities, credentials, tokens, or personal data in the inventory.

## 6. Findings and closure criteria

- **M109-01 — Branch provenance:** M31.4.108 commit and document blob are independently fetchable from GitHub; review-time branch head is distinguished from later documentation commit.
- **M109-02 — Search limitation:** Default-branch code search cannot establish security-branch completeness.
- **M109-03 — Call graph:** Full role mutation/RPC/trigger call graph remains OPEN pending recursive tree and branch-pinned file retrieval.
- **M109-04 — Authorization:** Server-side authorization and effective RLS remain unverified.
- **M109-05 — Audit:** Audit backend and immutable event evidence remain OPEN.

Closure requires a complete, non-truncated tree snapshot, branch-pinned retrieval of all relevant candidate files, documented search coverage, resolved or explicitly open call edges, and independent review. Even then, source review alone does not prove deployed runtime behavior.

## 7. Security boundary and gate

**NO-GO / SECURITY HOLD.**

No access to Production project `kpqvmfmcbhqdkhukknfk` or Staging project `nacgwurchpnqdjrnmbaj` was performed. No identities or PII were queried. No SQL, migration, database write, Auth/account change, provisioning, secret retrieval, deployment, merge, publishing, active test, or remediation was performed.

Staging synthetic-only assurance remains unconfirmed. Live read-only checks and tests remain blocked until the owner supplies exact project confirmation, synthetic-only assurance, test scope, execution window, operator, reviewer, and explicit permission. Remediation/configuration changes require separate approval.

## 8. Next milestone

**M31.4.110 — Recursive Tree Snapshot & Branch-Pinned Role/RPC/Trigger Candidate File Inventory**

Continue repository-only work by obtaining a complete recursive tree at the exact current security-branch commit, enumerating candidate files and recording branch-pinned blob identities. Do not infer exhaustive call-graph closure until every relevant candidate has been inspected.
