# M31.4.122 — Evidence Lifecycle Operating Procedure & Reviewer Decision Record Templates

**Status:** Documentation-only operating procedure and record templates. No live environment access, database inspection, active security test, configuration change, remediation, deployment, merge, or publication performed.
**Repository:** kimlee1987/lien-hoa-hsk
**Branch:** test/m31-4-4-rls-isolated
**Baseline branch HEAD:** 64d84c440b95b22364a2e319fad20f9b78dea036
**Prior milestone:** M31.4.121
**Prepared:** 2027-01-02

## 1. Fresh source and branch verification

The GitHub branch endpoint resolved `test/m31-4-4-rls-isolated` to commit `64d84c440b95b22364a2e319fad20f9b78dea036`. The commit message is `docs(security): add M31.4.121 evidence schema and change-control workflow`; its parent is `70f98a3bc7816df235c1d7237fbbf6712c2f0ca1`. GitHub reports the branch as not protected and the commit signature as unsigned/unverified.

The M31.4.121 document was fetched from the target branch and its blob SHA matched `46cc2d2cf4f5555070e93f9429780e36b983d6b7`.

These are repository-level observations only. They do not establish any deployed database state, effective RLS policy, runtime authorization, or security test result.

## 2. Purpose and operating principles

This procedure governs the lifecycle of security evidence from intake through review, retention, supersession, and finding closure.

Mandatory principles:

1. Preserve source provenance and original evidence.
2. Use append-only records; corrections create a new version.
3. Separate collection, operation, review, and gate-decision responsibilities.
4. Record scope and authorization before any activity that touches an environment.
5. Treat missing, stale, conflicting, or unapproved evidence as unresolved.
6. Never infer a PASS from silence, a Git commit, a planned test, or a blocked activity.
7. Keep Production and Staging boundaries explicit in every record.
8. Minimize data: do not collect identities or PII when synthetic-only assurance is absent.

## 3. Evidence lifecycle operating procedure

### Stage 0 — Authorization and scope gate

Before any environment-facing activity, the record must include all of the following:

- Exact project identifier and environment.
- Explicit confirmation that the target is the intended non-production project.
- Owner attestation that the data is synthetic-only, with the scope and basis of that assurance.
- Exact testcase or observation scope.
- Approved time window, including timezone.
- Named operator and independent reviewer.
- Explicit permission for the specific read-only check or test.
- Separate approval for any remediation or configuration change.

If any field is absent, contradictory, or expired, set the activity to **BLOCKED**. Do not connect to the environment, inspect identities/PII, run tests, or perform writes.

For this track, Production project `kpqvmfmcbhqdkhukknfk` is prohibited. Staging project `nacgwurchpnqdjrnmbaj` remains unconfirmed for synthetic-only assurance and test authorization. This document does not grant or imply authorization.

### Stage 1 — Evidence intake

The collector creates a new evidence ID and records:

| Field | Required content |
|---|---|
| evidence_id | Stable unique identifier |
| finding_id | Related discrepancy/finding |
| evidence_class | SOURCE, OWNER_ATTESTATION, RUNTIME_OBSERVATION, REVIEW_RECORD, or GOVERNANCE |
| source_locator | Exact repository path, commit URL, or approved evidence reference |
| source_digest | Git blob SHA and/or independently computed SHA-256 |
| collected_at_utc | UTC timestamp |
| collected_by_role | Approved role; do not invent a person |
| environment | NOT_APPLICABLE for repository-only evidence, otherwise exact approved environment |
| scope | What the evidence covers and explicitly excludes |
| sensitivity | Public, internal, confidential, or restricted |
| limitations | Missing context, truncation, stale state, or other caveats |

Do not place secrets, credentials, access tokens, personal data, or raw identity records in the evidence index.

### Stage 2 — Integrity and provenance review

The reviewer checks:

