# M31.4.48 — CI Quality Gates Design & Lockfile Audit

**Status:** PARTIAL PASS (design and source inspection; no CI workflow edits or runs)  
**Branch baseline:** `e04d2b80abfeeecc53e6855b5025434e99b4614f`  
**Gate:** CI execution NOT VERIFIED; security NO-GO / HOLD

## Verified current CI

Workflow `.github/workflows/ci.yml`:
- triggers: push to `main`, pull requests targeting `main`
- runner: `ubuntu-latest`
- Node: 20
- install: `npm install`
- checks: `npm run lint`, `npm run build`

Current `package.json` scripts: `dev`, `build`, `start`, `lint`. No dedicated `typecheck` or `test` script. Strict TypeScript/noEmit is enabled in `tsconfig.json`. Expected `package-lock.json` was not found in root inventory; lockfile presence should be rechecked for alternative package managers before changing installation strategy.

## Proposed quality-gate sequence

| Gate | Command / policy | Required evidence | Status |
|---|---|---|---|
| QG-01 | Node 20 pinned | Workflow reviewed | Present |
| QG-02 | Deterministic install (`npm ci` when package-lock exists) | Lockfile committed and install clean | BLOCKED by lockfile audit |
| QG-03 | ESLint | `npm run lint` exit 0 | Configured; not run in this session |
| QG-04 | TypeScript explicit check (`npx tsc --noEmit`) | Exit 0 | Proposed; not configured as dedicated step |
| QG-05 | Unit tests | `npm test` exit 0 | BLOCKED; test script/test inventory not verified |
| QG-06 | Next build | `npm run build` exit 0 | Configured; not run in this session |
| QG-07 | Secret scan | CI tool and findings review | Proposed; no secret scan run |
| QG-08 | Dependency audit | scoped, triaged advisory report | Proposed; no audit executed |
| QG-09 | Artifact/branch traceability | commit SHA attached to run | Proposed policy |
| QG-10 | PR review / required status checks | ruleset or protection evidence | Branch metadata observed as unprotected; settings unchanged |

## Safe implementation prerequisites

Before modifying CI:
1. Confirm package manager and exact lockfile convention from repository history and root inventory.
2. Resolve missing lockfile without upgrading dependencies unintentionally.
3. Add a dedicated typecheck script or workflow command; ensure Next generated types are available and command behavior is stable.
4. Create meaningful tests for pure utilities/auth redirect allowlist and content workflow logic, avoiding credentials and live services.
5. Ensure CI has no Supabase credentials and tests cannot call Production.
6. Use PR checks before changing required branch settings.
7. Capture first run, then fix failures with small reviewable commits.

## Example future CI check order (proposal only)

1. Checkout commit.
2. Set Node 20 and package-manager cache only after lockfile convention established.
3. Frozen dependency installation.
4. ESLint.
5. TypeScript `tsc --noEmit`.
6. Unit tests (coverage threshold introduced only after baseline).
7. Next production build.
8. Optional dependency/secret scan with reviewed configuration.

## Non-claims

No build, lint, type-check, test, dependency audit, secret scan, or deployment verification was executed for this milestone. No workflow changed and no deployment triggered. The prior Vercel `build-rate-limit` indication remains unresolved; it is not proof of a code/build defect or successful build.

## Next

M31.4.49 — Curriculum/CMS and learner experience static review; examine routes, workflow states, permissions and publish guardrails. Report implementation gaps without publishing or changing production content.
