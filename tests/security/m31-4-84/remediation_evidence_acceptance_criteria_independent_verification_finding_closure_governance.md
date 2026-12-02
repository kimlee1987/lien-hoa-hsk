# M31.4.84 — Remediation Evidence Acceptance Criteria, Independent Verification Record & Finding Closure Governance

**Status:** DOCUMENT-ONLY GOVERNANCE STANDARD / RECORD TEMPLATES  
**Branch:** `test/m31-4-4-rls-isolated`  
**Branch baseline at authoring:** `a4281edfae32a92de205eb3fb937243c10ee336a`  
**Related milestone:** M31.4.83 — Governance Audit Findings Register, Evidence Gap Classification & Remediation Accountability Framework  
**Security posture:** NO-GO / SECURITY HOLD  
**Evidence acceptance review:** NOT PERFORMED  
**Independent verification:** NOT PERFORMED  
**Finding closure:** NOT AUTHORIZED BY THIS MILESTONE

## 1. Purpose and governance boundary

This document defines criteria for deciding whether remediation evidence is suitable for review, provides an Independent Verification Record template, and establishes a controlled finding-closure decision process.

It is a document-only standard. It does not accept any actual evidence, verify remediation, close findings, accept residual risk, change gate states or release a hold.

The terms MUST, MUST NOT and SHOULD in this document describe the proposed governance standard. They do not override approved organizational policy or grant authority. Where policy is absent or conflicts, record the issue as unresolved and retain the more restrictive current posture.

## 2. Evidence acceptance model

Evidence moves through distinct states:

`SUBMITTED → REGISTERED → SCREENED → ACCEPTED FOR REVIEW → INDEPENDENTLY ASSESSED → VERIFIED / PARTIALLY VERIFIED / NOT VERIFIED / CONFLICTED`

Additional states:
- `REJECTED` — evidence fails a mandatory acceptance criterion.
- `SUPERSEDED` — a newer version is linked; the earlier version remains retained.
- `WITHDRAWN` — submitter withdraws it; preserve the withdrawal event and prior history.
- `NOT REVIEWED` — no assessment has been performed.
- `PENDING` — required information or authority is outstanding.

**Accepted for review** means only that the evidence meets intake requirements for assessment. It does not mean the evidence proves remediation or supports closure.

## 3. Remediation Evidence Acceptance Criteria

### 3.1 Mandatory acceptance criteria

| ID | Criterion | Acceptance requirement | Failure outcome |
|---|---|---|---|
| RE-01 | Identity | Unique Evidence ID and clear item description | REJECT / INCOMPLETE |
| RE-02 | Provenance | Source, creator/owner role and acquisition context recorded | NOT AUTHENTICATED |
| RE-03 | Integrity | Stable version, immutable reference or approved integrity record | INTEGRITY NOT VERIFIED |
| RE-04 | Scope | Exact finding, gap, control, system and environment identified | SCOPE GAP |
| RE-05 | Time | Creation/collection time and relevant coverage period recorded | PERIOD NOT VERIFIED |
| RE-06 | Relevance | Directly addresses the stated remediation acceptance criterion | NOT RELEVANT |
| RE-07 | Completeness | Required context, metadata and related records included | INCOMPLETE |
| RE-08 | Traceability | Linked Finding, Gap, Action and claim IDs are consistent | TRACEABILITY GAP |
| RE-09 | Authenticity | Evidence source can be reviewed by an authorized verifier | NOT AUTHENTICATED |
| RE-10 | Independence | Submitter and verifier roles are distinguishable where required | INDEPENDENCE NOT VERIFIED |
| RE-11 | Limitations | Known omissions, sampling limits and dependencies declared | LIMITATION UNRECORDED |
| RE-12 | Retention | Evidence can be retained and referenced under applicable policy | RETENTION NOT VERIFIED |
| RE-13 | Conflict disclosure | Contradictory or superseding records are linked | CONFLICT OPEN |
| RE-14 | Authorization | Evidence collection/submission was within authorized scope | AUTHORITY UNVERIFIED |

A criterion may be marked PASS only with a reviewer, timestamp and supporting source reference. If a criterion is not applicable, record the rationale and the authority permitting that treatment.

