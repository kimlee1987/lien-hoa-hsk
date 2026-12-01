# M31.4.79 — Exception Register Schema, Status Transition Matrix & Audit Event Record Template

**Status:** DOCUMENT-ONLY TEMPLATE  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `113a019989ab4023c995dd4f4e005b67491c2aeb` (M31.4.78)  
**Security posture:** NO-GO / SECURITY HOLD  
**Operational execution:** Not performed

## 1. Purpose

Define a governance template for exception-register fields, lifecycle transitions, and append-only audit-event records. This milestone does not populate a live register, authorize corrections, close gaps, or change gate status.

## 2. Exception Register schema (template)

| Field | Required | Description / allowed recording |
|---|---|---|
| exception_id | Yes | Unique stable ID; unassigned until record creation |
| taxonomy_code | Yes | EX-01 through EX-10 from M31.4.78 |
| title | Yes | Short neutral description |
| affected_record_refs | Yes | IDs/refs or UNRECORDED |
| scope_version | Yes | Scope/version reference or UNRECORDED |
| description | Yes | Factual issue description |
| impact_summary | Yes | Impact assessment or NOT ASSESSED |
| priority | Yes | P0/P1/P2/UNCLASSIFIED, authorized assessment only |
| owner_role | Yes | Role label or UNASSIGNED |
| reviewer_role | Yes | Role label or UNASSIGNED |
| status | Yes | Lifecycle state from section 3 |
| correction_request_ref | Conditional | Reference or UNRECORDED |
| correction_version_ref | Conditional | Version/ref or UNRECORDED |
| disposition_ref | Conditional | Review/disposition reference or UNRECORDED |
| gate_impact_ref | Yes | Reconciliation ref or NOT RECONCILED |
| created_at_utc | Yes | UTC timestamp; UNRECORDED until recorded |
| updated_at_utc | Yes | UTC timestamp; UNRECORDED until recorded |
| audit_event_refs | Yes | Event IDs or UNRECORDED |
| prior_exception_ref | Conditional | Reopen/supersession linkage |
| notes | No | Non-sensitive supporting note |

No field may be filled by inference. Unknowns are marked UNRECORDED, UNASSIGNED, UNVERIFIED, or NOT ASSESSED as appropriate.

## 3. Status set

- **OPEN**
- **TRIAGED**
- **CORRECTION-REQUESTED**
- **SUBMITTED**
- **UNDER-REVIEW**
- **ACCEPTED-CORRECTION**
- **REJECTED-CORRECTION**
- **NEEDS-REVISION**
- **DEFERRED**
- **BLOCKED**
- **REOPENED**

## 4. Status transition matrix

This matrix is a proposed recordkeeping workflow. Transition requires an event record and reviewer/role reference where policy requires; it does not grant authority.

| From | Allowed next state(s) | Record requirement |
|---|---|---|
| OPEN | TRIAGED, BLOCKED | Registration and triage event |
| TRIAGED | CORRECTION-REQUESTED, DEFERRED, BLOCKED | Classification, rationale, routing |
| CORRECTION-REQUESTED | SUBMITTED, BLOCKED, DEFERRED | Correction request reference |
| SUBMITTED | UNDER-REVIEW, BLOCKED | Submission/version reference |
| UNDER-REVIEW | ACCEPTED-CORRECTION, REJECTED-CORRECTION, NEEDS-REVISION, DEFERRED, BLOCKED | Review and disposition reference |
| NEEDS-REVISION | CORRECTION-REQUESTED, BLOCKED, DEFERRED | Revised request and reason |
| REJECTED-CORRECTION | CORRECTION-REQUESTED, REOPENED, BLOCKED | New correction request or reopen reason |
| ACCEPTED-CORRECTION | REOPENED | New information or validity concern and reason |
| DEFERRED | TRIAGED, CORRECTION-REQUESTED, BLOCKED, REOPENED | Revisit reason and authorization reference if applicable |
| BLOCKED | TRIAGED, CORRECTION-REQUESTED, REOPENED | Blocker-resolution record; no inferred clearance |
| REOPENED | TRIAGED, CORRECTION-REQUESTED, BLOCKED | Reopen rationale and reassessment event |

