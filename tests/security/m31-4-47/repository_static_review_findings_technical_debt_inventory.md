# M31.4.47 — Repository Static Review Findings & Technical Debt Inventory

**Status:** PARTIAL PASS — source/config inspection only; no runtime tests  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline reviewed:** `e04d2b80abfeeecc53e6855b5025434e99b4614f`  
**Security gate:** NO-GO / SECURITY HOLD

## Scope and limits

Read-only review of tracked repository root, package scripts, CI workflow, Supabase client/server helper, Auth callback, security policy, environment example, TypeScript config and migration directory listing. No Production connection, identity inspection, test execution, code/config changes, database operation, or deployment.

## Findings

| ID | Severity | Finding | Evidence | Recommended safe action |
|---|---|---|---|---|
| F-47-01 | HIGH (environment safety) | Tracked `.env.example` points `NEXT_PUBLIC_SUPABASE_URL` at the Production project ref `kpqvmfmcbhqdkhukknfk`. This is not a credential by itself, but makes local setup target Production by default and conflicts with the stated Production-exclusion boundary. | `.env.example` blob `174a3ff5b865ddc5e95f5df4d4811568413faef5` | Replace example URL with a clearly non-routable placeholder or explicit Staging template only after safe configuration approval; document env selection and guard against Production by default. No env file was edited. |
| F-47-02 | MEDIUM | CI uses `npm install`, not deterministic lockfile-based `npm ci`; no package lock was found at the expected `package-lock.json` path. | `.github/workflows/ci.yml`; root inventory; `package.json` | Verify intended package manager, generate/commit lockfile in controlled dev environment, then switch CI to frozen install. Not changed. |
| F-47-03 | MEDIUM | CI does not run a dedicated TypeScript check or test script; current package scripts only include dev/build/start/lint. | `package.json`; `ci.yml` | Add explicit typecheck and test commands when source/runtime and meaningful tests exist. Next.js build may type-check, but is not a substitute for explicit gate reporting. |
| F-47-04 | MEDIUM | Branch protection metadata for security branch reports protection disabled. | GitHub branch API response | Recommend required review/checks; no settings changed. |
| F-47-05 | LOW / review | Auth callback uses a same-origin redirect allowlist heuristic: accepts paths starting `/`, rejects `//`, otherwise defaults to root. | `app/auth/callback/route.ts` blob `4da3ebae70fc4f867436310b6981173bbddb2654` | Add focused unit tests for edge-case redirect normalization when test harness is available; no exploitable redirect confirmed by this static review. |
| F-47-06 | INFO | Browser/server Supabase clients use public anon key and cookie adapter; no service-role key was observed in these two helpers. | `lib/supabase/client.ts`, `lib/supabase/server.ts` | Continue to rely on RLS and server-side authorization. This limited review does not validate all callers or policies. |
| F-47-07 | INFO | `tsconfig.json` enables strict mode and noEmit. | `tsconfig.json` | Keep strict mode and make CI typecheck visible as separate job/step. |

## Evidence references

- `package.json`: scripts `dev`, `build`, `start`, `lint`; no test/typecheck scripts.
- `.github/workflows/ci.yml`: Node 20; install, lint, build only; triggers main push and PR to main.
- `.env.example`: Production project ref used as default example.
- `.gitignore`: excludes `.env*` except `.env.example`; `.vercel`, `node_modules`, `.next` excluded.
- `lib/supabase/client.ts`: browser client reads public URL/anon key.
- `lib/supabase/server.ts`: server client uses cookie adapter and same public anon key.
- `app/auth/callback/route.ts`: code exchange and redirect path handling.
- `SECURITY.md`: states RLS/server-side authorization and secret-handling requirements.
- `tsconfig.json`: strict/noEmit TypeScript settings.

## Validation

- Static source fetch/read: PASS for listed artifacts.
- TypeScript, lint, build, tests: NOT RUN (no repository runtime attached to this run).
- Runtime behavior/security: NOT TESTED.
- Staging and Production: no access or actions performed.
- Finding F-47-01 is a configuration safety concern; do not resolve by using Production or by running any test against it.

## Next actions

1. M31.4.48: CI quality gates and lockfile audit (design/review first; runtime-dependent checks blocked).
2. M31.4.49: Curriculum/CMS workflow static review.
3. M31.4.50: Revisit provenance and authorization closure with evidence; maintain NO-GO until verified.