### 3.2 Evidence-type-specific acceptance

| Evidence type | Additional acceptance considerations |
|---|---|
| Governance document | Approved version, owner, effective date, approval record and superseded version |
| Decision record | Decision-maker, authority reference, scope, rationale, conditions and timestamp |
| Register extract | Source register, extraction time, version/cutoff and completeness limitations |
| Remediation completion statement | Action ID, responsible role, completion date and linked supporting evidence; statement alone is insufficient |
| Independent review record | Reviewer identity/role, independence, criteria, scope, results and limitations |
| System-generated record | Source system, generation context, time range, stable reference and integrity/provenance basis |
| External evidence | Origin, custody, date, relevance, permission to retain and limitations |

This table is a governance classification aid, not technical instructions for collecting or altering system evidence.

### 3.3 Evidence intake record

| Field | Required content |
|---|---|
| Evidence ID | Unique immutable identifier |
| Submission ID | Intake event identifier |
| Finding ID / Gap ID / Action ID | Exact linked records |
| Evidence title and type | Descriptive name and category |
| Source and owner | Source reference and accountable role |
| Submitted by | Attributable submitter identity/role |
| Submission timestamp | UTC |
| Version / commit / record revision | Immutable source version |
| Coverage scope and period | Explicit system, environment, control and dates |
| Provenance reference | Origin and custody information |
| Integrity reference | Approved integrity/version record |
| Known limitations | Missing context, scope, time or sampling limits |
| Conflict references | Related contradictory or superseding items |
| Intake reviewer | Authorized role and timestamp |
| Intake result | ACCEPTED FOR REVIEW / PENDING / REJECTED |
| Rationale | Criterion-by-criterion basis |
| Audit event | Immutable record reference |

## 4. Evidence Acceptance Decision Record

For every material evidence item, record the decision at criterion level.

| Field | Required content |
|---|---|
| Acceptance Decision ID | Unique identifier |
| Evidence ID and version | Exact item assessed |
| Applicable criteria | RE-01 through RE-14 |
| Criterion result | PASS / FAIL / NOT APPLICABLE / NOT REVIEWED |
| Reviewer | Authorized role and identity reference |
| Review timestamp | UTC |
| Exceptions/limitations | Exact unresolved issues |
| Intake outcome | ACCEPTED FOR REVIEW / PENDING / REJECTED |
| Authority basis | Policy or delegated role reference |
| Decision rationale | Evidence-based explanation |
| Supersedes | Prior acceptance decision, if amended |
| Audit reference | Immutable event reference |

An accepted-for-review decision cannot be represented as VERIFIED. A rejection does not delete the submitted evidence; it preserves the record and reason.

## 5. Independent Verification Record

### 5.1 Independence requirements

Before verification, confirm:
- the verifier is appointed or delegated under an approved policy;
- the verifier's authority covers the finding, evidence type and scope;
- conflicts and prior involvement are declared;
- required separation from remediation execution is met;
- any required second reviewer or concurrence is documented;
- the verifier has access to the exact immutable evidence versions;
- the verification scope and acceptance criteria are approved.

If independence or authority cannot be established, the outcome must be `NOT REVIEWED`, `BLOCKED` or `INDEPENDENCE NOT VERIFIED`, as applicable.

### 5.2 Verification record template

| Field | Required content |
|---|---|
| Verification ID | Unique identifier |
| Finding ID | Exact finding under review |
| Gap IDs | Related evidence gaps |
| Remediation Action ID | Action claimed complete |
| Evidence IDs and versions | Exact reviewed evidence |
| Verification scope | Criteria, system/environment and period |
| Exclusions | Explicitly excluded matters |
| Acceptance decision references | Intake decisions for reviewed items |
| Verifier | Identity and authorized role reference |
| Independence declaration | Conflict/recusal result |
| Verification criteria | Approved acceptance criteria and version |
| Test/review basis | High-level review method and record references |
| Results by criterion | PASS / FAIL / PARTIAL / NOT REVIEWED |
| Limitations | Evidence and scope limitations |
| Contradictions | Conflict references and treatment |
| Residual gaps | Open Gap IDs |
| Overall outcome | VERIFIED / PARTIALLY VERIFIED / NOT VERIFIED / CONFLICTED / BLOCKED |
| Recommendation | Closure recommendation or no recommendation |
| Timestamp | UTC |
| Audit reference | Immutable verification record |

