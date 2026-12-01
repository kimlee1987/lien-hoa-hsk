# M31.4.78 — Remediation Decision Record Exception Taxonomy & Correction Workflow

**Status:** DOCUMENT-ONLY TEMPLATE  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `201d2f50b91177595de57882926e4d6120b9804e` (M31.4.77)  
**Security posture:** NO-GO / SECURITY HOLD  
**Operational execution:** Not performed

## 1. Purpose and scope

Define a consistent taxonomy for exceptions in remediation decision records and a controlled correction workflow. This document establishes recordkeeping expectations only; it does not approve exceptions, authorize remediation, validate evidence, or change gate states.

## 2. Exception taxonomy

Use a unique Exception ID and record category, affected record(s), scope, description, impact, discovery reference, requested disposition, owner role, reviewer role, timestamps, and lifecycle status. Categories:

- **EX-01 — Missing mandatory field:** required metadata or decision field absent.
- **EX-02 — Broken/unresolved reference:** linked record or artifact cannot be resolved or its reference is unverified.
- **EX-03 — Scope/version mismatch:** record, finding, submission, or evidence version/scope inconsistent.
- **EX-04 — Authority/reviewer deficiency:** authority, reviewer role, or required approval reference missing or unverified.
- **EX-05 — Conflict/dissent deficiency:** conflict-of-interest, recusal, or dissent record incomplete where applicable.
- **EX-06 — Gate reconciliation inconsistency:** gate mapping, prerequisite, or status record contradictory or absent.
- **EX-07 — Audit/history deficiency:** amendment, supersession, or trace history incomplete.
- **EX-08 — Evidence metadata deficiency:** provenance, integrity reference, classification, or lifecycle metadata missing or unverified.
- **EX-09 — Duplicate/ambiguous record:** duplicate identifiers or ambiguous record ownership/meaning.
- **EX-10 — Other documented exception:** use only with explanation and reviewer classification.

Taxonomy entries are administrative labels, not findings of technical security defects.

## 3. Exception severity and handling priority

Priority must be assigned by authorized reviewers under the applicable policy; this template does not prescribe risk acceptance. For tracking, use:

- **P0 / Gate-blocking:** exception prevents reliable review or gate reconciliation; status remains blocked.
- **P1 / Decision-material:** affects decision validity, scope, authority, evidence linkage, or traceability; do not treat the decision as complete until resolved or formally dispositioned under approved policy.
- **P2 / Record-quality:** administrative deficiency with documented rationale for its impact assessment; must remain visible and traceable.
- **Unclassified:** priority not assessed; cannot be represented as resolved.

No exception category or priority is itself permission to bypass a control.

## 4. Correction workflow

1. **Register:** create an Exception ID; link the affected decision, finding, submission, evidence version, and gate record where known.
2. **Triage:** mark category, priority, impact, and whether the issue blocks review; assign a role-based owner and reviewer without inventing names.
3. **Correction request:** describe the missing/incorrect item, requested correction, required reference, and expected record format. Avoid embedding sensitive data in the request.
4. **Corrected submission:** create a new version or amendment record; preserve the original record. Never silently overwrite decision history.
5. **Review:** reviewer checks the correction against the checklist and verifies references at the record level. A checklist completion is not a security validation.
6. **Disposition:** record ACCEPTED-CORRECTION, REJECTED-CORRECTION, NEEDS-REVISION, DEFERRED, or BLOCKED, with rationale and reviewer reference.
7. **Reconciliation:** update exception status and linked decision/gate register only when supported by the required record and authority.
8. **Audit:** retain the exception, request, versions, disposition, timestamps, and links in append-only history.
9. **Reopen:** reopen when new information, a broken reference, scope drift, or a later review invalidates prior record completeness.

## 5. Correction record template

| Field | Entry |
|---|---|
| Exception ID | Unassigned |
| Category | Unclassified |
| Priority | Unassessed |
| Affected record IDs | Unrecorded |
| Scope / version | Unrecorded |
| Description | Unrecorded |
| Impact assessment | Unrecorded |
| Correction requested | Unrecorded |
| Owner role | Unassigned |
| Reviewer role | Unassigned |
| Request reference / timestamp | Unrecorded |
| Corrected version reference | Unrecorded |
| Review disposition | NOT REVIEWED |
| Rationale | Unrecorded |
| Gate impact | NOT RECONCILED |
| Audit-history reference | Unrecorded |
| Status | OPEN |

