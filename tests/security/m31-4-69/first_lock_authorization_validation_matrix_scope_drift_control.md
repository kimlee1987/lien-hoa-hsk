# M31.4.69 — First-Lock Authorization Validation Matrix & Scope Drift Control

**Status:** DOCUMENT-ONLY CONTROL TEMPLATE  
**Current decision:** BLOCKED / NO-GO / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline reference:** M31.4.68 commit `15ac72a9d3b7a19b95e98cadf29fd37f3491c8a8`  

## 1. Purpose

Define a repeatable validation matrix to verify that any future First-Lock activity remains within an explicit, current authorization. This document does not grant access or permission and does not authorize execution.

## 2. Authorization validation matrix

| ID | Validation dimension | Required evidence | Failure disposition |
|---|---|---|---|
| AV-01 | Request identity | Unique request ID and version | BLOCK |
| AV-02 | Approval authenticity | Recorded authorized approver and decision | BLOCK |
| AV-03 | Validity window | UTC effective/expiry; not expired | BLOCK |
| AV-04 | Repository identity | Exact repository owner/name | BLOCK |
| AV-05 | Branch identity | Exact branch and immutable reference | BLOCK |
| AV-06 | Baseline identity | Full commit SHA matches approved baseline | BLOCK |
| AV-07 | Allowed paths | Explicit path allowlist | BLOCK if ambiguous/outside |
| AV-08 | Allowed actions | Specific action/command list | BLOCK if not listed |
| AV-09 | Environment boundary | Exact environment and exclusions | BLOCK on mismatch |
| AV-10 | Data boundary | Approved data scope; synthetic-only status evidenced if required | BLOCK if unconfirmed |
| AV-11 | Roles | Requester, operator, reviewer, approver identified | BLOCK if role conflict/absent |
| AV-12 | Evidence requirements | Output list, storage and sanitization rules | BLOCK if incomplete |
| AV-13 | Safety controls | Stop triggers and containment/rollback recorded | BLOCK if absent |
| AV-14 | Scope change | Changes reviewed and re-authorized | BLOCK pending amendment |
| AV-15 | Revocation status | No revocation or suspension | BLOCK if revoked/suspended |
| AV-16 | Gate separation | Authorization distinct from technical gates | BLOCK if conflated |

## 3. Scope drift categories

- **Repository drift:** owner/name or repository changes.
- **Branch drift:** branch or ref differs from approved request.
- **Baseline drift:** commit SHA changes after approval.
- **Path drift:** edits or artifacts touch paths outside allowlist.
- **Action drift:** command, operation, flags, or tool differs from approved list.
- **Environment drift:** access reaches an environment outside scope.
- **Data drift:** unexpected real data, personal data, or secret-bearing content is encountered.
- **Time drift:** activity occurs outside the approved window.
- **Role drift:** operator or reviewer changes without approval.
- **Evidence drift:** evidence output, destination, or handling differs from plan.

## 4. Drift response protocol

1. Stop the affected activity immediately; do not continue to investigate beyond the approved scope.
2. Preserve only safe, sanitized facts and the relevant authorization/evidence references.
3. Record a drift incident ID, category, timestamp (UTC), expected scope, observed mismatch, and affected activity.
4. Notify scope owner and approver through the approved channel.
5. Mark authorization as SUSPENDED or REVOKED pending disposition.
6. Require an amended/new authorization and fresh review before resumption.
7. Do not remediate, expand permissions, or touch excluded systems without separate authorization.

## 5. Authorization mismatch register template

| Mismatch ID | Validation ID | Expected | Observed (sanitized) | Timestamp UTC | Severity | Status | Owner | Disposition reference |
|---|---|---|---|---|---|---|---|
| AM-___ | AV-___ |  |  |  |  | OPEN |  |  |

No mismatch is considered closed without evidence, reviewer disposition, and authorization amendment where required.

## 6. Status and decision rules

- **NOT CHECKED:** validation has not been performed.
- **PASS:** current evidence confirms exact match for that item.
- **FAIL:** evidence shows mismatch; activity must stop.
- **BLOCKED:** evidence unavailable or scope prevents validation.
- **N/A:** only for justified items, documented and reviewer-approved.
- **VALIDATION COMPLETE:** all applicable items PASS or approved N/A, with no open mismatches. This status alone is not execution authorization.
- **SUSPENDED / REVOKED / EXPIRED:** no activity may continue under the authorization.

## 7. Pre-activity validation record

| Field | Value |
|---|---|
| Authorization request ID/version |  |
| Approved scope reference |  |
| Validator / role |  |
| Validation timestamp UTC |  |
| Matrix version |  |
| Applicable items |  |
| Failed / blocked items |  |
| Open mismatch IDs |  |
| Decision | VALID / INVALID / BLOCKED / NOT CHECKED |
| Reviewer reference |  |
| Notes (sanitized) |  |

## 8. Scope amendment rules

Any change to repository, branch, baseline, paths, actions, environment, data, roles, validity window, evidence destination, or risk controls requires stop-and-review. Record the change request, impact assessment, new approval, updated matrix, and superseded authorization reference. Never treat verbal or informal scope expansion as approval.

## 9. Current project status (not validated)

- Authorization request: NOT SUBMITTED
- Approval: NOT RECORDED
- Matrix items: NOT CHECKED
- Mismatch register: TEMPLATE ONLY; no real validation performed
- Scope drift: NOT ASSESSED
- G0 Authorization: BLOCKED
- G1 Evidence: BLOCKED
- G2 Technical review: BLOCKED / NOT RUN
- G3 Execution approval: BLOCKED / NOT RUN
- Decision: NO-GO / SECURITY HOLD

## 10. Prohibited assumptions and boundaries

Do not infer approval from a committed template, branch name, previous milestone, or documentation completion. Do not access excluded Staging/Production projects, databases, credentials, secrets, authentication/account systems, or perform installs, lockfile generation, CI, builds, tests, deployments, merges, or publishing as part of this milestone. Any such activity needs explicit, separate authorization and appropriate safety review.

## 11. Review and sign-off fields

- Matrix author: __________________ Date (UTC): __________
- Scope owner review: _____________ Date (UTC): __________
- Independent security review: ____ Date (UTC): __________
- Disposition: _________________________________
- Conditions / open items: ______________________
