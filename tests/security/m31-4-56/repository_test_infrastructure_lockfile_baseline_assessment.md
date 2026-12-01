# M31.4.56 — Repository Test Infrastructure & Lockfile Baseline Assessment

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Reviewed baseline:** `1591de1c4cc5b2460550635b66dedfa3d40d1e36` (M31.4.55)  
**Review mode:** GitHub tree/file static inspection only; no local checkout/runtime.

## Status

**PARTIAL PASS — baseline assessment completed; SECURITY HOLD / NO-GO remains.**

## 1. Repository baseline findings

### Package manager and lockfile
- Root `package.json` declares npm-oriented scripts/dependencies.
- Static recursive tree at reviewed commit shows no `package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`, or Bun lockfile.
- CI uses `npm install`, not a deterministic frozen install.
- Lockfile absence means resolved transitive dependency versions are not pinned by a committed lock artifact at this baseline.
- Historical package-manager conventions were not conclusively established; no install/history reconstruction performed.

### Unit-test infrastructure
- No confirmed Vitest/Jest config, unit test script, or JavaScript/TypeScript unit test runner in the tree.
- `package.json` scripts remain `dev`, `build`, `start`, `lint`.
- No dedicated typecheck command.
- `tsconfig.json` strict/noEmit settings are known from earlier review, but typecheck not run.
- There is a substantial SQL security-test collection under `tests/security`; these are SQL assertions/harness scripts and design/evidence docs, not a general app-level TS unit-test infrastructure.

### Existing disposable PostgreSQL CI
- `.github/workflows/m31-4-5-postgres-harness.yml` starts PostgreSQL 16 as a disposable service, runs harness setup, applies test-only policy mirror and exact reviewed SQL, checks idempotency and role behavior.
- `m31-4-11-remediation-regression.yml` and other security regression workflows use disposable PostgreSQL with scoped test SQL and read-only workflow permissions.
- This is useful existing infrastructure for SQL regression testing but does not substitute for pure TypeScript unit tests or Next app CI.
- Workflows are scoped to security harness paths/branch and/or manual trigger; they do not establish routine app test coverage.

## 2. Dependency baseline (static inventory)

| Package/category | Baseline evidence | Assessment |
|---|---|---|
| Next.js | `^15.5.0` | Existing framework dependency |
| React / React DOM | `^19.1.0` | Existing runtime dependencies |
| TypeScript | `^5.8.0` | Existing compiler |
| ESLint | `^9.0.0` + Next config | Lint step already exists |
| Supabase SSR / JS | `^0.7.0` / `^2.57.0` | Existing app dependencies; unit tests should avoid importing |
| Vitest/Jest | Not present in package inventory | Candidate, not installed |
| Lockfile | No lock file in tree | Determinism gap |
| npm audit / secret scan | No standard app CI step observed | Not executed/implemented |

Versions above are declared ranges, not installed/resolved versions. No advisory conclusions are made.

## 3. Recommended baseline sequence (no changes made)

### B-56-01 — Lockfile establishment
1. Confirm npm convention and Node/npm versions from CI and repository history.
2. Review package.json dependency ranges and identify accidental/unnecessary packages.
3. Generate a lockfile in a controlled isolated checkout using the intended npm version.
4. Review the lockfile diff for unexpected version drift and transitive additions.
5. Commit the lockfile separately; subsequently replace CI `npm install` with `npm ci`.

Do not broadly upgrade dependencies while establishing this baseline.

### B-56-02 — Minimal unit test runner
- Select Vitest as the candidate runner for TS pure modules after compatibility check.
- Install only dev dependency and lockfile delta; no runtime dependency additions.
- Create a minimal config and test proving the runner works, using a synthetic fixture.
- Ensure tests do not import Next/Supabase client modules or read process environment by default.
- Keep SQL/Postgres harness workflows separate from app unit tests.

### B-56-03 — Quality scripts and CI
Suggested scripts after runner setup:
- `typecheck: tsc --noEmit`
- `test: vitest run`
- `test:unit: vitest run tests/unit`
- Existing lint and build retained.

Suggested CI order: checkout → setup Node/npm cache with lockfile → npm ci → lint → typecheck → unit tests → build. No database secrets, Supabase credentials or network access should be required by unit tests. The disposable SQL regression jobs remain independent.

### B-56-04 — Evidence
Capture exact commit, CI run URL/status, job logs for each gate, and redacted failure details. Do not label unexecuted gates passed. A CI green run is app-quality evidence only, not authorization/RLS or production security certification.

## 4. Baseline risks

| Risk | Severity | Evidence/status |
|---|---|---|
| No committed lockfile at baseline | Medium | Static tree evidence |
| CI uses non-frozen `npm install` | Medium | Workflow source |
| No JS/TS unit runner/scripts | Medium | package inventory |
| No explicit typecheck CI gate | Medium | Workflow/scripts |
| Existing SQL test workflows do not cover pure app utilities | Medium | Scope separation |
| Dependency advisory/secret scan not in standard CI | Medium | Workflow inventory; scans not executed |
| Branch/ruleset required checks not confirmed | Medium | Admin settings not accessed |

## 5. Boundaries

- Production Supabase ref `kpqvmfmcbhqdkhukknfk` not accessed.
- Staging ref `nacgwurchpnqdjrnmbaj` not accessed.
- No credentials, user identities, PII, live database or Supabase policy data inspected.
- No dependency installation, lockfile generation, source/package/CI change, test, lint, typecheck, build, deployment, merge or publishing performed.
- No dependency audit or secret scan was run.

## 6. Conclusion and next milestone

**Gate: NO-GO / SECURITY HOLD.** Repository baseline is documented, not remediated. The existing disposable PostgreSQL workflows are a positive foundation for SQL-specific tests, but the application test/lockfile baseline remains incomplete.

Next proposed milestone: **M31.4.57 — Lockfile Strategy & Dependency Drift Risk Review**, a history and declared-dependency focused assessment to define a low-drift lockfile establishment method before scoped implementation approval.
