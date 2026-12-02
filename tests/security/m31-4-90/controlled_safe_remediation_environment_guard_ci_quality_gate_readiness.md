# M31.4.90 — Controlled Safe Remediation Execution, Environment Guard Implementation & CI Quality Gate Readiness

- Classification: DOCUMENT-ONLY / READ-ONLY PREFLIGHT; REMEDIATION EXECUTION NOT AUTHORIZED
- Repository: kimlee1987/lien-hoa-hsk
- Branch: test/m31-4-4-rls-isolated
- Baseline HEAD: 63f322ff27a9e38729c66f861f5044fef3267d84 (M31.4.89)
- Security posture: NO-GO / SECURITY HOLD
- Production: strictly excluded
- Scope: repository evidence and change-readiness planning only

## 1. Executive decision

**PREFLIGHT RECORDED — NO TECHNICAL REMEDIATION EXECUTED.**

M31.4.89 left CR-01 through CR-07 as proposed and not approved. Naming this milestone establishes the next work objective, but does not provide the scoped approval required to alter application configuration, package manifests, lockfiles, CI workflows, branch protections, migrations, or runtime environments. Therefore this milestone safely performs a bounded read-only preflight and records the exact execution boundary.

No source/configuration/CI/package/lockfile changes are authorized by this record. In particular, CR-01 (environment guard) and CR-02 (lockfile/CI workflow) remain NOT APPROVED. No Staging or Production environment is accessed.

## 2. Baseline evidence carried forward

The following artifacts were read from branch `test/m31-4-4-rls-isolated`:

| Artifact | Observed evidence | Interpretation |
|---|---|---|
| `.env.example` | `NEXT_PUBLIC_SUPABASE_URL=https://kpqvmfmcbhqdkhukknfk.supabase.co` and placeholder anon key | Example config contains a URL associated with the Production project ref recorded in M31.4.89. This is a configuration hazard; it does not prove a connection was made or a secret was disclosed. |
| `package.json` | Scripts: dev, build, start, lint; no explicit typecheck or test script | Quality-gate coverage is incomplete at the script level. This does not establish that no tests exist elsewhere. |
| `package.json` | Dependency ranges include caret ranges for several direct dependencies; hanzi-writer pinned to 3.7.3 | A deterministic install policy needs a reviewed lockfile and an explicitly selected package manager/toolchain. |
| `tests/security/m31-4-89/...` | CR-01..CR-07 remain proposed/not approved; GAP mapping and migration provenance remain unresolved | Existing approval and evidence blockers remain in force. |

The exact baseline is the M31.4.89 commit SHA above. This record does not claim that the branch tip was independently re-resolved through a branch-ref API during this preflight.

## 3. Change authorization matrix

| Change | Proposed scope | Current decision | Permitted in this milestone |
|---|---|---|---|
| CR-01 | Replace Production-pointing generic env example with safe placeholder/template; add fail-closed guard | NOT APPROVED | Read-only design and acceptance criteria only |
| CR-02 | Establish package-manager/toolchain and deterministic lockfile; later switch CI to frozen install | NOT APPROVED | Read-only design and acceptance criteria only |
| CR-03 | Explicit typecheck/test quality gates | NOT APPROVED | Read-only gate inventory only |
| CR-04 | Current branch protection/ruleset review and proposed controls | RECONFIRM REQUIRED | No branch setting changes |
| CR-05 | Auth callback redirect test coverage | NOT APPROVED | No source/test edits |
| CR-06 | CMS server-side authorization and RLS verification | UNKNOWN / NOT APPROVED | No backend/database access |
| CR-07 | Recover authoritative migration provenance | BLOCKED / SOURCE RECOVERY REQUIRED | No SQL reconstruction, rename, replay, or migration edits |

No change is inferred to be approved from a general request to continue the milestone sequence.

## 4. CR-01 — Environment guard implementation readiness

### Required safe design
1. Generic `.env.example` must contain a clearly non-routable placeholder, not a real project URL or project reference.
2. Provide a separate, explicitly named non-production example only if its ownership and non-production identity are independently verified.
3. Validate required variables at startup/build using a fail-closed schema; missing or malformed values must stop safely with a non-secret diagnostic.
4. Do not print environment values, anon keys, service-role keys, access tokens, or full connection URLs in logs.
5. Add tests for missing, empty, malformed, and explicitly disallowed Production project references.
6. Keep server-only credentials server-only; never expose service-role credentials through `NEXT_PUBLIC_*`.
7. Do not connect to Supabase as part of unit tests. Tests must validate strings/configuration locally and use synthetic values.

### Acceptance evidence required before approval
- Reviewed exact diff limited to approved files.
- Test cases proving the guard rejects the known Production project reference and accepts an approved synthetic non-production fixture.
- Static scan confirming no real project URL was added to generic examples or logs.
- Independent reviewer sign-off.
- Explicit rollback plan and named approver.

