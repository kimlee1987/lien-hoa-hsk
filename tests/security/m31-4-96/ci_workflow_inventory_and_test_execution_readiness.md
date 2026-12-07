# M31.4.96 — CI Workflow Inventory & Test Execution Readiness

**Status:** PARTIAL PASS — complete workflow-directory inventory was obtained from the security branch tree and all five workflow files were read; Node guard-test CI wiring is absent from the inspected workflows. No workflow was changed and no workflow/test was executed.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Repository-only, read-only inventory and documentation commit. No live environment access, database/Auth changes, migration, provisioning, secrets retrieval, active security test, deployment, merge, publishing, or Production access.

## 1. Repository and branch snapshot
- Repository: `kimlee1987/lien-hoa-hsk`
- Compared `main...test/m31-4-4-rls-isolated`: diverged, 204 commits ahead and 13 behind at review time.
- Recursive Git tree API response: 220 blobs, `truncated=false`.
- Workflow directory contained exactly five YAML files at this snapshot; each was fetched from the security branch.
- `package.json` scripts: `dev`, `build`, `start`, `lint`. No `test` or `typecheck` script.
- The recursive tree was complete according to GitHub's `truncated=false` response. Code search results were empty, but GitHub code search indexes the default branch; therefore empty search results are not evidence of no call sites on this non-default security branch.

## 2. Complete workflow inventory (security branch snapshot)

| Workflow | Trigger / path scope | Job behavior observed | Relevance |
|---|---|---|---|
| `.github/workflows/ci.yml` | Push to `main`; PR targeting `main`; no path filter | Node 20, `npm install`, `npm run lint`, `npm run build` | General quality workflow; no explicit security-branch push trigger, no `node --test`, no dedicated typecheck |
| `m31-4-5-postgres-harness.yml` | Push to security branch with `tests/security/m31-4-4/**` or workflow file; manual dispatch | Disposable PostgreSQL 16 setup, SQL policy/role/anon tests and assertions | SQL harness only; does not include M31.4.91/92 Node tests |
| `m31-4-11-remediation-regression.yml` | Manual dispatch; security-branch push scoped to M31.4.11/setup/workflow paths | Disposable PostgreSQL 16 remediation, catalog/behavior assertions, rollback | SQL regression; no Node guard tests |
| `m31-4-13-grant-regression.yml` | Manual dispatch; security-branch push scoped to M31.4.13/setup/workflow paths | Disposable PostgreSQL 16 grant/role matrix and rollback assertions | SQL grant regression; no Node guard tests |
| `m31-4-20-trigger-function-regression.yml` | Manual dispatch; security-branch push scoped to M31.4.19/20/workflow paths | Disposable PostgreSQL 16 trigger/function assertions and rollback | SQL trigger/function regression; no Node guard tests |

All five files were fetched and read. The specialized PostgreSQL workflows use disposable CI service containers in their YAML definitions; this inventory is not a claim that a workflow run succeeded or that any live Staging test occurred.

## 3. Guard-test wiring assessment

Test source files:
- `tests/security/m31-4-91/environment-guard.test.mjs`
- `tests/security/m31-4-92/supabase-runtime-config.test.mjs`

Findings:
1. Neither file is referenced by any of the five workflow bodies inspected.
2. No inspected workflow contains a `node --test` invocation.
3. General `ci.yml` runs lint and build only, and triggers on `main` pushes and PRs targeting `main`; its YAML does not directly run for a push to the security branch.
4. The M31.4.5 workflow path filter is limited to M31.4.4 SQL harness files and itself.
5. The other three specialized workflows run SQL regression suites for their respective milestones, not the M31.4.91/92 Node tests.

**Conclusion:** Missing Node guard-test wiring is confirmed across the complete five-file workflow directory snapshot on this branch. This conclusion is bounded to those inspected files and their declared triggers/steps. It does not establish whether a remote external CI system or a later workflow added after this snapshot executes the tests.

## 4. Test execution readiness

| Prerequisite | Observed state | Decision |
|---|---|---|
| Node test files exist | Established by prior direct fetches M31.4.91/92 | Source exists |
| Dedicated npm test script | Absent from fetched package manifest | Gap |
| CI workflow invokes Node tests | Not present in five inspected workflows | Gap confirmed |
| CI workflow runs on security-branch push for Node tests | No matching workflow trigger found | Gap confirmed |
| Isolated no-credentials test design | Can be implemented as repository-only workflow change after review | Proposed, not implemented |
| Test run result | No workflow dispatch or test execution performed | NOT TESTED |
| Build/lint/typecheck result in this milestone | Not run | NOT TESTED |

## 5. Recommended change package (not executed)
A separately reviewed, minimal workflow change could:
- Add a dedicated Node 20 workflow triggered by push to `test/m31-4-4-rls-isolated` with path filters for `lib/security/**`, `tests/security/m31-4-91/**`, `tests/security/m31-4-92/**`, and its own workflow file; allow manual dispatch.
- Run only `node --test tests/security/m31-4-91/environment-guard.test.mjs tests/security/m31-4-92/supabase-runtime-config.test.mjs`.
- Avoid Supabase credentials, network access, project refs, external services and database connections.
- Use `npm ci` only if a tracked lockfile is confirmed on the branch; this review did not establish one. Otherwise select a deterministic dependency-install approach in a separate change review.
- Record the Node version and exact commit in CI output.
- Keep this Node unit-test workflow distinct from the disposable PostgreSQL SQL harness and from any live Staging security validation.

This recommendation is not a workflow implementation or approval to run tests.

## 6. Branch inventory and search limitations
- The recursive tree returned 220 blobs with no truncation, supporting a complete workflow-directory listing for the reviewed branch snapshot.
- Five workflow YAMLs were individually fetched and inspected.
- GitHub code search queries for Supabase constructors/imports returned no results; the search API is documented as searching the default branch. Those empty results are not used to claim that the security branch has no other Supabase call sites.
- The next call-site closure step should use recursive tree blobs plus a complete content retrieval/static scan of source files on this exact branch, or an appropriately scoped branch-aware code-search mechanism.

## 7. Security boundary
- Production project ref `kpqvmfmcbhqdkhukknfk` was not accessed and remains excluded.
- Staging project ref `nacgwurchpnqdjrnmbaj` was not accessed or reconfirmed.
- Synthetic-only assurance remains unconfirmed; no identities or PII were inspected.
- No live read-only checks, active security tests, test workflow dispatch, database writes, migrations, Auth/account changes, remediation, configuration changes, deployment, merge, publishing, or provisioning occurred.
- Staging authorization remains pending.

## 8. Milestone decision
**M31.4.96 RESULT: PARTIAL PASS — FIVE WORKFLOWS INVENTORIED AND READ; NONE WIRES M31.4.91/92 NODE GUARD TESTS; NO TEST OR BUILD WAS RUN.**

Security Gate remains **NO-GO / SECURITY HOLD**. Do not label unexecuted tests as passing.
