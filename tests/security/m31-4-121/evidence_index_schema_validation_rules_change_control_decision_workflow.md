# M31.4.121 — Evidence Index Schema Validation Rules & Change-Control Decision Workflow

**Status:** Documentation-only governance specification. No validator code, repository settings, environment checks, or remediation executed.
**Repository:** kimlee1987/lien-hoa-hsk
**Branch:** test/m31-4-4-rls-isolated
**Baseline commit:** 70f98a3bc7816df235c1d7237fbbf6712c2f0ca1
**Baseline tree:** b1cb8821e63144043667003cd82465b161cf6480
**Prior milestone:** M31.4.120

## 1. Fresh repository and branch verification

GitHub resolved the target branch to commit `70f98a3bc7816df235c1d7237fbbf6712c2f0ca1`, parent `35d3ce90e57e0e878d942f546fd4156ceaff4a72`. The commit is unsigned/unverified and the branch endpoint reports `protected=false`.

The exact baseline tree `b1cb8821e63144043667003cd82465b161cf6480` was fetched recursively: 406 entries (245 blobs, 161 trees), `truncated=false`. These counts apply only to this tree SHA.

The compare endpoint reports the branch diverged from `main`: 234 commits ahead and 13 behind. Merge base: `fe9e5fa75a829c66050ff5f22c8d33920f7d7b21`; observed main HEAD: `1aa7709d2fd42adadff6d2e50ce2f3254825dbad`. No merge, rebase, reset, force push, branch protection change, or deployment was performed.

M31.4.120 was fetched from the target branch and its blob SHA matched `1711c1301d8a0eb586814bf10b9b7e89a188bbc3`.

## 2. Evidence index schema — required fields

Every evidence record must contain:

| Field | Requirement | Validation rule |
|---|---|---|
| evidence_id | Required | Stable, unique, never recycled |
| record_version | Required | New correction creates a new version; preserve prior |
| finding_id | Required | Existing finding/discrepancy or explicit general-governance label |
| evidence_class | Required vocabulary | SOURCE, OWNER_ATTESTATION, RUNTIME, REVIEW, DECISION |
| evidence_state | Required vocabulary | Controlled states in section 3; no generic PASS |
| origin | Required | Exact source system/type; no credentials or unnecessary personal data |
| environment | Conditional | Exact approved environment label or NOT_APPLICABLE |
| repository_ref | Required for Git evidence | Repository, branch/ref, commit SHA, tree SHA |
| file_identity | Required for file evidence | Exact path and Git blob SHA |
| digest | Required for exported evidence when available | Algorithm and byte representation; distinguish Git blob SHA from SHA-256 |
| observed_at_utc | Required | ISO 8601 UTC; separate observation time from commit time |
| collected_by | Required | Accountable role/approved collector; no invented assignment |
| collection_scope | Required | Method, endpoint/tool, scope, exclusions, limitations |
| approval_ref | Conditional | Mandatory for controlled live evidence; include validity window |
| reviewer | Required before acceptance | Reviewer role/identity and review timestamp |
| disposition | Required after review | ACCEPTED, REJECTED, NEEDS_CLARIFICATION, SUPERSEDED |
| retention_access | Required | Approved retention and access classification |
| supersedes | Conditional | Prior evidence ID/version |
| decision_ref | Conditional | Linked authorized gate/exception decision |

### 2.1 Format and integrity checks

1. IDs are non-empty, unique and never reused.
2. SHA values identify their algorithm and object type. A Git blob SHA is not an independent SHA-256 digest.
3. Commit/tree/blob/path must be consistent with the pinned ref.
4. Timestamps use UTC and distinguish collection time from source commit time.
5. URLs and paths must be exact retrieved references, never guessed.
6. Redactions and collection limitations are recorded; do not store secrets, tokens, or unnecessary PII.
7. Preserve raw source response separately from normalized summary and link them.
8. Digest mismatch, unavailable source, incomplete response, or ambiguity yields CONFLICT or UNKNOWN.
9. Schema validity proves only record completeness, not the security claim.