CR-01 remains NOT APPROVED. No environment file was changed and no runtime guard was implemented.

## 5. CR-02 — Lockfile and CI quality-gate readiness

### Required safe sequence
1. Confirm package manager from repository history and contributor/deployment conventions; do not choose based on guesswork.
2. Confirm Node.js and package-manager versions, platform assumptions, and CI runtime.
3. Generate a lockfile only in a clean isolated checkout after CR-02 approval; preserve the dependency graph and review all transitive changes.
4. Verify frozen installation using the chosen package manager (for npm, `npm ci`) in an isolated environment.
5. Separate lockfile creation from the CI workflow change so the diff is reviewable.
6. Switch CI install commands only after the lockfile is committed and frozen installation is proven.
7. Do not run install scripts that access external services or use repository secrets without a separate review.

### Acceptance evidence required before approval
- Toolchain decision record and pinned runtime.
- Lockfile diff and dependency-change summary.
- Frozen-install result from a clean isolated environment.
- CI diff showing deterministic install and unchanged secret/environment boundaries.
- Independent review and rollback plan.

CR-02 remains NOT APPROVED. No lockfile was generated and no workflow was edited.

## 6. CR-03 — Quality gate readiness

Before adding scripts or CI checks, inspect the actual test inventory and configuration. Proposed checks, subject to separate approval:
- TypeScript: `tsc --noEmit` (or the repository's verified equivalent).
- Lint: existing `npm run lint`.
- Tests: only a real, maintained test runner and meaningful test suite; do not add a placeholder command that always succeeds.
- Build: existing `npm run build`, executed only in an approved isolated environment.
- CI must fail on any required gate failure and must not weaken existing checks.

No typecheck, lint, test, or build command was run in this milestone.

## 7. Stop conditions

Stop without changing files if any of the following occurs:
- Branch HEAD differs from the approved baseline and the change set has not been rebased/re-reviewed.
- No explicit CR-specific approval, file allowlist, environment scope, and acceptance criteria exist.
- Any requested action requires Production credentials, Production access, live user data, Auth identities, or real customer records.
- A migration source/checksum/applied-ID mapping is missing or inferred.
- The package manager/toolchain cannot be established from authoritative repository evidence.
- A test would connect to a real Supabase project or require real secrets.
- A proposed diff touches files outside the approved allowlist.
- Tests/build expose unrelated failures or destructive side effects.
- Independent review or rollback evidence is unavailable.

## 8. Execution ledger

| Activity | Result |
|---|---|
| Read M31.4.89 approval/provenance record | COMPLETE |
| Read `.env.example` | COMPLETE |
| Read `package.json` | COMPLETE |
| Establish CR-01..CR-07 authorization status | COMPLETE |
| Edit `.env.example` / implement guard | NOT RUN — NOT APPROVED |
| Generate lockfile / change package manager | NOT RUN — NOT APPROVED |
| Edit CI workflows | NOT RUN — NOT APPROVED |
| Add typecheck/test scripts | NOT RUN — NOT APPROVED |
| Run install, lint, typecheck, tests, build | NOT RUN |
| Query Supabase / inspect Auth / access Staging or Production | NOT RUN |
| SQL / migrations / deployment / publishing | NOT RUN |
| Independent security verification | NOT RUN |
| Finding closure / Gate clearance / Hold release | NOT AUTHORIZED |

## 9. Carried-forward security posture

- GAP-01 through GAP-07: OPEN / BLOCKED; authoritative mapping not established.
- CR-01 through CR-03: PROPOSED / NOT APPROVED.
- CR-04: RECONFIRM REQUIRED.
- CR-05: PROPOSED / NOT APPROVED.
- CR-06: UNKNOWN / NOT APPROVED.
- CR-07: BLOCKED / SOURCE RECOVERY REQUIRED.
- G0: BLOCKED.
- G1: BLOCKED.
- G2: NOT RUN.
- G3: NOT RUN.
- First-Lock: NOT AUTHORIZED.
- Overall: NO-GO / SECURITY HOLD.

## 10. Required authorization for a future execution milestone

Before any code/configuration/CI modification, the approving authority must issue a separate, explicit approval identifying:
- exact CR ID(s) authorized (CR-01 and/or CR-02 are not interchangeable);
- exact repository and branch;
- approved baseline commit SHA;
- exact file allowlist;
- permitted commands and network policy;
- explicit environment scope (isolated local/synthetic only; Production excluded);
- acceptance criteria, reviewer, rollback plan, and approval validity window.

This milestone itself is not that approval. Even after approval, execution must stop if the branch baseline changes or any scope boundary is exceeded.

## 11. Final disposition

**M31.4.90 PREFLIGHT COMPLETE — DOCUMENTATION ONLY.**

The environment and CI remediation paths are sufficiently specified for a scoped approval request, but are not authorized for execution. No application or CI code changed; no tests or builds were run; no live services were accessed. Security Hold remains active and First-Lock remains unauthorized.
