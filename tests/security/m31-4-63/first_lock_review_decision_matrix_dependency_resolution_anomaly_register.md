# M31.4.63 — First-Lock Review Decision Matrix & Dependency Resolution Anomaly Register

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `d5d55650da5a71644d4fbb228c4f11065a67324e` (M31.4.62)  
**Method:** Document-only static review and templates. No lockfile generated; no packages resolved or installed; no CI or build commands run.

## Status

**PARTIAL PASS — review matrix, severity rubric, and anomaly register template documented. Actual dependency resolution is unavailable; no package-level review or acceptance is implied. Gate remains NO-GO / SECURITY HOLD.**

## 1. Review scope and principles

The first `package-lock.json` review must establish that the lockfile is a reproducible record of the existing manifest and approved toolchain, not an opportunity to update dependencies.

Review only:
- Lockfile consistency with approved `package.json` and toolchain.
- Resolved versions and dependency graph.
- Package source/registry URLs and integrity metadata.
- Peer, optional, platform-specific, and bundled dependency behavior.
- Material changes relative to manifest and prior evidence.

Out of scope:
- Dependency upgrades/additions/removals.
- Application source changes, SQL, database, auth, or user-data access.
- CI migration to `npm ci` or workflow changes.
- Supabase Staging/Production, credentials, deploy, merge, publishing.
- Running package commands during this milestone.

## 2. Review decision matrix

| Review area | ACCEPT criteria | REJECT / BLOCK criteria | Evidence |
|---|---|---|---|
| Manifest correspondence | Root package identity and declared dependency names/ranges match approved manifest | Manifest drift; added/removed dependency; unexplained root metadata | Manifest comparison |
| Lockfile format | Lockfile format/version is consistent with approved npm toolchain | Unsupported or unexplained format; toolchain mismatch | Lockfile metadata + exact tool versions |
| Direct resolution | Every direct dependency resolves; resolved versions are explainable and satisfy declared constraints | Missing resolution; unexplained version; constraint mismatch | Direct dependency inventory |
| Transitive graph | All graph entries and edges are internally consistent and reviewable | Missing references, malformed entries, unexplained graph discontinuity | Dependency graph summary |
| Registry/source | Sources use approved registry policy; external URLs are expected and reviewed | Unknown registry, unapproved host, unexpected git/file/URL source | Sanitized source inventory |
| Integrity | Integrity hashes present where expected; values consistent with package metadata | Missing/unexpected integrity metadata, invalid or conflicting evidence | Integrity report |
| Peer dependencies | Peer requirements and conflicts understood; no unexplained overrides | Conflicts, overrides, unmet peers with no disposition | Peer dependency review |
| Optional dependencies | Optional behavior documented; platform exclusions understood | Optional package unexpectedly required or unexplained resolution | Optional dependency table |
| Platform-specific | OS/CPU constraints and native package behavior understood | Unexpected native binary or platform-specific package/source | OS/CPU inventory |
| Bundled dependencies | Bundled package contents and provenance understood if present | Unexplained bundled payload or provenance concern | Bundled package notes |
| Scripts/lifecycle | Lockfile generation did not execute scripts; frozen install script exposure assessed separately | Unreviewed install scripts or unsafe/unbounded execution | Script review record |
| Drift/diff | Diff limited to lockfile and separately approved metadata; changes explained | Unrelated files, unexpected large change, dependency drift | Git diff summary |
| Reproducibility | Toolchain/registry conditions captured; frozen install validation separately authorized and evidenced | Missing toolchain evidence or install mutates lock/manifest | Execution evidence |
| Security review | No unresolved high-risk anomaly; reviewer sign-off recorded | Critical/high unresolved anomaly or evidence integrity concern | Anomaly register |
| Final approval | Independent reviewer records decision and rationale | No reviewer, missing evidence, or conditional acceptance treated as final | Decision record |

## 3. Severity and disposition rubric

Severity categories for review triage (not vulnerability scoring):

- **S0 — Critical stop:** possible credential exposure, malicious source/provenance, integrity tampering, scope breach, or protected environment access. Stop immediately; do not continue.
- **S1 — High blocker:** unexplained dependency/version/source, manifest mismatch, major graph anomaly, integrity failure, or unsafe lifecycle-script condition. Reject candidate or block pending evidence.
- **S2 — Medium review:** peer/optional/platform discrepancy, nonstandard but potentially legitimate package metadata, or incomplete source explanation. Requires documented disposition and reviewer acceptance before candidate approval.
- **S3 — Low informational:** benign formatting/metadata differences or explainable expected resolution details. Record; may accept with reviewer rationale.
- **Unclassified:** treat as BLOCKED until assigned severity by reviewer.

No anomaly is automatically waived due to a successful install. ACCEPT requires evidence and rationale.

## 4. Dependency resolution anomaly register

Use one record per anomaly. Do not put credentials or sensitive URLs into this register; use sanitized host/path descriptions and restricted evidence references where needed.