Any transition not listed is **NOT DEFINED** and must not be silently applied. A transition may be rejected or marked BLOCKED pending policy review. No status transition alone closes the underlying security gap or authorizes a gate.

## 5. Audit Event Record template

| Field | Entry |
|---|---|
| event_id | UNASSIGNED |
| exception_id | UNRECORDED |
| event_type | UNRECORDED |
| prior_status | UNRECORDED |
| new_status | UNRECORDED |
| record_version | UNRECORDED |
| actor_role_reference | UNASSIGNED |
| reviewer_role_reference | UNASSIGNED / NOT APPLICABLE |
| timestamp_utc | UNRECORDED |
| rationale | UNRECORDED |
| linked_artifact_refs | UNRECORDED |
| correction_or_disposition_ref | UNRECORDED |
| amendment_or_supersession_ref | UNRECORDED |
| gate_reconciliation_ref | NOT RECONCILED |
| event_integrity_reference | UNRECORDED |

## 6. Event type vocabulary

Administrative event labels include:

- EXCEPTION-CREATED
- EXCEPTION-TRIAGED
- CORRECTION-REQUESTED
- CORRECTION-SUBMITTED
- REVIEW-STARTED
- CORRECTION-ACCEPTED
- CORRECTION-REJECTED
- REVISION-REQUESTED
- EXCEPTION-DEFERRED
- EXCEPTION-BLOCKED
- EXCEPTION-REOPENED
- RECORD-AMENDED
- REFERENCE-RECONCILED

Event names describe record activity only. They are not proof of technical remediation or security approval.

## 7. Integrity, amendments, and audit-history safeguards

- Preserve previous records and versions; append events rather than silently overwriting history.
- Link amendments and superseding versions to their prior record.
- Record role attribution and timestamps; missing values remain explicitly unrecorded.
- Keep rejection, deferment, dissent, and reopening history.
- Do not store secrets or unnecessary sensitive information in register fields.
- Mark unverified references as UNVERIFIED and unresolved items as OPEN/BLOCKED.
- If event sequence or transition is inconsistent, flag it for records review; do not repair by deleting history.

## 8. Gate reconciliation

| Gate | Current status | Register rule |
|---|---|---|
| G0 | BLOCKED | Exception records do not imply governance clearance |
| G1 | BLOCKED | Existing GAP-01–07 statuses remain unchanged without authorized evidence and disposition |
| G2 | NOT RUN | Register activity does not imply test execution |
| G3 | NOT RUN | Record completeness does not imply independent review |
| First-Lock | NOT AUTHORIZED | Exception handling does not grant authorization |

## 9. Current state

- This schema and matrix are templates only; no live register was populated.
- No exception status was transitioned and no audit event was generated for an operational exception.
- No corrections, evidence, or security decisions were reviewed or accepted.
- GAP-01–07 remain OPEN/BLOCKED as previously tracked.
- G0 BLOCKED; G1 BLOCKED; G2/G3 NOT RUN; First-Lock NOT AUTHORIZED.
- NO-GO / SECURITY HOLD remains in force.

## 10. Scope exclusions

Document-only milestone. No operational remediation, evidence collection or review, security testing, database/Supabase changes, access or permission changes, secret access, application code changes, dependency installation, build/lint/test/CI, deployment, merge, publishing, or Production/Staging changes.

## 11. Completion checklist

- [x] Exception Register schema template documented.
- [x] Status set documented.
- [x] Proposed transition matrix documented.
- [x] Audit Event Record template documented.
- [x] Event vocabulary and append-only safeguards documented.
- [x] Gate status and hold conditions documented.
- [ ] Live exception records created — not performed.
- [ ] Operational review / approval — not performed.