## 3. Controlled evidence states and transitions

- **SOURCE-VERIFIED:** exact repository/source artifact and identity verified.
- **OWNER-ATTESTED:** traceable attestation from an authorized owner.
- **RUNTIME-OBSERVED:** approved, scoped runtime observation exists.
- **RECONCILED:** independent sources compared and material differences resolved.
- **UNKNOWN:** absent, incomplete, ambiguous, or insufficient evidence.
- **NOT TESTED:** no test was performed.
- **BLOCKED:** authorization, safety, privacy, or dependency gate prevents activity.
- **CONFLICT:** authoritative sources disagree.
- **STALE:** prior evidence no longer supports a current-state claim.
- **NOT APPLICABLE:** documented rationale establishes non-applicability.

Transition rules:

1. UNKNOWN can advance only when new evidence satisfies the relevant class and review criteria.
2. BLOCKED remains blocked until the exact prerequisite is removed by an authorized decision.
3. NOT TESTED can become an observed/tested state only after explicit authorization and actual scoped execution evidence. This document grants no test authorization.
4. CONFLICT becomes RECONCILED only with recorded competing sources, resolution method, reviewer and residual limitations.
5. Accepted evidence can become STALE when a freshness trigger occurs.
6. Rejected evidence cannot support a gate decision; corrected submissions are new versions.
7. Commit messages, filenames, comments, drafts and templates do not prove deployment or runtime state.
8. Gate outcomes are separate decisions by the authorized gate authority; there is no generic evidence-index PASS state.

## 4. Versioning and stale-evidence handling

Evidence is append-only. Corrections create a new version linked to the superseded record; never overwrite historical observations.

| Event | Required action |
|---|---|
| New observation | Create a new evidence record and pin its origin |
| Metadata correction | New version, correction reason, predecessor link |
| Digest mismatch | Open integrity discrepancy; preserve both values and raw evidence |
| Evidence stale | Mark STALE/REVIEW_REQUIRED and identify trigger |
| Superseded | Link successor and reason; preserve prior record |
| Withdrawn | Record authority, reason, date and dependent decisions |
| Source unavailable | Record failure and last verified observation; do not infer current validity |

Freshness is claim-specific. Git objects pinned by SHA remain identifiable, but current branch protection, runtime authorization and deployed database claims may become stale after system changes. Each evidence class needs an approved review trigger/age; no universal duration is invented here.

Re-review triggers include branch HEAD/ancestry changes, changed or missing blob, changed ruleset/protection, new migration attestation, environment identity changes, authorization/data-classification changes, reviewer conflicts, and unavailable or contradictory sources.

## 5. Reviewer independence and separation of duties

Before acceptance, reviewer records whether they authored/collected evidence, performed or approved the change/test, have a conflict, and possess the required authority.

The author/collector cannot be the sole independent reviewer of their own evidence. The operator cannot approve their own change. If separation is impractical, record the exception, approving authority and residual risk. Roles remain UNASSIGNED until nominated and accepted by the owner; this milestone assigns no people or permissions.

## 6. Change-control decision workflow

| Stage | Required record | Authority | Failure outcome |
|---|---|---|---|
| 1. Intake | Change ID, purpose, assets, risk, requested scope | Service/repository owner | REJECT / NEEDS_CLARIFICATION |
| 2. Boundary review | Exact project/environment, data class, Production exclusion, synthetic-only assurance if relevant | Security and privacy authorities | BLOCKED |
| 3. Baseline | Pinned commit/tree/blob, evidence index, pre-change state | Evidence custodian | BLOCKED if provenance incomplete |
| 4. Impact review | Authorization, RLS, data integrity, availability, privacy, rollback | Independent security reviewer | REJECT / NEEDS_CLARIFICATION |
| 5. Approval | Explicit permitted/prohibited actions, window, operator, reviewer, expiry | Authorized owner/change authority | BLOCKED until approved |
| 6. Execution record | Actual actions, operator, timestamps, deviations | Approved operator | NOT EXECUTED absent valid approval |
| 7. Independent verification | Expected vs observed result, digests, exceptions | Independent reviewer | HOLD on mismatch |
| 8. Closure | Residual risk, unresolved findings, rollback, evidence references | Security gate authority | NO-GO / HOLD if unmet |

