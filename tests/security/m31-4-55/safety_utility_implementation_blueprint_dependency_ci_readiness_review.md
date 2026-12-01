# M31.4.55 — Safety Utility Implementation Blueprint & Dependency/CI Readiness Review

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `9093d7ae9fb4d7ecb79addd4b98b0dbb3959aef1` (M31.4.54)  
**Method:** Static repository inspection and implementation blueprint; no code/config edits or test runs.

## Status

**PARTIAL PASS — SECURITY HOLD / NO-GO remains.**

This milestone turns M31.4.54 design into a proposed module layout, dependency strategy, CI sequence and implementation acceptance criteria. No implementation, dependency install, CI workflow change, live environment access or deployment occurred.

## 1. Current dependency and CI evidence

### package scripts/dependencies
- Package scripts: `dev`, `build`, `start`, `lint`; no `typecheck` or `test`.
- TypeScript 5.8.x is a dev dependency; strict and noEmit are set in tsconfig.
- Next 15.5.x, React 19.1.x, Supabase JS 2.57.x, Supabase SSR 0.7.x.
- Hanzi Writer 3.7.3 is pinned.
- Root tree at baseline contains no package lock file (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`) and no Vitest/Jest config or test-runner inventory. Tree search was static.
- CI `.github/workflows/ci.yml`: Node 20, `npm install`, lint, build; push/PR to main. No explicit workflow permissions declaration, typecheck, unit tests, secret/dependency scanning steps.
- Repository branch metadata from prior review showed branch protection reported false for listed branches; rulesets and enforcement were not fully inspected.

### Prior documented risks carried forward
- `.env.example` default targets known Production project ref; avoid local dev mis-targeting.
- Environment validator and callback allowlist are not implemented.
- Publication state transitions and immutable revision workflow are not trusted-backend/DB-proven.
- CI lockfile deterministic install and test quality gates are unresolved.
- No live RLS evidence; no Staging authorization.

## 2. Proposed source module layout (blueprint only)

```
lib/security/
  environment-config.ts       # pure env + URL/ref allowlist validation
  redirect-destination.ts     # internal route policy; returns safe relative path
  publication-transition.ts   # transition/actor/revision/parent rules
  content-integrity.ts        # pure schema/reference validation

tests/unit/security/
  environment-config.test.ts
  redirect-destination.test.ts
  publication-transition.test.ts
  content-integrity.test.ts
  fixtures/
    environment-config.ts
    publication.ts
    content.ts
```

Design rules:
- Keep `lib/security` independent from Next, Supabase, React, filesystem, env globals, network and cookies.
- Functions accept explicit arguments; no import-time environment reads.
- Fail closed with safe typed error codes; no secret-bearing messages.
- Fixtures use synthetic data only.
- Unit-level authorization logic is advisory; trusted server/DB must independently enforce.

## 3. API contract blueprint

### Environment config
- `validateSupabaseConfig(input): Result<ValidatedSupabaseConfig, ConfigErrorCode>`
- Input contains explicit deployment label, URL, public key class, allowed refs, local-mode policy.
- Output contains normalized endpoint and project ref only; do not return key in validated result.
- Avoid production acceptance in dev/test/staging. Production validator can be unit-tested with synthetic input, not live credentials or endpoints.
- Local-only HTTP must be explicitly enabled and host-allowlisted.

### Redirect destination
- `validateRedirectDestination(raw, routePolicy): SafeRelativePath`
- Returns `/` fallback or an allowlisted relative destination.
- The route handler must use request origin only after validation.
- Route policy should be exact paths or narrowly defined prefixes, not arbitrary `startsWith` checks.

### Publication transition
- `validatePublicationTransition(input): Result<TransitionDecision, TransitionErrorCode>`
- State/role enum values; explicit actor ID, author ID, reviewer/publisher IDs, revision ID, approved revision ID, parent state, schema validation result.
- Deny unknown enum values, missing identities, self-approval where separation applies, revision mismatch, parent not published, unvalidated content and invalid state jumps.
- Immutable revision semantics: editing Published content creates a new Draft revision.
- Actual authorization must be repeated in trusted server/database policies; never accept client-provided validation booleans as authoritative.

### Content integrity
- `validateContentSnapshot(snapshot, schemaVersion, catalogSnapshot): ValidationResult`
- Validate shape, required fields, lengths, IDs, references, hierarchy, duplicate IDs and bounded payload sizes.
- Pure function; all reference catalog data is supplied by caller and must be trustworthy.
- No publishing side effects.

## 4. Dependency recommendation

**Preferred minimum test runner:** Vitest, selected after compatibility check with current TypeScript/Next/Node versions and a review of dependency tree/licensing/maintenance.

- Add only one test runner; avoid redundant Jest/Vitest and avoid unnecessary runtime validation dependencies initially.
- If schema complexity requires a schema library, evaluate Zod as a separate scoped dependency decision; do not add it solely for simple validators.
- Avoid installing or upgrading dependencies in this blueprint milestone.
- Before implementation: confirm npm package-manager convention, restore or generate a committed lockfile with deliberate dependency resolution review, then use `npm ci`.
- Do not perform broad dependency upgrades as part of security utility implementation.

## 5. Proposed package scripts

```json
{
  "typecheck": "tsc --noEmit",
  "test": "vitest run",
  "test:unit": "vitest run tests/unit",
  "test:watch": "vitest"
}
```

This is a proposal, not a package.json change. Confirm Next-generated type behavior; if needed run Next type generation before typecheck or use a stable CI order. Tests should not load app environment, Supabase, service credentials or network.

## 6. CI workflow blueprint

1. Checkout exact commit.
2. Set Node 20 and npm cache only after lockfile is established.
3. Frozen install using `npm ci`.
4. ESLint.
5. TypeScript typecheck.
6. Unit tests (synthetic only).
7. Next build with no Supabase secrets/production refs.
8. Secret scanning.
9. Dependency advisory scan with non-blocking initial baseline then reviewed blocking policy.
10. Upload minimal redacted reports; pin third-party actions to reviewed immutable refs as repository policy requires.
11. Define least-privilege workflow permissions, default read-only; do not grant write unless job has a documented need.
12. Require CI checks via repository ruleset/branch protection, configured only with separately authorized admin change.

No CI jobs should connect to Supabase or trigger publication. PR validation must not require environment secrets.

## 7. Test fixture strategy

- Synthetic project refs: placeholders such as `dev-example-ref`, `stage-example-ref`, `prod-example-ref` (never actual project refs).
- Fake key labels only; no JWT-shaped real tokens.
- Fake actor identifiers; no user/account identity.
- Minimal content snapshots, valid and invalid cases.
- No network mocks needed if pure modules are truly isolated; test import graph to ensure modules don't import Supabase/Next.
- Deterministic tests; no time dependence unless injected as explicit input.
- Redacted error assertion to ensure output contains no URL/key/token.

## 8. Implementation sequence and acceptance

### I-55-A — Dependency/lockfile readiness
- Identify package manager from history/CI and confirm lockfile absence.
- Establish lockfile with reviewed versions, no accidental major updates.
- Use `npm ci` in CI only once lockfile is committed.

### I-55-B — Pure environment and redirect utilities
- Implement explicit input APIs.
- Tests cover missing, malformed, mismatched envs and safe internal route handling.
- No production endpoint calls.

### I-55-C — Publication/content validators
- Implement deterministic transition and integrity validators.
- Complete transition matrix tests; tests reject invalid revisions and unpublished parents.

### I-55-D — CI quality gates
- Add typecheck, unit tests, lint and build; review permissions.
- Verify CI run evidence on a PR branch; do not deploy or publish.

Acceptance requires all unit tests, typecheck, lint and build to pass, plus source isolation proof and redacted outputs. Trusted RLS/backend authorization remains a separate evidence gate.

## 9. Risk and limitation register

| Risk | Severity | Status |
|---|---|---|
| Production endpoint in example env | High | Unremediated |
| Client-side publication permission | High | Unproven backend enforcement |
| Missing immutable revision workflow | High | Design only |
| Redirect allowlist not implemented | Medium | Design only |
| No package lock confirmed in baseline tree | Medium | Unresolved |
| CI lacks typecheck/tests | Medium | Unremediated |
| Branch protection/ruleset evidence incomplete | Medium | Unverified |
| No runtime/build evidence | High | Not run |

## 10. Scope and gate

- Production Supabase ref `kpqvmfmcbhqdkhukknfk` not accessed.
- Staging ref `nacgwurchpnqdjrnmbaj` not accessed.
- No credentials, PII, database schemas/records or live policies inspected.
- No package installation, source code, package scripts, lockfile, CI workflow, secrets, environment variables or configuration changed.
- No tests/build/lint/typecheck, deploy, merge, publish, migration or remediation performed.

**Gate: NO-GO / SECURITY HOLD.** Blueprint and readiness review only. Implementation requires a deliberate, scoped repository change and CI evidence; live Staging validation remains separately authorized-only and synthetic-only. Production remains excluded.