- The source locator resolves to the intended repository and ref.
- Commit and parent relationships match GitHub metadata.
- The file content is read back from the same ref.
- The returned blob SHA matches the recorded blob SHA.
- Any independent digest is computed from the exact retrieved bytes.
- The evidence date and scope are explicit.
- Claims do not exceed what the source proves.

A Git source check may be marked SOURCE-VERIFIED only for the repository artifact itself. It cannot be promoted to OWNER-ATTESTED or RUNTIME-OBSERVED without the corresponding evidence class.

### Stage 3 — Independent review

The reviewer records one decision: ACCEPT, REJECT, DEFER, or HOLD.

The reviewer must be distinct from the collector and operator for the evidence under review. If independence cannot be established, record **REVIEWER-INDEPENDENCE-UNCONFIRMED** and choose HOLD.

The reviewer checks factual accuracy, provenance, scope, completeness, data minimization, conflicts, and whether the conclusion is supported by the evidence. The reviewer must not silently rewrite the collector's record; corrections are appended as a new version.

### Stage 4 — Finding-level reconciliation

For each finding:

1. List the evidence records and their versions.
2. Map each record to the exact acceptance criterion.
3. Identify contradictory or superseded records.
4. Record missing evidence and dependencies.
5. Distinguish source verification from owner attestation and runtime observation.
6. Keep the finding UNKNOWN, BLOCKED, NOT TESTED, STALE, or CONFLICT while any required criterion is unmet.

A finding may be proposed for closure only when every required criterion has current, independently reviewed evidence and the authorized Security Gate Authority records the decision.

### Stage 5 — Retention, supersession, and access

- Preserve the original record and every subsequent version.
- Mark replaced records SUPERSEDED; do not delete or overwrite them as part of ordinary correction.
- Record the reason, author role, timestamp, and replacement evidence ID.
- Restrict access according to sensitivity and least privilege.
- Apply the organization's approved retention schedule; if none is documented, record RETENTION-POLICY-UNCONFIRMED and escalate rather than inventing a period.
- Do not store raw PII or secrets in this evidence system.

### Stage 6 — Escalation

Escalate to the Security Gate Authority and relevant owner when:

- Evidence conflicts or provenance cannot be established.
- A reviewer is not independent.
- An approval is missing, expired, or outside scope.
- A record contains unexpected personal data or secrets.
- A proposed action crosses the Production/Staging boundary.
- A finding is being proposed for closure without all acceptance criteria.

Escalation does not authorize the blocked activity. Preserve the blocker and await separately scoped authorization.

## 4. Reviewer decision record template

Copy this template for each independent review:

```text
REVIEW RECORD
review_id:
evidence_id:
evidence_version:
finding_id:
reviewer_role:
reviewer_identity_reference: [approved reference only; no personal data in public index]
reviewed_at_utc:
independence_check: CONFIRMED | UNCONFIRMED | CONFLICT
scope_reviewed:
source_locator:
source_digest:
provenance_result: VERIFIED | NOT_VERIFIED | CONFLICT
integrity_result: VERIFIED | NOT_VERIFIED | NOT_APPLICABLE
limitations:
decision: ACCEPT | REJECT | DEFER | HOLD
rationale:
required_follow_up:
supersedes_review_id:
approval_reference:
```

Decision semantics:

- **ACCEPT:** This evidence record is acceptable for the stated criterion and scope only. It does not by itself close the finding or grant a security PASS.
- **REJECT:** Evidence is invalid, irrelevant, materially incomplete, or fails integrity/provenance review. Preserve it and explain why.
- **DEFER:** Review cannot be completed yet; state the missing input and review deadline/trigger if known.
- **HOLD:** A safety, authorization, independence, privacy, or material-conflict condition prevents a decision.

## 5. Operator handoff record template

