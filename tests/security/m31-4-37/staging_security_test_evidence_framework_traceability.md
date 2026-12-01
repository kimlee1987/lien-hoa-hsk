# M31.4.37 — Staging Security Test Evidence Framework & Traceability

**Status:** PARTIAL PASS — evidence framework and traceability design prepared; test execution BLOCKED.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Documentation only. No tests executed, no accounts/fixtures created, no SQL writes/migrations, no configuration changes, no deployment, no Production access.

## 1. Purpose
Define a consistent, privacy-safe evidence format and traceability model for the planned Staging security regression suite. Evidence must distinguish verified outcomes from design expectations, blocked tests, and tests not run.

## 2. Environment boundary
- Staging target (must be reconfirmed before any test): `nacgwurchpnqdjrnmbaj` (`Lien Hoa HSK Staging`)
- Production ref `kpqvmfmcbhqdkhukknfk` remains excluded.
- Synthetic-only status of the previously observed two Auth users remains UNCONFIRMED.
- This milestone does not collect live evidence or interact with either environment.

## 3. Evidence ID scheme
Use a unique, non-sensitive identifier per evidence item:
- Run ID: `STG-SEC-YYYYMMDD-RNN` (date and run sequence; no personal identifiers)
- Evidence ID: `EV-STG-<RunID>-<NNN>`
- Test ID: stable test identifier from M31.4.34 (R-01 through R-30)
- Fixture ID: logical synthetic fixture label only (e.g., SYN-LEARNER-A), never email or user UUID in shared evidence.

IDs are placeholders until an authorized test run is opened.

## 4. Evidence record template
| Field | Required | Guidance |
|---|---|---|
| Evidence ID | Yes | Unique ID |
| Run ID | Yes | Approved run |
| Test ID | Yes | R-01–R-30 |
| UTC timestamp | Yes | ISO 8601 UTC |
| Staging ref | Yes | Reconfirm exact project ref |
| Role / fixture label | Yes | Synthetic logical label only |
| Authorization reference | Yes | Approval record pointer |
| Preconditions | Yes | Concise, non-sensitive |
| Expected result | Yes | From approved testcase |
| Observed result | Yes | Actual observation or explicit not-run |
| Status | Yes | PASS / FAIL / BLOCKED / NOT TESTED |
| Evidence type | Yes | Redacted screenshot, sanitized log, metadata, reviewer note |
| Evidence pointer | Conditional | Approved restricted storage reference; never secret-bearing |
| Redaction check | Yes | PASS / FAIL / NOT REVIEWED |
| Cleanup state | Yes | N/A / pending / verified / blocked |
| Reviewer | Yes | Authorized reviewer role/name in approved record |
| Notes | No | Avoid secrets and personal data |

## 5. Traceability matrix
| Test ID | Area | Evidence expectation | Current status |
|---|---|---|---|
| R-01–R-05 | Authentication/session | Redacted session/auth outcome and approved metadata | NOT TESTED |
| R-06–R-10 | Learner data isolation | Synthetic fixture outcome, no user content/PII | NOT TESTED |
| R-11–R-15 | Published/draft curriculum & editor workflow | Redacted state/access outcome | NOT TESTED |
| R-16–R-20 | Admin/superadmin boundaries | Role boundary outcome and reviewer record | NOT TESTED |
| R-21–R-24 | API/RLS/trigger behavior | Sanitized request outcome, no tokens/payloads with sensitive data | NOT TESTED |
| R-25–R-27 | Subscription/access and audit | Synthetic-only state transition summary | NOT TESTED |
| R-28–R-30 | Secrets/errors/session lifecycle/app regression/rollback | Sanitized observations and separate rollback authorization where applicable | NOT TESTED |

This grouping is a reporting index, not a claim of exact testcase-level execution. Use the authoritative R-01–R-30 definitions in M31.4.34 to map individual cases when a run is authorized.

## 6. Evidence quality and redaction
Evidence must:
- Be captured only within the approved test scope and window.
- Use synthetic accounts/data and logical fixture labels.
- Exclude passwords, access/refresh tokens, cookies, API keys, secrets, personal emails, phone numbers, and unnecessary identifiers.
- Avoid screenshots of account identity details; crop or redact before storing.
- Use sanitized summaries instead of raw request/response dumps.
- Be stored in an approved restricted location; GitHub documentation may contain only non-sensitive evidence references and sanitized summaries.
- Be reviewed for redaction before sharing or committing.

If redaction cannot be confidently completed, do not publish the evidence; record the evidence item as BLOCKED and escalate.

## 7. Evidence index and audit trail
For each run, maintain a restricted index with:
- Run ID and authorization reference
- Approved scope and test window
- Evidence IDs, Test IDs, status, reviewer, and restricted evidence pointer
- Redaction review status
- Cleanup verification
- Exceptions/failure disposition
- Final reviewer sign-off and release-gate recommendation

Record status changes append-only in the approved evidence record; do not silently overwrite prior observations. Corrections should reference the previous entry and explain the correction.

## 8. Reviewer checklist
- [ ] Run authorization and environment ref verified
- [ ] Test IDs trace to approved plan
- [ ] Evidence timestamps and Run ID consistent
- [ ] Expected/observed results clearly distinguish
- [ ] PASS is supported by evidence; no inference from NOT TESTED/BLOCKED
- [ ] Redaction review completed
- [ ] Evidence pointer access restricted and retained per policy
- [ ] Failures/exceptions are triaged without out-of-scope probing
- [ ] Cleanup state is documented and authorized
- [ ] Reviewer sign-off and gate recommendation recorded

## 9. Reporting rules
- PASS only when authorized test ran and evidence supports expected result.
- FAIL when an executed test does not meet its expected outcome.
- BLOCKED when authorization, prerequisite, or environment is unavailable.
- NOT TESTED when execution was not attempted.
- Design review PASS does not equal live security validation.
- Do not issue certification or GO based on framework completion alone.

## 10. Milestone result
**PARTIAL PASS — FRAMEWORK READY; LIVE EVIDENCE NOT COLLECTED; EXECUTION BLOCKED.**

This is documentation-only. Security gate remains **NO-GO / SECURITY HOLD** pending authorization, synthetic-only assurance, execution of applicable tests, evidence review, unresolved migration provenance, and independent release review.
