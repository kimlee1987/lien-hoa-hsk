# M31.4.57 — Lockfile Strategy & Dependency Drift Risk Review

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `816e0d721b02d5f01b1a995be30acbe3753e2639` (M31.4.56)  
**Method:** Static GitHub package manifest, workflow, tree and package.json history inspection. No install, audit, code/config change or build.

## Status

**PARTIAL PASS — strategy review complete; dependency reproducibility remains unresolved.**

## 1. Package-manager evidence

- `package.json` uses npm-style scripts and repository CI invokes `npm install`.
- CI configures Node 20.
- Package history shows two package.json commits: initial repository setup and later Hanzi Writer addition. No lockfile evidence in the inspected recursive tree.
- No package-manager declaration (`packageManager`) was observed in the package manifest.
- npm is the practical baseline recommendation, but package-manager history is not exhaustively reconstructed. No alternative lockfile was discovered at the reviewed commit.

## 2. Dependency drift exposure

Declared ranges at baseline:

| Dependency | Declared | Drift characteristic |
|---|---|---|
| Next | `^15.5.0` | Minor/patch resolution may change within major range |
| React / React DOM | `^19.1.0` | Minor/patch may change |
| Supabase SSR | `^0.7.0` | 0.x caret range behavior is more restrictive, but can still resolve allowed patch/minor within the range |
| Supabase JS | `^2.57.0` | Allowed minor/patch changes |
| Lucide React | `^0.468.0` | Allowed minor/patch changes |
| Hanzi Writer | `3.7.3` | Exact version declaration; still benefits from lockfile integrity |
| TypeScript | `^5.8.0` | Allowed minor/patch changes |
| ESLint | `^9.0.0` | Allowed minor/patch changes |
| Tailwind/PostCSS and type packages | caret ranges | Transitive/compatible resolution can drift |

These are manifest declarations only. Actual installed versions, transitive dependency tree, advisories, compatibility, and integrity were not verified. This review does not claim packages are vulnerable or safe.

## 3. Recommended lockfile method

**Recommendation: npm + committed package-lock.json, with Node 20 and npm version explicitly established.**

Controlled process:
1. Record exact Node 20 patch and npm version used by CI.
2. In an isolated checkout of this baseline, review package.json and existing dependency ranges first.
3. Generate the npm lockfile using the agreed npm version; do not run broad `npm update`.
4. Review lockfile changes: package count, transitive additions, resolved URLs, integrity fields, peer dependency resolution and unexpected major/minor jumps.
5. Run `npm ci` against the newly generated lockfile.
6. Only then change CI install from `npm install` to `npm ci` and establish CI evidence.
7. Keep lockfile establishment in its own commit, separate from utility implementation or dependency upgrades.
8. Future dependency updates use small PRs, lockfile-only review, CI and release notes; routine updates must not silently combine security remediation and feature work.

## 4. Risk-control policy proposed

- No automatic broad upgrade as part of lockfile creation.
- Do not change dependency declarations unless a separately reviewed compatibility issue requires it.
- Preserve exact-pinned Hanzi Writer version unless update is specifically reviewed.
- Lockfile changes are required for all npm dependency changes.
- CI should use frozen installation (`npm ci`) and fail when package.json and lockfile disagree.
- Use Dependabot/Renovate only after repository policy is decided; group updates conservatively and separate framework-major updates.
- Advisory scanning should report and triage based on severity, reachability, runtime exposure and fix availability; do not assume an audit exit alone provides security certification.
- Third-party workflow actions should be pinned according to repository security policy; this review does not modify action references.
- Avoid adding a runtime validation library to the app unless utility schema needs justify it. Test runner belongs in devDependencies only.

## 5. Change separation proposal

| Change | Separate commit? | Reason |
|---|---|---|
| npm lockfile baseline | Yes | Isolate dependency resolution diff |
| npm ci CI change | Yes | Validate deterministic install |
| Vitest + minimal unit test setup | Yes | Review dependency addition separately |
| Utility implementation | Yes | Source changes isolated from infrastructure |
| CI typecheck/test gates | Yes | Clear gate/evidence and rollback |
| Framework/dependency upgrades | Yes | Not bundled with security utilities |

## 6. Findings

| Finding | Severity | Status |
|---|---|---|
| No lockfile in baseline tree | Medium | Verified static |
| npm install in CI, not frozen | Medium | Verified static |
| Package manager not explicitly pinned | Medium | Verified manifest/CI |
| Ranged declarations permit drift | Medium | Manifest-based |
| Resolved/transitive dependency versions unknown | Medium | Not inspected by install |
| Dependency advisory scan absent/not executed | Unverified | No audit run |
| Install/build/test compatibility unknown | High for readiness | Not run |

## 7. Scope

- No package installation or npm commands.
- No lockfile generated.
- No package.json, workflow, dependency or source changes.
- No audit, test, lint, typecheck or build.
- No Supabase Staging/Production access, deployments, merges or publishing.
- Production remains excluded.

## 8. Gate and next milestone

**Gate: NO-GO / SECURITY HOLD.** The lockfile strategy is defined, but the baseline remains non-reproducible until a lockfile is generated, reviewed and validated with a frozen install.

Next: **M31.4.58 — Controlled Lockfile Creation Plan & npm Version Pinning Proposal**. Define exact generation workflow, expected diff-review checks and rollback criteria. Implementation remains a separately scoped repository change; no changes are made by this review.