Approval must be specific and time-bounded. Source-review authorization does not authorize live reads, tests, database changes, Auth/account changes, provisioning, secrets access, deployment, merge, publishing, or configuration changes. Remediation/configuration changes require separate explicit approval.

### 6.1 Mandatory approval fields

- Change ID and linked finding IDs.
- Exact repository/project/environment and resources.
- Data classes in scope.
- Explicit permitted and prohibited actions.
- Synthetic-only assurance and its basis, if relevant.
- Testcase identifiers and scope, if testing is requested.
- Start/end window and timezone.
- Named operator and independent reviewer.
- Approving authority and timestamp.
- Stop/rollback conditions and escalation path.
- Expiration/revocation conditions.
- Evidence and decision references.

Missing any mandatory field means the request is incomplete and remains BLOCKED. Silence, prior work or broad automation instructions are not approval.

## 7. Decision and exception controls

Each exception requires an ID, reason, affected controls, risk owner, compensating controls, approval authority, expiry/review date and closure evidence. Exceptions cannot waive hard boundaries or convert BLOCKED/NOT TESTED to PASS.

The authorized decision authority selects ACCEPT, ACCEPT WITH RESIDUAL RISK (only where policy permits), REJECT, DEFER, or HOLD. A decision is effective only with recorded authority and evidence references.

## 8. Current status and blockers

| Area | Status | Notes |
|---|---|---|
| M31.4.120 baseline provenance | SOURCE-VERIFIED | Branch, commit, tree and prior file identity checked |
| Evidence schema specification | DOCUMENTED | No executable validator implemented |
| State-transition policy | DOCUMENTED | Does not change existing finding states |
| Reviewer independence | DOCUMENTED | Role holders remain UNASSIGNED |
| Change-control workflow | DOCUMENTED | No change approval granted |
| Branch protection | BLOCKED / NOT CONFIGURED | Branch endpoint reports protected=false |
| Commit signing | NOT VERIFIED | Baseline commit reports unsigned |
| Branch divergence | SOURCE-VERIFIED / DISPOSITION OPEN | 234 ahead, 13 behind; no integration performed |
| Role schema/deployment provenance | UNKNOWN | No new deployed evidence |
| Effective RLS/runtime authorization | NOT TESTED / BLOCKED | No live access or test authorization |
| Staging synthetic-only assurance | BLOCKED | No reconfirmation or identity/PII inspection |

## 9. Hard security boundaries

Production project ref `kpqvmfmcbhqdkhukknfk` remains excluded and was not accessed. Staging project ref `nacgwurchpnqdjrnmbaj` was not accessed or reconfirmed for testing. No identities/PII were inspected.

No database reads/writes, SQL execution, migrations, Auth/account changes, provisioning, secrets retrieval, active security tests, synthetic writes, deployments, merges, publishing, branch protection changes, or remediation were performed.

Any future live read-only check or test requires explicit scoped owner approval naming exact project, synthetic-only assurance, testcase/scope, window, operator, reviewer and permission. Remediation/configuration changes require separate approval.

## 10. Security gate

**NO-GO / SECURITY HOLD.** This milestone defines governance and validation requirements only. It does not implement a validator, verify runtime controls, close discrepancies, or establish a security pass.

## 11. Next milestone

**M31.4.122 — Evidence Lifecycle Operating Procedure & Reviewer Decision Record Templates**

Continue documentation-only work: create concise operator/reviewer record templates, define handoff and escalation, and map each required decision to the evidence fields above. Do not implement executable validation or alter repository/environment configuration without separate approval.