| ID | Package / entry | Category | Expected | Observed | Severity | Evidence ref | Disposition | Owner | Reviewer | Status |
|---|---|---|---|---|---|---|---|---|---|
| A-001 | TBD | Version mismatch | TBD | TBD | TBD | TBD | TBD | TBD | TBD | OPEN |
| A-002 | TBD | Source/registry | TBD | TBD | TBD | TBD | TBD | TBD | OPEN |
| A-003 | TBD | Integrity metadata | TBD | TBD | TBD | TBD | TBD | TBD | OPEN |
| A-004 | TBD | Peer dependency | TBD | TBD | TBD | TBD | TBD | TBD | OPEN |
| A-005 | TBD | Optional/platform | TBD | TBD | TBD | TBD | TBD | TBD | OPEN |
| A-006 | TBD | Graph/diff anomaly | TBD | TBD | TBD | TBD | TBD | TBD | OPEN |

### Register status definitions
- **OPEN:** anomaly identified or awaiting investigation.
- **BLOCKED:** investigation cannot proceed without authorized evidence or scope.
- **DISPOSITIONED:** evidence and rationale documented; pending reviewer decision.
- **ACCEPTED:** reviewer approved documented disposition.
- **REJECTED:** candidate rejected; corrective work requires a separately approved scope.
- **CLOSED:** evidence and final decision retained.

## 5. Required package inventory review fields

| Field | Required |
|---|---|
| Package name | Yes |
| Resolved version | Yes |
| Direct/transitive | Yes |
| Declared range (direct only) | Yes |
| Resolved source host/type | Yes |
| Integrity present/expected | Yes |
| Peer dependencies / conflicts | If applicable |
| Optional status | If applicable |
| OS/CPU constraints | If applicable |
| Native/bundled status | If applicable |
| Lifecycle script exposure | If applicable |
| Reviewer disposition | Yes |

Avoid reproducing full private URLs, token-bearing URLs, or secrets. For evidence, record sanitized source hosts and restricted references.

## 6. Candidate decision worksheet

| Gate | Result | Evidence | Reviewer notes |
|---|---|---|---|
| Authorization scope verified | PENDING | TBD | |
| Baseline and manifest stable | PENDING | TBD | |
| Exact Node/npm captured | PENDING | TBD | |
| Registry policy verified | PENDING | TBD | |
| Direct dependency resolutions reviewed | PENDING | TBD | |
| Transitive graph reviewed | PENDING | TBD | |
| Source URLs reviewed | PENDING | TBD | |
| Integrity metadata reviewed | PENDING | TBD | |
| Peer dependency anomalies resolved | PENDING | TBD | |
| Optional/platform-specific entries reviewed | PENDING | TBD | |
| Lifecycle scripts assessed | PENDING | TBD | |
| Diff scope accepted | PENDING | TBD | |
| S0/S1 anomalies absent/resolved | PENDING | TBD | |
| S2 dispositions approved | PENDING | TBD | |
| Independent reviewer approval | PENDING | TBD | |

Candidate outcome: **PENDING — no candidate exists yet.**

## 7. Review workflow

1. Verify explicit authorization and isolated clean checkout.
2. Capture exact toolchain and registry evidence.
3. Generate candidate lockfile only under separately authorized M31.4.61 scope.
4. Compare root manifest and lockfile metadata.
5. Inventory direct and transitive packages.
6. Review versions, source, integrity, peers, optional/platform and bundled entries.
7. Log each anomaly with severity and evidence.
8. Stop on S0; block on unresolved S1; disposition S2; record S3.
9. Independent reviewer decides ACCEPT / REJECT / NEEDS FOLLOW-UP.
10. Frozen-install validation remains a separate authorization gate.
11. Commit only the approved scope; verify commit and file readback.

## 8. Final decision rules

- **ACCEPT:** all matrix areas pass; no unresolved S0/S1; S2 findings dispositioned; evidence complete; independent reviewer sign-off.
- **REJECT:** material scope violation, untrusted source/provenance, integrity failure, manifest mismatch, or unacceptable unresolved anomaly.
- **NEEDS FOLLOW-UP / BLOCKED:** evidence unavailable, reviewer absent, toolchain/registry unknown, or unresolved anomaly requiring more authorized evidence.
- A successful package install is not itself a security approval.
- Acceptance of the lockfile candidate does not authorize CI transition, deployment, or production operations.

## 9. Current evidence and gate

- Baseline branch head was verified as `d5d55650da5a71644d4fbb228c4f11065a67324e` before this documentation commit.
- This milestone adds only review documentation and templates.
- No actual Lockfile exists in this milestone's evidence.
- No dependency resolution, install, audit, lint, build, test, or CI run was performed.
- No Staging/Production access or deployment was performed.

**Gate: NO-GO / SECURITY HOLD.** The decision matrix is prepared, but package-level acceptance cannot occur until a candidate lockfile exists under separately authorized scope and evidence is reviewed.

## 10. Next milestone

**M31.4.64 — Lockfile Candidate Review Packet Template & Reviewer Sign-off Record.** Document the consolidated candidate-review packet and reviewer sign-off format; remain document-only, with no lockfile generation, install, CI change, or environment access.
