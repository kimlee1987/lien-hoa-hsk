# M31.4.73 — First-Lock Evidence Lifecycle Control Matrix & Policy Compliance Mapping

**Status:** DOCUMENT-ONLY CONTROL MATRIX  
**Security decision:** BLOCKED / NO-GO / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** M31.4.72 commit `b42f7204db295200a20ce9045dd07238d8f90848`  

## 1. Purpose

Map evidence lifecycle stages to control objectives, accountable roles, expected records, policy mapping, review criteria, and gate effects. This matrix is a planning artifact only; controls are not tested or certified by this milestone.

## 2. Lifecycle control matrix

| Lifecycle stage | Control objective | Owner role (proposed) | Required record / evidence | Review / exit criteria | Status |
|---|---|---|---|---|---|
| Create / collect | Purpose and scope are approved; evidence source identified | Evidence Owner | Evidence ID, source, scope, timestamp, collection method/reference | Relevant, scoped, authorized source documented | NOT IMPLEMENTED |
| Sanitize | Sensitive data minimized and removed before share | Data Steward | Sanitization record, method, reviewer, timestamp | No prohibited sensitive content identified by review | NOT IMPLEMENTED |
| Index / register | Artifact traceable to requirement and immutable reference | Evidence Owner | Index entry, source/version, provenance | Complete metadata and stable reference | NOT IMPLEMENTED |
| Review | Evidence validity, relevance, freshness and consistency assessed | Independent Reviewer | Review findings and disposition | Review criteria met; findings resolved or explicitly blocked | NOT IMPLEMENTED |
| Accept / decision | Review-purpose acceptance recorded; approval authority distinct | Decision Authority | Decision ledger, rationale, conditions | Proper authority, scope, conditions and validity recorded | NOT IMPLEMENTED |
| Condition tracking | Conditions have owners, due/trigger, status and closure proof | Condition Owner | Conditions register and closure references | Conditions closed or decision remains blocked per policy | NOT IMPLEMENTED |
| Supersede / correct | Prior record retained; replacement/correction linked | Evidence Owner / Audit Owner | New version/event, supersedes/corrects reference, reason | Traceability preserved and impact reviewed | NOT IMPLEMENTED |
| Archive | Preserve approved records and retrieval metadata | Records Owner | Archive ref, class, access/retention metadata | Retrieval, integrity reference and access restrictions documented | NOT IMPLEMENTED |
| Retention review / hold | Apply approved schedule; identify holds and exceptions | Records Owner / Policy Owner | Retention review, hold/exception record | Schedule approved; hold status checked | NOT IMPLEMENTED |
| Dispose | Authorized disposal only after holds/dependencies checked | Records Owner | Approval, disposal method/ref, date, verification, audit event | Authorized disposal verified and recorded | NOT IMPLEMENTED |
| Audit / compliance review | Assess control design, operation, gaps and evidence | Independent Auditor | Compliance mapping, findings, remediation disposition | Findings reviewed and evidence-backed | NOT IMPLEMENTED |
| Handoff | Transfer package safely to authorized recipient | Package Owner | Handoff checklist, recipient role, package version, receipt | Scope and access confirmed; gaps disclosed | NOT IMPLEMENTED |

## 3. Policy compliance mapping

| Policy area | Related policy / milestone | Compliance question | Evidence needed | Current disposition |
|---|---|---|---|---|
| Authorization & scope | M31.4.68–70 | Is authorization explicit, current, bounded and reviewed? | Request, approval, checklist, ledger | BLOCKED — no authorization recorded |
| Evidence index & traceability | M31.4.71 | Can each evidence artifact be traced end-to-end? | Index and link validation | TEMPLATE ONLY |
| Retention & versioning | M31.4.72 | Is the schedule approved and version/supersession controlled? | Approved schedule and version records | NOT APPROVED |
| Sanitization & privacy | M31.4.71–72 | Is evidence minimized and sanitized before handoff? | Sanitization record and review | NOT PERFORMED |
| Audit integrity | M31.4.71–72 | Are chronology, provenance, and correction history coherent? | Audit log and integrity review | NOT TESTED |
| Access & storage | M31.4.72 | Is evidence stored in approved access-controlled location? | Policy and access review record | NOT CONFIGURED / NOT REVIEWED |
| Archival & retrieval | M31.4.72 | Can authorized records be retrieved while retained? | Archive policy and retrieval review | NOT IMPLEMENTED |
| Holds & exceptions | M31.4.72–73 | Are holds/exceptions authorized, scoped and tracked? | Hold/exception register | TEMPLATE / NO ENTRIES VERIFIED |
| Disposal | M31.4.72–73 | Is disposal approved, verified and recorded? | Disposal record and audit event | NOT PERFORMED |
| Independent review | M31.4.70–73 | Are reviewers independent and decisions documented? | Reviewer assignment, findings, decision | NOT ASSIGNED / NOT PERFORMED |