```text
OPERATOR HANDOFF
handoff_id:
change_or_activity_id:
project_id:
environment:
authorization_reference:
synthetic_only_attestation_reference:
approved_scope:
excluded_scope:
approved_window_start_utc:
approved_window_end_utc:
operator_role:
independent_reviewer_role:
precondition_check:
activity_state: NOT_STARTED | BLOCKED | AUTHORIZED | EXECUTED | ABORTED
execution_reference:
result_summary:
unexpected_conditions:
data_minimization_confirmation:
handoff_from_role:
handoff_to_role:
handed_off_at_utc:
review_record_id:
```

Do not mark AUTHORIZED or EXECUTED unless the exact scoped permission and all prerequisites are present. This template is not itself an authorization instrument.

## 6. Finding closure record template

```text
FINDING CLOSURE DECISION
finding_id:
finding_title:
closure_proposed_by_role:
closure_proposed_at_utc:
acceptance_criteria:
evidence_ids_and_versions:
source_provenance_review_ids:
owner_attestation_references:
runtime_observation_references:
unresolved_conflicts:
residual_risks:
privacy_review_reference:
independent_reviewer_role:
independent_review_id:
security_gate_authority_role:
gate_decision: PASS | NO_GO | HOLD | DEFER
gate_decision_rationale:
decision_at_utc:
reopen_conditions:
```

The gate decision field must remain NO_GO, HOLD, or DEFER when criteria are unmet. A record marked PASS requires genuine, current, scoped evidence and the authorized independent decision; documentation completion alone is insufficient.

## 7. Decision and escalation matrix

| Condition | Required decision | Next action |
|---|---|---|
| Source path and digest match, repository scope only | ACCEPT for SOURCE criterion only | Preserve source record |
| Digest mismatch or ref ambiguity | HOLD / CONFLICT | Re-fetch authorized source and investigate |
| Owner deployment attestation absent | DEFER / UNKNOWN | Request owner evidence through approved process |
| Runtime check lacks explicit scope approval | HOLD / BLOCKED | Do not perform the check |
| Synthetic-only assurance unconfirmed | HOLD / BLOCKED | Do not inspect identities/PII or access Staging |
| Reviewer independence unconfirmed | HOLD | Assign an independent reviewer through governance |
| Evidence is superseded | DEFER current use | Review the replacement version |
| Acceptance criteria fully evidenced and independently reviewed | Closure may be proposed | Security Gate Authority decides |

## 8. Current known blockers and non-claims

- Production `kpqvmfmcbhqdkhukknfk`: prohibited; no access.
- Staging `nacgwurchpnqdjrnmbaj`: synthetic-only assurance and scoped test authorization remain unconfirmed; no access or tests.
- `user_roles` DDL provenance: UNKNOWN based on prior repository-only review; not a database absence claim.
- Migration deployment proof: not established by Git history alone.
- Effective RLS and runtime authorization: NOT TESTED.
- Audit backend: pending evidence.
- Branch protection: GitHub branch endpoint reported `protected=false` at the baseline read.
- Commit signing: baseline commit reported unsigned/unverified.

No remediation, repository settings change, environment check, database operation, Auth/account change, secrets retrieval, deployment, merge, publishing, or active security test is authorized by this document.

## 9. Public governance references

Reviewed 2027-01-02:

- GitHub Docs — Available rules for rulesets: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets
- GitHub Docs — About rulesets: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets
- GitHub Docs — About protected branches: https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches

These public references describe available GitHub controls; they do not confirm that any control is enabled on this repository.

## 10. Completion criteria for M31.4.122

- Operating procedure covers authorization, intake, integrity, independent review, reconciliation, retention, and escalation.
- Reviewer decision, operator handoff, and finding closure templates are included.
- Blocked environment activity is explicitly prohibited absent scoped approval.
- No identity/PII or secret collection is introduced.
- The document is committed to the specified branch and fetched back.
- Commit and blob identifiers are recorded only after GitHub confirms them.

**Next milestone:** M31.4.123 — Evidence Review Sampling Plan & Finding Closure Readiness Checklist (documentation-only).
