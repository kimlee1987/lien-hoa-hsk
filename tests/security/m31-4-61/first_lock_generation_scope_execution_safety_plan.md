# M31.4.61 — First-Lock Generation Scope & Execution Safety Plan

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `18d96bb4aa0789bc4037c744cafc4efbc0eda4cc` (M31.4.60)  
**Method:** Static repository review and documentation only. This plan does not authorize package installation, dependency resolution, lockfile creation, CI execution, or configuration changes.

## Status

**PARTIAL PASS — narrow first-lock execution scope, command allowlist, evidence protocol, abort and rollback criteria documented. Lockfile generation remains NOT AUTHORIZED / NOT RUN.**

## 1. Baseline snapshot

Static evidence at baseline:
- CI workflow uses Node major 20, `npm install`, then lint/build.
- `package.json` has runtime and development dependency ranges; Hanzi Writer is exact-pinned at 3.7.3.
- No lockfile was found in the reviewed tree.
- No `packageManager` or `engines` declaration was found in the manifest.
- Exact Node/npm versions, resolved dependency tree, and registry configuration are not established.

## 2. Purpose and scope

The future first-lock task is limited to establishing an npm lockfile that faithfully records resolution for the existing manifest.

**Allowed future change (subject to explicit authorization):**
- Add `package-lock.json` only, after its generation and review.
- Toolchain declaration files/manifest metadata only if separately approved in the same scoped task.

**Explicitly excluded:**
- Dependency upgrades, `npm update`, package additions/removals, direct range changes.
- Application source, tests, SQL/migrations, content, or assets.
- CI workflow changes or migration from `npm install` to `npm ci`.
- Supabase Staging/Production, credentials, secrets, auth/account/user data.
- Deploy, merge, publishing, or production release operations.
- Broad security testing, vulnerability audits, or network probing.

## 3. Execution prerequisites — all must be satisfied

- [ ] Written authorization specifically names first-lock generation and isolated repository/branch scope.
- [ ] Confirm repository, branch, and baseline SHA; verify clean working tree.
- [ ] Use an isolated checkout/workspace; no shared production or deployment workspace.
- [ ] Confirm exact Node and npm versions from trusted toolchain evidence; do not guess pins.
- [ ] Verify expected registry configuration and ensure no credentials are exposed in logs.
- [ ] Confirm manifest has not changed from the reviewed baseline.
- [ ] Ensure a reviewer can inspect generated diff before any install validation.
- [ ] Record execution operator, date/time, platform, architecture, and commands.

If any prerequisite cannot be verified, stop and return NEEDS FOLLOW-UP.

## 4. Command allowlist (proposed for separately authorized execution)

Commands are examples of the bounded workflow; this document does not run or authorize them.

### A. Read-only baseline capture
- `git status --short`
- `git rev-parse HEAD`
- `node --version`
- `npm --version`
- `npm config get registry` (review output for private/internal registry information before recording)

### B. Lockfile-only generation
- Proposed command: `npm install --package-lock-only --ignore-scripts`
- Run only after toolchain/registry/manifest prerequisites and scope authorization.
- Do not use `npm update`, `npm audit fix`, force flags, or commands that rewrite dependency declarations.
- Review the lockfile diff and inventory before installation.

### C. Frozen install validation
- Proposed command: `npm ci`, only after lockfile review and explicit validation scope.
- Lifecycle scripts may execute during install; treat this as a separate risk decision and inspect package/script behavior first. If safe validation cannot be established, do not execute; record blocked.
- Capture exit status, sanitized logs, and post-install git status.
- Confirm neither manifest nor lockfile changed.

### D. Validation, separately authorized
- `npm run lint`
- `npm run build`
- These commands may execute project code and consume resources; run only under the separately approved validation scope. Record results independently.
- Typecheck/tests/security scans are not implied.

## 5. Phase gates and outputs

| Phase | Activity | Output | Gate |
|---|---|---|---|
| 0 | Authorization + clean isolated checkout | Scope/baseline record | All prerequisites met |
| 1 | Toolchain + registry evidence | Exact versions/config summary | Verified, safe to record |
| 2 | Lockfile-only generation | Candidate lockfile | No manifest/source change |
| 3 | Diff and inventory review | Review packet | ACCEPT before install |
| 4 | Frozen install | Sanitized evidence | Successful, no mutation |
| 5 | Lint/build if separately authorized | Separate results | Report pass/fail accurately |
| 6 | Commit isolated lockfile | Commit SHA | Lockfile-only scope accepted |
| 7 | Readback review | Commit/file verification | Confirm exact content |

Do not skip phases or collapse lockfile generation and CI migration into one change.

## 6. Evidence collection template

| Evidence | Value |
|---|---|
| Authorization record/reference | TBD |
| Repository + branch | TBD |
| Baseline SHA | TBD |
| Clean status before | TBD |
| Operator / reviewer | TBD |
| Timestamp UTC | TBD |
| OS / architecture | TBD |
| Node exact version | TBD |
| npm exact version | TBD |
| Registry host policy | TBD |
| Generation command / exit status | TBD |
| Lockfile version | TBD |
| Entry/package counts | TBD |
| Direct resolution inventory | TBD |
| Transitive/anomaly summary | TBD |
| URLs and integrity review | TBD |
| Frozen install command / exit status | NOT RUN |
| Post-install manifest/lock status | TBD |
| Lint | NOT RUN |
| Build | NOT RUN |
| Commit SHA | TBD |
| Readback verification | TBD |
| Reviewer decision | PENDING |

Logs must be sanitized; never attach tokens, credentials, private URLs, environment values, or secrets.

## 7. Abort criteria

Immediately stop, preserve sanitized evidence, and mark REJECT or NEEDS FOLLOW-UP if:
- authorization, baseline, or clean checkout cannot be confirmed;
- Node/npm versions or registry policy are unknown;
- manifest or unrelated files are changed unexpectedly;
- package resolution introduces unexplained versions, packages, sources, or major changes;
- suspicious URL, integrity, or credential findings appear;
- lifecycle script execution cannot be assessed or safely bounded;
- install fails, modifies manifest/lockfile unexpectedly, or has unexplained output;
- validation fails or evidence is incomplete;
- operation attempts to access protected environments, secrets, user data, or production.

## 8. Rollback and recovery

- Do not commit a candidate lockfile before review.
- If generation is rejected, discard only the candidate lockfile in the isolated workspace; preserve sanitized review notes.
- If a reviewed lockfile commit is later rejected, revert only that isolated commit.
- Do not use rollback to modify Staging/Production, dependency versions, CI, or source.
- Never suppress or conceal failed checks; report the actual result and blocker.

## 9. First-lock commit acceptance

The first-lock commit should be limited to:
- `package-lock.json`, and
- separately approved toolchain metadata if needed.

Acceptance requires completed M31.4.60 review template, resolved blocking findings, and frozen-install evidence from the authorized scope. If frozen install is unavailable, commit acceptance remains pending and the gate stays NO-GO.

## 10. Current boundaries

This milestone is document-only:
- No package install, lockfile generation, audit, lint, build, typecheck, test, or CI run.
- No manifest/workflow/source changes.
- No Supabase Staging/Production access.
- No secrets or user data access.
- No deploy, merge, or publication.

**Gate: NO-GO / SECURITY HOLD.** The plan does not itself authorize execution. First-lock generation, frozen install, and CI transition require separate explicit scope approval and evidence.

## 11. Next milestone

**M31.4.62 — First-Lock Authorization Readiness Checklist & Execution Evidence Record.** Prepare a final pre-execution authorization/readiness checklist and evidence record template; continue document-only.
