# M31.4.95 — Supabase Client Call-site Inventory & CI Test Wiring Review

**Status:** PARTIAL PASS — canonical browser/server factory source was rechecked and one CI path-filter gap is evidenced; repository-wide call-site closure remains UNKNOWN.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Read-only GitHub repository review and documentation commit only. No code/config changes, test execution, live environment access, database/Auth changes, provisioning, secrets retrieval, deployment, merge, publishing, or Production access.

## 1. Repository state
- Repository: `kimlee1987/lien-hoa-hsk`; default branch: `main`.
- Security branch exists: `test/m31-4-4-rls-isolated`.
- Latest commit observed at review time: `1aa7709d2fd42adadff6d2e50ce2f3254825dbad` (README grammar fallback note).
- Branch comparison: `main...${branch}` reports diverged, 203 commits ahead and 13 behind. This is a point-in-time GitHub comparison; no integration action was taken.
- `package.json` scripts: `dev`, `build`, `start`, `lint`. No dedicated `test` or `typecheck` script is declared in the fetched manifest.

## 2. Canonical factory source recheck
Fetched current branch versions:
- `lib/supabase/client.ts`, blob `ea67ddcafdf0d28c95ca4c0e06e4148fbd50a024`: imports `resolveSupabaseClientConfig`, invokes it before `createBrowserClient`.
- `lib/supabase/server.ts`, blob `41b5ef84b04d73673c8503d2e48cfcdb8eb40da5`: invokes the same resolver before awaiting cookies and calling `createServerClient`.
This confirms only these two canonical factory files. It does not establish that every app call site uses them.

## 3. Repository-wide call-site inventory limitation
The available repository operations in this review exposed file fetch and branch/commit comparison but not a complete recursive tree or code-search result. Therefore no exhaustive claim is made for:
- `createBrowserClient`, `createServerClient`, direct `createClient` constructors;
- imports of `@supabase/supabase-js` or `@supabase/ssr`;
- middleware, route handlers, server actions, admin utilities, scripts, tests and edge functions.
**Result: UNKNOWN — exhaustive call-site inventory not obtained.** Do not infer absence from unavailable search results.

## 4. CI workflow wiring finding
Fetched `.github/workflows/m31-4-5-postgres-harness.yml`, blob `f56c1ce9e96f707207ca86b181f0e95205d62560`.
Observed trigger path filters:
- `tests/security/m31-4-4/**`
- `.github/workflows/m31-4-5-postgres-harness.yml`

The workflow runs disposable PostgreSQL SQL scripts from `tests/security/m31-4-4/**`. Its path filter does **not** include the later Node test files `tests/security/m31-4-91/environment-guard.test.mjs` and `tests/security/m31-4-92/supabase-runtime-config.test.mjs`. The fetched workflow body also contains no `node --test` step for those files.

This is a confirmed gap in this specific workflow's declared trigger/steps, not proof that no other workflow runs these tests. A complete workflow inventory was not available in this review.

## 5. CI and quality gate state
| Control | Evidence | Status |
|---|---|---|
| Browser factory calls shared resolver | Direct source | PASS — source only |
| Server factory calls shared resolver | Direct source | PASS — source only |
| Every app call site uses canonical factories | No complete tree/code search | UNKNOWN |
| M31.4.91/92 run in fetched M31.4.5 workflow | Not present in its path filter/steps | GAP CONFIRMED |
| Another workflow executes M31.4.91/92 | Full workflow inventory unavailable | UNKNOWN |
| Dedicated test script in package manifest | Absent in fetched manifest | GAP |
| Dedicated typecheck script in package manifest | Absent in fetched manifest | GAP |
| Test/build/lint execution in this milestone | Not run | NOT TESTED |

## 6. Recommended safe follow-up (not executed)
1. Obtain a complete repository tree/code search for Supabase constructors/imports and classify every result by runtime boundary.
2. Obtain the complete `.github/workflows` listing and inspect all workflows for M31.4.91/92 references.
3. In a separately reviewed code change, add an isolated Node test workflow trigger for the test files and a package script only after verifying the project Node version and CI conventions.
4. Run tests only in an authorized, isolated repository CI context with no Supabase credentials or external services; distinguish this from Staging security testing.
5. Add mocked-constructor tests proving invalid config prevents browser/server constructor invocation.

## 7. Security boundary and decision
- Production ref `kpqvmfmcbhqdkhukknfk` remains excluded and was not accessed.
- Staging ref `nacgwurchpnqdjrnmbaj` was not accessed or reconfirmed.
- Synthetic-only assurance remains unconfirmed; no identities or PII were inspected.
- No live checks, tests, database writes, migrations, Auth/account changes, remediation, configuration changes, deployment, merge, or publishing occurred.
- Owner authorization for Staging testing remains pending.

**M31.4.95 RESULT: PARTIAL PASS — TWO CANONICAL FACTORIES ARE SOURCE-TRACED; A TEST-WIRING GAP EXISTS IN THE FETCHED M31.4.5 WORKFLOW; REPOSITORY-WIDE FACTORY CLOSURE AND OTHER WORKFLOW COVERAGE REMAIN UNKNOWN.**

Security Gate remains **NO-GO / SECURITY HOLD**.