## 6. Status lifecycle

Permitted tracking labels:

- **OPEN** — registered and pending triage/correction.
- **TRIAGED** — category and priority recorded.
- **CORRECTION-REQUESTED** — correction request issued in the record.
- **SUBMITTED** — corrected version submitted, not yet reviewed.
- **UNDER-REVIEW** — review is in progress.
- **ACCEPTED-CORRECTION** — correction record accepted for completeness purposes only; does not close the underlying gap or approve security.
- **REJECTED-CORRECTION** — correction not accepted; rationale recorded.
- **NEEDS-REVISION** — additional correction requested.
- **DEFERRED** — deferred with reason and authorized reference, if applicable.
- **BLOCKED** — review cannot proceed.
- **REOPENED** — previously dispositioned exception reopened with new reason/reference.

Transitions must be recorded, timestamped, and attributable to a role/reference. Do not erase or rewrite prior transitions.

## 7. Review routing and segregation

Proposed role-based routing (roles are not assigned persons):

- Recorder / Audit Custodian: registers and preserves the exception history.
- Gap Owner: supplies correction material.
- Evidence Reviewer: checks record linkage and checklist completeness.
- Policy / Records Owner: confirms applicable recordkeeping requirements.
- Security / Risk Reviewer: assesses impact within approved scope.
- Independent Reviewer: reviews material correction/disposition where required.
- Board / decision authority: handles decision-material disposition under approved governance.

Conflicts, recusals, and dissent must be recorded where applicable. No role assignment or authority appointment is implied by this template.

## 8. Append-only amendment rules

- Preserve original record and submitted version.
- Corrections must create a dated amendment or new version with a reason and author-role reference.
- Link amendment to the superseded record; avoid deletion or silent replacement.
- Preserve rejection, dissent, deferment, reopening, and prior dispositions.
- Any decision change must be separately recorded and reconciled with the gate register.
- If integrity or provenance cannot be established, mark the reference UNVERIFIED and keep the exception open or blocked.

## 9. Gate reconciliation safeguards

| Gate | Current status | Exception impact rule |
|---|---|---|
| G0 | BLOCKED | Governance/record exceptions remain visible; no inferred clearance |
| G1 | BLOCKED | Existing GAP-01–07 statuses unchanged absent authorized evidence and disposition |
| G2 | NOT RUN | No exception disposition implies test execution |
| G3 | NOT RUN | No correction acceptance implies independent review completion |
| First-Lock | NOT AUTHORIZED | No exception process authorizes First-Lock |

Gate status changes require the applicable decision/evidence and authority records; this document is not such a record.

## 10. Audit trail requirements

Record event ID, Exception ID, event type, prior/new status, record version, role reference, timestamp (UTC), rationale, linked artifact references, and amendment/supersession relationship. Missing values must be marked **UNRECORDED**, not inferred. Do not include secrets or unnecessary personal data.

## 11. Current state

- No actual exception register has been populated by this milestone.
- No exception has been triaged, corrected, accepted, rejected, or closed.
- No remediation evidence was collected or reviewed.
- No board resolution or security authorization was issued.
- GAP-01–07 remain OPEN/BLOCKED as previously tracked.
- G0 BLOCKED; G1 BLOCKED; G2/G3 NOT RUN; First-Lock NOT AUTHORIZED.
- NO-GO / SECURITY HOLD remains in force.

## 12. Scope exclusions

This milestone is document-only. No operational remediation, security testing, evidence collection, access/permission changes, database or Supabase actions, secret access, application code changes, dependency installation, build/lint/test/CI, deployment, merge, publishing, or production/staging changes were performed or authorized.

## 13. Completion criteria for this document milestone

- [x] Exception taxonomy documented.
- [x] Correction workflow documented.
- [x] Correction record template defined.
- [x] Status lifecycle and routing documented.
- [x] Append-only amendment and audit-history expectations documented.
- [x] Gate safeguards and current hold status documented.
- [ ] Actual exceptions populated and reviewed — not performed.
- [ ] Governance or security approval — not granted.
