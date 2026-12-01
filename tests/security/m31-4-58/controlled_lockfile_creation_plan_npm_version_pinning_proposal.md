# M31.4.58 — Controlled Lockfile Creation Plan & npm Version Pinning Proposal

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `b005d3013ba3b2ce5cf602c13acc36184c471494` (M31.4.57)  
**Method:** Static review of `package.json`, `.github/workflows/ci.yml`, recursive tree and M31.4.57 review. No package installation, generation, CI execution or source/config change.

## Status

**PARTIAL PASS — controlled process and pinning proposal documented; reproducible dependency baseline not yet established.**

## 1. Baseline facts verified

- `package.json` declares npm-compatible scripts and dependencies, but does not declare `packageManager` or `engines`.
- CI workflow uses `actions/setup-node@v4` with `node-version: 20`, then `npm install`, `npm run lint`, and `npm run build`.
- No lockfile was found in the reviewed tree at the M31.4.57 commit.
- Manifest contains ranged dependency declarations (mostly caret ranges) and exact `hanzi-writer: 3.7.3`.
- No runtime versions were independently measured. Node 20 major is CI configuration evidence only; exact Node/npm patch versions are not yet established.

## 2. Proposed version pinning policy (not applied)

### Node.js
- Establish an exact Node 20 patch version from a controlled CI/runtime baseline and compatibility check; do not guess the patch number in this review.
- Pin CI to that exact patch (not `20` or `20.x`).
- Add a repository version file (`.nvmrc` or `.node-version`) containing the same exact version and use it as the CI setup-node input, after the selected file format is confirmed.
- Document the supported Node version in the project contribution/setup instructions.
- Re-evaluate the exact pin through scheduled, reviewed runtime updates rather than silently following latest 20.x.

### npm
- Record the exact npm version paired with the selected Node version, verified from a controlled toolchain.
- Add a `packageManager` declaration to `package.json` (proposed form: `npm@<exact-version>`; value deliberately not selected without toolchain evidence).
- Ensure CI uses that npm version explicitly or verifies it before installation; do not assume setup-node automatically guarantees an npm patch pin.
- Record both versions in CI logs/evidence so failures can be correlated to toolchain drift.

### Lockfile
- Generate and commit `package-lock.json` using the exact pinned npm version.
- Use a lockfile format emitted by that selected npm; do not hand-edit lockfile structure.
- Keep lockfile creation isolated from dependency updates, application source changes, and test infrastructure additions.

## 3. Controlled lockfile creation procedure

This procedure is proposed for a separately authorized implementation task:

1. Create a clean isolated checkout at the reviewed baseline commit.
2. Confirm repository state is clean; record commit SHA, Node exact version, npm exact version, platform and lockfile-generation command.
3. Confirm the selected Node/npm pair is compatible with the current Next.js 15 / React 19 manifest. Compatibility must be checked, not inferred from this review.
4. Review `package.json` and preserve existing declared versions/ranges. Do not run `npm update`, upgrade packages, or add unrelated dependencies.
5. Generate lockfile using the selected npm version with the project’s declared dependencies; generation is the only intended package-resolution operation in this step.
6. Inspect lockfile diff before any install validation.
7. Run frozen install (`npm ci`) in the isolated checkout; capture exit code and relevant logs without secrets.
8. Run lint/build as separately recorded validation steps. Typecheck/test gates are not implied by these commands and remain separately scoped.
9. Commit only `package-lock.json` (and any explicitly approved toolchain-version declaration required for the lockfile baseline). Keep CI `npm ci` migration in a later commit.
10. Read back committed files and verify commit contents and hashes.

## 4. Lockfile diff review checklist

Review and record:

- [ ] Root package metadata matches the manifest and chosen npm version.
- [ ] Lockfile version is expected for the pinned npm.
- [ ] Total package/entry count and direct/transitive additions or removals are explainable.
- [ ] Direct dependency resolved versions are within manifest constraints; exact Hanzi Writer remains 3.7.3 unless separately approved.
- [ ] No unexpected major-version changes or package replacements.
- [ ] Resolved package URLs use expected registries/hosts.
- [ ] Integrity hashes exist where expected; no unexplained missing integrity values.
- [ ] Peer dependency resolutions and optional/platform-specific entries are explainable.
- [ ] No git, local path, workspace, or arbitrary URL dependencies introduced unexpectedly.
- [ ] No secrets, private tokens, or credential-bearing URLs in the lockfile.
- [ ] Diff is lockfile/toolchain-only and has no unrelated source or configuration changes.
- [ ] Frozen install succeeds from a clean checkout.

## 5. CI migration proposal (separate change)

After lockfile baseline is accepted and frozen-install evidence exists:

- Replace `npm install` with `npm ci` in CI.
- Configure CI to consume the exact Node version file and the agreed npm pin.
- Consider adding explicit `npm --version` and `node --version` evidence to logs.
- Keep lint and build commands unchanged in the first CI migration to isolate the installation change.
- Do not expand workflow permissions or add secrets.
- CI success on this workflow is not a substitute for SQL security harness evidence or application unit tests.

## 6. Rollback and stop conditions

Stop lockfile establishment and return for review if any of these occur:

- Toolchain version cannot be established or conflicts with CI baseline.
- Lockfile resolution unexpectedly upgrades/replaces direct dependencies or changes peer resolution materially.
- Registry host or integrity data is anomalous.
- Clean frozen install fails.
- Lint/build fails after frozen install.
- Lockfile contains credentials or suspicious source URLs.
- The diff includes unrelated files.

Rollback is limited to reverting the isolated lockfile/toolchain commit; do not use rollback as justification to alter Staging/Production or other environments.

## 7. Evidence and readiness matrix

| Item | Evidence in this milestone | Status |
|---|---|---|
| CI Node major | CI config says Node 20 | Verified static |
| Exact Node patch | Not recorded | Pending |
| Exact npm version | Not recorded | Pending |
| packageManager declaration | Absent in baseline | Verified static |
| Lockfile | Absent in reviewed tree | Verified static |
| Lockfile generated/reviewed | Not performed | Out of scope |
| Frozen install | Not performed | Out of scope |
| Lint/build | Not executed | Not tested |
| CI migration to npm ci | Not applied | Pending |
| Dependency audit | Not run | Not tested |

## 8. Scope and security gate

- No package install or lockfile generation performed.
- No manifest, workflow, source, or dependency modifications performed.
- No lint, typecheck, unit test, build, dependency audit, or CI run.
- No Supabase Staging or Production access; Production ref remains explicitly excluded.
- No deploy, merge, publish, auth, user-data, or secret operations.

**Gate: NO-GO / SECURITY HOLD.** The pinning and lockfile procedure is documented but not executed. Dependency reproducibility and install/build readiness remain unverified.

## 9. Next milestone

**M31.4.59 — Lockfile Diff Acceptance Criteria & CI Frozen-Install Transition Design.** Define review evidence and staged CI migration acceptance criteria; continue document-only until an implementation scope is explicitly authorized.
