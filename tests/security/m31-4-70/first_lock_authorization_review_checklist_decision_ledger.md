# M31.4.70 — First-Lock Authorization Review Checklist & Decision Ledger

**Status:** DOCUMENT-ONLY REVIEW TEMPLATE  
**Current decision:** BLOCKED / NO-GO / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline reference:** M31.4.69 commit `14a2cfbfc6215e7256d1f00ed4b39ea9a8b82abd`  

## 1. Purpose

Provide a consistent authorization-review checklist and decision ledger for recording decisions, rationale, conditions, amendments, renewals, suspension, and revocation. Completing this template does not grant permission or make technical gates pass.

## 2. Authorization review checklist

### Request identity and scope
- [ ] Request ID, version, and requester are recorded.
- [ ] Exact repository, branch, baseline SHA, and scope reference are specified.
- [ ] Purpose and requested activity are clear and bounded.
- [ ] Allowed paths/actions are explicit; ambiguous items are excluded.
- [ ] Environment and data boundaries are documented.
- [ ] Explicit exclusions are recorded and understood.

### Roles, time, and accountability
- [ ] Scope owner and operator are identified.
- [ ] Reviewer is independent of execution where practicable.
- [ ] Approver authority is verified through the approved process.
- [ ] Start/end times and timezone (UTC) are explicit.
- [ ] Revocation channel and responsible contact are documented.

### Safety, evidence, and controls
- [ ] Risks, stop triggers, containment/rollback are documented.
- [ ] Evidence outputs, destination, retention, and sanitization are specified.
- [ ] No secrets, tokens, credentials, or unnecessary personal data included.
- [ ] Synthetic-only data status is evidenced if required; not assumed.
- [ ] Scope drift controls and amendment process are acknowledged.
- [ ] Separate technical gates are not treated as authorization.

### Review disposition
- [ ] All checklist items are PASS, justified N/A, or explicitly BLOCKED.
- [ ] Open issues and conditions are listed with owner and due date.
- [ ] Reviewer rationale is recorded.
- [ ] Decision and scope-limited conditions are unambiguous.
- [ ] Approval record and evidence references are captured.

## 3. Review decision outcomes

| Outcome | Meaning | Permission effect |
|---|---|---|
| APPROVE—SCOPE LIMITED | Request approved exactly as recorded, with conditions and expiry | Limited permission only; does not imply execution started or technical acceptance |
| REJECT | Request declined | No permission |
| NEEDS REVISION | Clarification or changes required | No permission |
| BLOCKED | Evidence/authority/prerequisite missing | No permission |
| DEFER | Review intentionally postponed | No permission |
| SUSPEND | Temporary stop pending review | No activity may continue under suspended scope |
| REVOKE | Permission withdrawn | Stop; no further activity |
| EXPIRE | Validity window elapsed | No activity after expiry |

## 4. Decision Ledger (append-only record template)

| Ledger ID | Request ID/version | Decision timestamp (UTC) | Reviewer / role | Outcome | Scope reference | Rationale reference | Conditions | Valid from / until | Evidence reference | Supersedes | Status |
|---|---|---|---|---|---|---|---|---|---|---|
| DL-____ |  |  |  |  |  |  |  |  |  |  |

Record each decision as a new entry; do not silently overwrite prior entries. Corrections should be a new entry referencing the incorrect record and explaining the correction. Keep entries sanitized and traceable to immutable document/commit references.

## 5. Conditions register

| Condition ID | Decision/Ledger ID | Condition | Owner role | Due / expiry UTC | Evidence required | Status | Reviewer disposition |
|---|---|---|---|---|---|---|
| CON-____ |  |  |  |  |  | OPEN |  |

No condition is considered satisfied based solely on assertion. Conditions must be evidenced and reviewed. If a condition is authorization-critical, approval remains blocked until satisfied.

## 6. Amendment, renewal, suspension, and revocation

- **Amendment:** create a new request version; describe scope delta and impact; re-review affected matrix items; record a new decision. Prior record remains preserved.
- **Renewal:** new validity period requires review of current scope, baseline, risk, evidence freshness, and status; never auto-renew.
- **Suspension:** record reason, timestamp, affected scope, notifications, and prerequisites to reconsider; stop affected activity.
- **Revocation:** record authority, reason, effective time, communication, and safe stop/preservation steps; do not resume without a new valid authorization.
- **Expiry:** automatically treated as invalid after expiry time; a new authorization is required.

## 7. Decision evidence requirements

For each decision, retain a sanitized reference to: request version; reviewer checklist; approval authority evidence; exact scope and validity; rationale; conditions and their closure evidence; applicable authorization validation matrix; mismatch dispositions; and amendment/revocation history. Never store secrets, tokens, credential values, or personal data in this ledger.

## 8. Gate G0 handoff criteria

G0 may only be considered when a complete, current authorization exists; approval authority and signature/record are verified; scope and exclusions are precise; validity is current; required conditions are closed; applicable authorization validation checks are PASS or justified N/A; no open authorization mismatch exists; and reviewer decision is documented. G0 handoff is not execution approval and does not satisfy G1–G3.

## 9. Current ledger state

- Real authorization request: NOT SUBMITTED
- Decision ledger: TEMPLATE ONLY; no actual decision recorded
- Reviewer / approver: NOT ASSIGNED / NOT VERIFIED
- Authorization conditions: NONE RECORDED (not evidence of satisfaction)
- Amendments / renewals / revocations: NONE RECORDED
- G0: BLOCKED
- G1–G3: BLOCKED / NOT RUN
- Current disposition: NO-GO / SECURITY HOLD

## 10. Scope boundaries

This milestone only adds documentation. It does not authorize or perform lockfile generation, dependency installation, package scripts, CI changes or runs, lint/build/test, database access or changes, Supabase access, credentials or secret retrieval, deployment, merge, or publishing. Production and staging remain excluded. Any future activity requires explicit separate authorization.

## 11. Sign-off fields (for authorized review process)

- Checklist reviewer: __________________ Date (UTC): __________
- Scope owner: ________________________ Date (UTC): __________
- Approver / role: _____________________ Date (UTC): __________
- Decision / ledger ID: ______________________________
- Conditions and rationale reference: __________________