## 4. Lifecycle status definitions

- **NOT IMPLEMENTED:** Control design or operational procedure has not been established/verified.
- **TEMPLATE ONLY:** A document template exists; no actual evidence or operation is claimed.
- **NOT APPROVED:** Required policy/authority approval is absent.
- **NOT PERFORMED:** Activity has not been conducted in this milestone.
- **BLOCKED:** Required prerequisites, authority, evidence, or scope are missing.
- **VERIFIED:** Use only after an authorized reviewer records evidence-backed verification. No control is marked VERIFIED in this matrix.

## 5. Lifecycle exception register (template)

| Exception ID | Control / stage | Description | Risk / impact | Authority reference | Compensating control | Owner role | Start / expiry UTC | Review status | Closure evidence |
|---|---|---|---|---|---|---|---|---|
| EX-___ |  |  |  |  |  |  | PENDING |  |

No exceptions are approved or recorded as active in this milestone. Exceptions must not waive authorization or scope requirements without explicit approved authority.

## 6. Compliance gaps and disposition

| Gap ID | Control | Gap | Required action (planning only) | Owner role | Status |
|---|---|---|---|---|---|
| GAP-01 | Retention | Retention schedule lacks approval | Obtain policy-owner and required legal/records review | Policy Owner | OPEN |
| GAP-02 | Evidence | Actual evidence package absent | Do not collect until prerequisites and authority are approved | Evidence Owner | BLOCKED |
| GAP-03 | Sanitization | Sanitization not performed/verified | Define approved method and reviewer | Data Steward | OPEN |
| GAP-04 | Integrity | Digest/provenance checks not performed | Define approved integrity process; verify only within future scope | Audit Owner | OPEN |
| GAP-05 | Access | Storage/access review not performed | Define approved storage and role access review | Records Owner | OPEN |
| GAP-06 | Lifecycle | Archive/retention/hold/disposal controls not operationally verified | Review approved procedures and records | Records Owner | OPEN |
| GAP-07 | Authorization | Request not submitted; approval absent | Complete formal request and review outside this document-only milestone | Request Owner | BLOCKED |

## 7. Gate effect and compliance review

- Any missing authorization, unapproved scope, mandatory evidence gap, unreviewed sensitive material, stale/contradictory record, or unresolved blocking finding keeps readiness **BLOCKED**.
- `READY FOR REVIEW` is a packet-completeness state, not an execution authorization.
- No control is certified as compliant or operationally effective by this document.
- Gate G0 remains blocked; G1 remains blocked; G2/G3 are not run.

## 8. Current status

- Lifecycle matrix: DOCUMENTED
- Compliance mapping: DOCUMENTED
- Exception register: TEMPLATE ONLY
- Actual evidence collection: NONE
- Retention policy approval: NOT RECORDED
- Sanitization/integrity/access review: NOT PERFORMED
- Archive/disposal operation: NOT PERFORMED
- Authorization: NOT SUBMITTED / NOT APPROVED
- Decision: NO-GO / SECURITY HOLD

## 9. Scope boundaries

Document-only milestone. No operational evidence collection or lifecycle actions; no database/Supabase access, secret retrieval, environment or repository permission changes, installs, lockfile generation, CI, lint/build/test, deployment, merge, publishing, archival, or disposal. Staging and Production remain excluded. Any future activity requires separate explicit authorization and reviewed scope.

## 10. Review fields

- Policy owner: _____________________ Date (UTC): __________
- Control owner review: ______________ Date (UTC): __________
- Independent reviewer: ______________ Date (UTC): __________
- Compliance disposition: ______________________________
- Open gaps / exceptions: ______________________________