### 5.3 Verification outcome definitions

- `VERIFIED`: all applicable approved criteria are supported within the explicit scope; no unresolved material gap prevents the stated conclusion.
- `PARTIALLY VERIFIED`: some criteria are supported but one or more remain open; no full closure recommendation.
- `NOT VERIFIED`: evidence does not support the remediation claim or acceptance criteria.
- `CONFLICTED`: material evidence or reviewer conclusions disagree and remain unresolved.
- `BLOCKED`: authority, access, prerequisites or required evidence are missing.
- `NOT REVIEWED`: no verification has been performed.

The overall outcome must not exceed the least-supported material criterion. Partial verification must not be rounded up to full verification.

## 6. Finding Closure Governance

### 6.1 Closure prerequisites

A finding may be submitted for closure consideration only when:
1. Finding, criterion and scope are unambiguous.
2. All linked evidence gaps have explicit status and disposition.
3. Remediation actions are linked to the finding and acceptance criteria.
4. Completion evidence passed applicable intake requirements.
5. Independent verification is completed by an authorized, independent reviewer where required.
6. All material contradictions and limitations are resolved or explicitly retained as open.
7. Residual risks and exceptions have separate authorized decisions where applicable.
8. The proposed closure does not exceed the reviewer's or decision-maker's scope.
9. Gate and hold impacts are separately identified.
10. The closure authority and required concurrence are verified.

If any mandatory prerequisite is missing, the closure request remains `PENDING`, `BLOCKED` or `NOT AUTHORIZED`.

### 6.2 Closure decision authority boundaries

| Activity | Role category | Boundary |
|---|---|---|
| Submit completion claim | Remediation owner | Cannot self-verify |
| Screen evidence intake | Evidence intake reviewer | Intake acceptance is not proof |
| Verify remediation | Independent verifier | Recommends; does not automatically close |
| Recommend closure | Audit lead / verifier as policy permits | Recommendation only |
| Approve finding closure | Policy-appointed closure authority | Only within explicit delegated scope |
| Accept residual risk | Separate risk authority | Cannot be inferred from finding closure |
| Clear gate | Gate-specific authority | Requires independent gate prerequisites |
| Release or narrow hold | Hold authority | Requires separate explicit decision |

No role is appointed by this document. If the policy, appointment or delegation reference is absent, record the authority as `UNASSIGNED` or `UNVERIFIED`.

### 6.3 Finding Closure Decision Record

| Field | Required content |
|---|---|
| Closure Decision ID | Unique identifier |
| Finding ID | Exact finding |
| Related Gap IDs | All related evidence gaps |
| Remediation Action IDs | Actions claimed complete |
| Evidence IDs and versions | Accepted evidence considered |
| Verification ID | Independent verification record |
| Closure criteria | Approved criteria and version |
| Outstanding issues | Residual gaps, disputes or limitations |
| Risk/exception decisions | Separate authorized references |
| Gate/Hold impact | Explicitly stated; no implied change |
| Decision authority | Verified role and delegation reference |
| Concurrence | Required approval references |
| Decision | APPROVED / REJECTED / DEFERRED / PENDING / NOT AUTHORIZED |
| Conditions | Any approved conditions and review triggers |
| Rationale | Evidence-based explanation |
| Decision timestamp | UTC |
| Audit reference | Immutable decision record |
| Supersedes | Prior decision, if any |

### 6.4 Closure state transitions

| Current state | Requested transition | Required treatment |
|---|---|---|
| READY FOR VERIFICATION | VERIFIED | Independent verification record required |
| READY FOR VERIFICATION | NOT VERIFIED | Keep finding open; record gaps |
| VERIFIED | CLOSURE PENDING | Submit complete closure package |
| CLOSURE PENDING | CLOSED | Authorized closure decision required |
| CLOSURE PENDING | DEFERRED | Record reason, owner role and review trigger |
| Any open state | DISPUTED | Preserve evidence and route under dispute policy |
| CLOSED | REOPENED | New evidence, regression or invalid closure record required |
| CLOSED | Gate clearance | Separate gate decision; never automatic |
| CLOSED | Hold release | Separate hold-authority decision; never automatic |

