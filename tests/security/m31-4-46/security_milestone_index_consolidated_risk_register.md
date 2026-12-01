# M31.4.46 — Security Milestone Index & Consolidated Risk Register

**Status:** PARTIAL PASS (documentation/index created; no security acceptance)  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline commit verified before this document:** `e04d2b80abfeeecc53e6855b5025434e99b4614f`  
**Security gate:** NO-GO / SECURITY HOLD  
**Scope:** repository-visible documentation and read-only metadata only. No active tests, live database operations, identity/PII inspection, Production access, remediation, deployment, or configuration changes.

## Repository baseline and evidence correction

The current branch API returned head `e04d2b80abfeeecc53e6855b5025434e99b4614f`, whose parent is `532a996cbb2a74ae3059a23f466410948f3028fd`. The branch's recent commit history contains M31.4.44 and M31.4.45.

**Evidence discrepancy:** prior chat reports claimed M31.4.41, .42, and .43 commits. Those commit SHAs were not found in the current branch's recent history and the corresponding directories were not verified in this run. Treat these milestones as **UNVERIFIED CHAT-REPORTED / NOT PRESENT IN VERIFIED BRANCH HISTORY** until independently located. This index does not repeat them as repository-confirmed accomplishments.

## Milestone index (repository evidence only)

| Milestone | Verified status | Artifact / notes |
|---|---|---|
| M31.4.34 | Historical chat record; not re-fetched in this run | Role matrix R-01–R-30; live execution remains blocked |
| M31.4.35 | Historical chat record; not re-fetched | Synthetic fixture plan; no accounts created |
| M31.4.36 | Historical chat record; not re-fetched | Authorization execution entry gate |
| M31.4.37 | Historical chat record; not re-fetched | Evidence traceability framework |
| M31.4.38 | Historical chat record; not re-fetched | Evidence storage/retention/access design |
| M31.4.39 | Historical chat record; not re-fetched | Readiness review |
| M31.4.40 | Historical chat record; not re-fetched | Dependency closure / owner decision record |
| M31.4.41–43 | **Unverified; not observed in branch history in this audit** | Chat reported consolidation/versioning; repository evidence pending |
| M31.4.44 | VERIFIED | `tests/security/m31-4-44/security_governance_closure_long_term_maintenance_roadmap.md` |
| M31.4.45 | VERIFIED | `tests/security/m31-4-45/migration_provenance_source_availability_recheck.md` |
| M31.4.46 | This file | Index and risk register |

## Consolidated risk register

| ID | Risk | Priority | Status | Safe next action |
|---|---|---|---|---|
| RSK-01 | Migration source/provenance mapping incomplete for 3 IDs | P0 | OPEN / UNKNOWN | Locate original artifacts, map exact source, checksum and semantic compare; never reconstruct deployed SQL |
| RSK-02 | Staging synthetic-only assurance and owner authorization not confirmed | P0 | BLOCKED | Keep live checks/tests/writes gated |
| RSK-03 | Authorization/scope/time/operator/reviewer approvals not evidenced | P0 | BLOCKED | Maintain owner decision checklist; no inference of consent |
| RSK-04 | Security regression R-01–R-30 not executed in authorized Staging | P0 | NOT TESTED | Test plan only; execution requires complete authorization |
| RSK-05 | Production explicitly excluded from security work | P0 | CONTROL | Do not access or alter Production |
| RSK-06 | Build/lint status not locally executed in this session | P1 | NOT VERIFIED | Obtain a repository runtime with permitted CI execution; no false pass |
| RSK-07 | Current CI checks lint/build only; TypeScript and automated test scripts absent in package scripts | P1 | OBSERVED GAP | Design/add non-destructive quality gates after workflow and dependency review |
| RSK-08 | CI uses `npm install` rather than lockfile-enforcing `npm ci` | P1 | OBSERVED CONFIG | Verify lockfile presence and compatibility before proposing change |
| RSK-09 | Vercel failure reported earlier as build-rate-limit, not diagnosed from logs in this audit | P1 | UNRESOLVED | Inspect public deployment status/logs only when authorized and available |
| RSK-10 | Prior milestone reports (41–43) are not reconciled to branch evidence | P1 | EVIDENCE INTEGRITY GAP | Locate commits/files or correct the historical tracker |
| RSK-11 | Security branch is unprotected (GitHub branch metadata) | P1 | OBSERVED | Recommend branch protection review; do not change settings without authorization |
| RSK-12 | Curriculum/CMS review and product backlog not assessed in this security-only run | P2 | PENDING | Separate safe static/product review milestone |

## CI quality-gate baseline (verified from repository files)

The branch's `.github/workflows/ci.yml` currently:
- triggers on push to `main` and PRs targeting `main`;
- uses Node 20;
- runs `npm install`, `npm run lint`, `npm run build`;
- does not declare a dedicated TypeScript type-check or test step.

The verified `package.json` scripts are `dev`, `build`, `start`, and `lint`. No `test` or `typecheck` script was present in the fetched file.

This is source inspection only. Build, lint, type-check and tests are **NOT RUN** in this audit.

## Security gate summary

- **NO-GO / SECURITY HOLD**
- Source provenance: incomplete
- Staging owner authorization: unconfirmed
- Synthetic-only assurance: unconfirmed
- Security regression execution: blocked / not tested
- Production: excluded
- Remediation/configuration: not authorized
- Deployment verification: not performed in this milestone

## Next milestones

1. **M31.4.47 — Repository Static Review Findings & Technical Debt Inventory:** inspect tracked source and configuration read-only; record reproducible findings with path/line and severity; do not make risky remediation.
2. **M31.4.48 — CI Quality Gates Design & Lockfile Audit:** verify lockfiles and scripts; design lint/typecheck/test/build gate; only make safe source changes if runtime/verification conditions are available.
3. **M31.4.49 — Curriculum/CMS Safe Static Review:** inspect content workflows, approval/publish boundaries, learner UX and module completeness.
4. **M31.4.50 — Provenance & Authorization Blocker Closure Review:** reassess evidence and decision prerequisites; close only with verifiable evidence.

## Change log

- M31.4.46: Created consolidated index and risk register from live branch metadata and verified files. Corrected prior chat-only milestone claims to unverified pending repository evidence.
