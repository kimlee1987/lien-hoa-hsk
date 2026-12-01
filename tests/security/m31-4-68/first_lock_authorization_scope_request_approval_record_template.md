# M31.4.68 — First-Lock Authorization Scope Request & Approval Record Template

**Status:** DOCUMENT-ONLY TEMPLATE — NOT AN AUTHORIZATION  
**Current decision:** BLOCKED / NO-GO / SECURITY HOLD  
**Repository:** `kimlee1987/lien-hoa-hsk`  
**Branch reference:** `test/m31-4-4-rls-isolated`  
**Baseline reference:** M31.4.67 commit `3ae521a41dbb910e3846e69057896df63b732d2b`  

## 1. Purpose

Provide a reviewable request and record for narrowly scoped authorization related to a future first-lockfile activity. This template does not grant permissions, authorize execution, or replace technical acceptance, change approval, or environment-specific authorization.

## 2. Authorization request form

| Field | Requester to complete |
|---|---|
| Request ID | `AUTH-FLOCK-____` |
| Requester / accountable scope owner | Name and role (use approved identity process) |
| Repository | Exact owner/name |
| Branch | Exact branch name |
| Baseline commit | Full immutable SHA |
| Requested candidate activity | Precisely described; no implied scope |
| Purpose / rationale | Why this activity is needed |
| Start and expiry | UTC timestamps; expiry mandatory |
| Execution environment | Exact environment; no environment inferred |
| Allowed files / paths | Explicit allowlist |
| Allowed commands / actions | Exact list, versions, and parameters if applicable |
| Evidence outputs | Evidence IDs, storage location, sanitization rules |
| Data handling | Synthetic-only confirmation or approved data boundary; never include secrets/PII |
| Operator | Named accountable operator and role |
| Reviewer | Independent reviewer, distinct from operator where practicable |
| Approver | Authorized approver and role |
| Risk and rollback | Risks, abort triggers, recovery / rollback plan |
| Out-of-scope actions | Explicit exclusions and prohibitions |
| Requested decision | APPROVE / REJECT / NEEDS REVISION |

## 3. Default exclusions (unless separately and explicitly authorized)

- Production Supabase project `kpqvmfmcbhqdkhukknfk`.
- Staging Supabase project `nacgwurchpnqdjrnmbaj`.
- Any database read/write, migrations, seed data, or RLS/policy changes.
- Authentication, account, access-control, secret, credential, or token operations.
- Deployment, release, publish, merge, promotion, or production changes.
- CI workflow changes or CI execution.
- Dependency installation, lockfile generation, package scripts, or validation commands unless individually listed in an approved scope.
- Any activity outside the specified repository, branch, paths, environment, time window, and approved evidence boundary.
- Use or collection of real personal data; synthetic-data assurance is not established by this template.

## 4. Authorization decision record

| Decision field | Record |
|---|---|
| Request ID |  |
| Decision | APPROVED / REJECTED / NEEDS REVISION / EXPIRED / REVOKED |
| Approved scope (verbatim or attached reference) |  |
| Approved allowlist |  |
| Explicit exclusions |  |
| Approver identity / role |  |
| Decision timestamp (UTC) |  |
| Effective from / expires at (UTC) |  |
| Conditions / safeguards |  |
| Approval evidence reference |  |
| Revocation contact / mechanism |  |

**Approval rule:** blank, incomplete, unsigned, ambiguous, expired, or conflicting records are not approvals. Approval is valid only for the exact scope recorded; changes require a new or amended authorization and review.

## 5. Authorization status definitions

- **DRAFT:** request is being prepared; no permission granted.
- **SUBMITTED:** awaiting review; no permission granted.
- **NEEDS REVISION:** gaps or ambiguity; no permission granted.
- **APPROVED—SCOPE LIMITED:** approval recorded for listed activity and validity window only. Does not imply execution has started or technical gates passed.
- **REJECTED:** request declined.
- **EXPIRED:** approval window ended; no further activity permitted.
- **REVOKED:** authorization withdrawn; stop activity and preserve evidence safely.

## 6. Pre-execution confirmation checklist (only after approval)

- [ ] Request and approval records are complete and independently readable.
- [ ] Approval is current, unexpired, and matches repository/branch/baseline.
- [ ] Operator, reviewer, approver, and permitted actions are identified.
- [ ] Scope allowlist and prohibited actions are understood.
- [ ] Separate technical/evidence gates are satisfied or explicitly remain blocking.
- [ ] Data boundary and evidence sanitization are confirmed.
- [ ] Stop conditions and rollback/containment steps are ready.
- [ ] No scope drift; any drift requires stop and re-authorization.

## 7. Stop, revoke, and escalation triggers

Stop immediately and escalate if authorization is missing, expired, revoked, ambiguous, or inconsistent; the baseline changes; activity touches excluded environments or data; unexpected writes, network access, scripts, or side effects occur; secrets or personal data appear in evidence; unresolved critical anomalies are discovered; or requested work exceeds approved scope. Do not attempt remediation outside the approved scope.

## 8. Authorization vs. technical gates

Authorization is a permission boundary only. It does not mean packet completeness, technical review acceptance, lockfile integrity, successful frozen install, lint/build/test, or deployment approval. Track G0 authorization separately from G1 evidence completeness, G2 technical review, and G3 execution/commit approval. Each gate requires its own evidence and decision.

## 9. Current record (not approved)

- Request ID: NOT CREATED
- Request status: NOT SUBMITTED
- Authorization decision: NONE
- Candidate lockfile: NOT PRESENT / NOT REVIEWED
- Evidence collection or execution: NOT PERFORMED
- Gate G0: BLOCKED
- Gates G1–G3: BLOCKED / NOT RUN
- Security disposition: NO-GO / SECURITY HOLD

## 10. Document control and reviewer notes

Use versioned records; preserve prior decisions and amendments. Record immutable commit/file references, UTC timestamps, reviewer rationale, and sanitized evidence IDs. Do not place credentials, tokens, personal data, or secret-bearing URLs in this record. Template completion alone does not close any gap or grant access.

## 11. Sign-off fields (to be completed through authorized process)

- Requester: ____________________ Date (UTC): __________
- Scope owner: __________________ Date (UTC): __________
- Independent reviewer: __________ Date (UTC): __________
- Approver: _____________________ Date (UTC): __________
- Final disposition / conditions: ______________________________