A status update in a project tracker is not a substitute for the underlying decision record.

## 7. Rejection, Resubmission and Reopening

- Rejected evidence remains in the audit history with its rejection rationale.
- Resubmission creates a new submission/version reference linked to the prior record.
- A corrected evidence item does not silently replace the previously reviewed item.
- Reverification must identify the exact new evidence version and affected criteria.
- A reopened finding retains its original closure record and links the reason for reopening.
- A dispute about a closure decision is preserved and handled under the approved dispute process.
- No resubmission or reopening event automatically changes gate or hold status.

## 8. End-to-End Traceability

Required chain:

`Finding ID → Gap ID → Remediation Action ID → Evidence Submission ID → Acceptance Decision ID → Verification ID → Closure Decision ID → Gate/Hold Decision ID`

Each link must use a stable identifier and immutable version reference. Missing or conflicting links are recorded as traceability findings. Do not fabricate missing identifiers or infer approval from adjacent records.

## 9. Reporting and Review Checklist

| ID | Review question | Required record |
|---|---|---|
| EC-01 | Is each evidence item uniquely identified? | Evidence ID |
| EC-02 | Is provenance recorded? | Source and custody reference |
| EC-03 | Is the reviewed version immutable and identifiable? | Version/integrity reference |
| EC-04 | Does evidence match finding scope and period? | Scope/time assessment |
| EC-05 | Are limitations and conflicts disclosed? | Limitation/conflict record |
| EC-06 | Is acceptance-for-review distinguished from verification? | Separate decisions |
| EC-07 | Is verifier authority supported by policy? | Appointment/delegation reference |
| EC-08 | Is verifier independence established? | Conflict/recusal record |
| EC-09 | Are criteria assessed individually? | Criterion-level results |
| EC-10 | Are partial outcomes kept partial? | Overall outcome rationale |
| EC-11 | Is closure approved by the correct authority? | Closure decision |
| EC-12 | Are gate and hold decisions separate? | Gate/Hold authority records |
| EC-13 | Is the full evidence-to-decision chain traceable? | Cross-reference audit |
| EC-14 | Is the original history preserved? | Append-only audit references |

## 10. Carried-Forward Project Posture

This milestone does not change prior project status:

| Item | Status |
|---|---|
| GAP-01 through GAP-07 | OPEN / BLOCKED |
| G0 | BLOCKED |
| G1 | BLOCKED |
| G2 | NOT RUN |
| G3 | NOT RUN |
| First-Lock | NOT AUTHORIZED |
| Overall | NO-GO / SECURITY HOLD |

No evidence has been accepted for an actual remediation, no independent verification has been performed, and no finding closure or hold release is claimed.

## 11. Scope Exclusions

Document-only milestone. No operational evidence collection or authentication; no remediation execution; no personnel appointment or authority grant; no register mutation; no application code or dependency change; no database, Supabase, RLS, secrets or access change; no build, lint, test or CI; no deployment, merge, publication or Production/Staging modification; no gate clearance, risk acceptance, hold release or First-Lock authorization.

## 12. Completion Checklist

- [x] Remediation Evidence Acceptance Criteria RE-01 through RE-14 documented.
- [x] Evidence intake and acceptance decision templates provided.
- [x] Independent Verification Record template provided.
- [x] Independence and authority requirements documented.
- [x] Verification outcome definitions established.
- [x] Finding Closure Governance and decision template provided.
- [x] Closure state transitions and reopening controls documented.
- [x] Evidence-to-closure traceability chain documented.
- [x] Existing NO-GO / SECURITY HOLD posture preserved.
- [ ] Actual evidence accepted — NOT PERFORMED.
- [ ] Independent verification performed — NOT PERFORMED.
- [ ] Findings closed — NOT AUTHORIZED BY THIS MILESTONE.
- [ ] Gate clearance or hold release — NOT AUTHORIZED BY THIS MILESTONE.
