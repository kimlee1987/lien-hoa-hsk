# M31.4.76 — First-Lock Remediation Decision Ledger, Board Resolution & Gate Reconciliation Register

**Status:** DOCUMENT-ONLY TEMPLATE / NOT ADOPTED  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline:** `75aa7b6ea5dfbd8d2037d07aecfe64693e308113` (M31.4.75)  
**Scope:** Governance records, decision traceability, and gate-status reconciliation only. No operational security activity or permissions changes.

## 1. Purpose

Provide a consistent, auditable register connecting remediation submissions, review-board decisions, conditions, residual gaps, and gate-status records. This document establishes a template; it does not appoint a board, authorize activity, close findings, or change gate status.

## 2. Decision-ledger schema

Use one row/record per decision. Fields are required unless marked optional; leave unknown fields explicitly **UNRECORDED** rather than inventing values.

| Field | Required content |
|---|---|
| Decision ID | Unique immutable identifier |
| Review / submission ID | Board review and submission identifiers |
| Scope / finding IDs | Gap IDs and finding references covered |
| Package version | Submitted artifact version or hash reference |
| Evidence reference | Controlled evidence-package reference; no sensitive contents in ledger |
| Outcome | ACCEPT-CLOSED, ACCEPT-PARTIAL, REJECT, NEEDS REVISION, DEFER, BLOCKED, REOPEN |
| Rationale | Decision basis and scope boundaries |
| Conditions | Condition IDs, acceptance criteria, and owner role |
| Residual risk | Explicit residual issues; no implied acceptance |
| Authority | Authorized role/policy reference; approval remains unrecorded until evidence exists |
| Reviewers | Role-based reviewer identities/records |
| UTC timestamp | Actual decision timestamp, not a placeholder date |
| Conflicts / recusals | Disclosures and recusal record, or UNRECORDED |
| Dissent | Dissent and response, or NONE RECORDED |
| Gate impact | Gate(s) affected and proposed disposition |
| Audit reference | Append-only event / minutes reference |
| Supersedes | Prior decision ID if amendment/replacement |
| Record state | Draft, Submitted, Reviewed, Decision Recorded, Amended, Reopened |

## 3. Board resolution record template

- **Resolution ID:** UNASSIGNED
- **Meeting / review ID:** UNRECORDED
- **Date and UTC time:** UNRECORDED
- **Board composition / quorum evidence:** UNRECORDED
- **Conflict disclosures / recusals:** UNRECORDED
- **Scope and gap IDs:** UNRECORDED
- **Artifacts reviewed and versions:** UNRECORDED
- **Evidence references:** UNRECORDED
- **Findings and rationale:** UNRECORDED
- **Outcome:** NOT DECIDED
- **Conditions / owners by role / due dates:** UNRECORDED
- **Residual-risk statement:** UNRECORDED
- **Gate impact:** NOT RECONCILED
- **Dissent / vote record:** UNRECORDED
- **Approval / signature evidence:** NOT PRESENT
- **Recorder / audit reference:** UNRECORDED

A resolution is not validly represented as approved unless the applicable governance authority, required quorum, review evidence, and decision record are independently established.

## 4. Conditions and residual-gap register

| Condition ID | Related decision / gap | Acceptance criteria reference | Owner role | Due date | Evidence reference | Status |
|---|---|---|---|---|---|
| COND-___ | UNRECORDED | UNRECORDED | UNASSIGNED | UNRECORDED | UNRECORDED | NOT CREATED |

Permitted tracking states: **UNRECORDED, OPEN, IN REVIEW, BLOCKED, SATISFIED—REVIEW REQUIRED, ACCEPTED AS RESIDUAL (authority evidence required), CLOSED (decision reference required), REOPENED**. Status transitions require traceable evidence; the ledger itself is not evidence of completion.

## 5. Gate reconciliation register

| Gate | Required decision/evidence linkage | Current status | Reconciliation |
|---|---|---|---|
| G0 | Governance and scope prerequisite evidence, authorized decision references | BLOCKED | No decision/evidence record present |
| G1 | Gap disposition and closure evidence references | BLOCKED | GAP-01–07 remain OPEN/BLOCKED as previously tracked |
| G2 | Required review/validation record and authority | NOT RUN | No validation performed or authorized |
| G3 | Required independent review / outcome record | NOT RUN | No independent review outcome |
| First-Lock | All prerequisite gates, authorization, decision ledger and evidence | NOT AUTHORIZED | SECURITY HOLD / NO-GO |

Gate status is reconciled only from verified records and authority. This template must not move, clear, or override any gate.

## 6. Decision outcome semantics

- **ACCEPT-CLOSED:** specific scoped gap may be marked closed only when the accepted evidence and authorized decision are recorded.
- **ACCEPT-PARTIAL:** accepted scope is explicitly bounded; remaining conditions/gaps stay open.
- **REJECT:** submission does not satisfy its stated acceptance criteria; gap remains open.
- **NEEDS REVISION:** return for revision; no gate advancement.
- **DEFER:** decision postponed; gap and gate status unchanged.
- **BLOCKED:** decision cannot proceed due to missing prerequisites, authority, or evidence.
- **REOPEN:** previously closed scope is reopened with reason and downstream gate impact.

No outcome is currently recorded for any gap.

## 7. Append-only history and amendment controls

- Never overwrite a recorded decision silently; create a linked amendment or superseding decision.
- Preserve the original record, decision reference, rationale, and timestamp.
- Reopening links to the prior closure and records the trigger, affected scope, and gate impact.
- Corrections use a documented correction record and maintain traceability.
- The history must show who recorded the change (authorized record custodian), when, and the basis.
- Missing or conflicting records remain flagged; do not resolve by inference.

## 8. Gate-transition integrity requirements

A status transition requires: (1) identified scope, (2) applicable acceptance criteria, (3) evidence reference and provenance, (4) review outcome, (5) authority record, (6) conditions/residual risk disposition, and (7) updated gate register with traceable history. Absence of any prerequisite blocks advancement. This is a governance requirement only; no implementation or test is performed in this milestone.

## 9. Traceability chain

`Remediation submission → Evidence package/version → Review record → Finding/GAP disposition → Board resolution → Conditions/residual risks → Gate reconciliation → Append-only audit history`

Any broken or unrecorded link is explicitly marked **UNRECORDED / BLOCKED**, not presumed complete.

## 10. Current status (as of this document)

- Board appointment, quorum, and governance adoption: **NOT RECORDED**
- Actual submissions, board meeting, and resolutions: **NONE RECORDED**
- Evidence and condition closure: **NONE RECORDED**
- GAP-01–07: **OPEN/BLOCKED**, consistent with prior tracking
- G0 / G1: **BLOCKED**
- G2 / G3: **NOT RUN**
- First-Lock: **NOT AUTHORIZED**
- Overall: **NO-GO / SECURITY HOLD**

## 11. Scope exclusions

This milestone is documentation-only. It does not collect or inspect security evidence, remediate findings, execute tests, change permissions or database policy, access secrets, alter Supabase, install dependencies, change lockfiles, run build/lint/CI, deploy, merge, publish, archive, or dispose of artifacts. Staging and Production remain excluded.

## 12. Next milestone candidate

**M31.4.77 — Decision Ledger Record Completeness & Evidence Traceability Review Checklist**: define a document-only checklist for completeness of each decision record and linkage integrity, without performing an actual review or changing any gate.
