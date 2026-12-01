# M31.4.36 — Staging Authorization & Test Execution Entry Gate

**Status:** PARTIAL PASS — gate and execution ledger design prepared; actual execution NOT AUTHORIZED / BLOCKED.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Documentation only. No tests executed, no accounts or fixtures created, no SQL writes/migrations, no configuration changes, no deployments, no Production access.

## 1. Environment boundary
- Intended Staging project: `Lien Hoa HSK Staging`
- Project ref: `nacgwurchpnqdjrnmbaj`
- Region: `ap-southeast-1`
- Production ref `kpqvmfmcbhqdkhukknfk` is excluded.
- Environment identity must be rechecked at the start of any future authorized test window.
- Prior observed Auth aggregate count was 2; account identities were not inspected. Synthetic-only assurance remains UNCONFIRMED.

## 2. Authorization gate (all required)
Execution may start only after each applicable item is confirmed and documented:
1. Project owner confirms the exact Staging project/ref and that Production is excluded.
2. Owner confirms existing Auth accounts are test-only, or separately approves a privacy-safe verification process.
3. Scope identifies test cases, interfaces, role sessions, and any exclusions.
4. Test window and responsible operator are recorded.
5. Read-only versus write actions are clearly separated; write permission explicitly lists permitted actions.
6. Test accounts and fixture identifiers are synthetic and approved.
7. Baseline, evidence-redaction, cleanup and rollback procedures are reviewed.
8. Independent reviewer is assigned.
9. Stop conditions and escalation contact/process are agreed.
10. Any remediation, migration, settings change, account provisioning or cleanup requiring writes has separate explicit authorization.

**Current gate:** BLOCKED — confirmations/authorization have not been supplied in this milestone.

## 3. Execution classification
### Class R0 — Passive documentation / planning
- Review this plan and record authorization status.
- No interaction with Staging systems.

### Class R1 — Read-only checks (still require scoped approval)
- Verify project ref/name/status and environment indicator.
- Read approved metadata/catalog summaries.
- Review approved application flows with authorized test sessions.
- Inspect redacted logs and baseline snapshots.

### Class W1 — Controlled synthetic writes (explicit permission required)
- Provision disposable synthetic test accounts.
- Create/update synthetic fixtures and test records.
- Execute tests that invoke mutation APIs or triggers.
- Perform authorized cleanup of run-owned objects.

### C1 — Configuration / remediation (separate change authorization)
- Auth settings, policy/RLS changes, grants, migrations, role assignments, security remediation, deployment, and rollback affecting configuration or schema.
- Excluded from ordinary regression-test authorization unless individually approved.

No category has been executed in this milestone.

## 4. Test Execution Ledger (template)
| Field | Value |
|---|---|
| Authorization reference | TBD |
| Owner approval / timestamp | TBD |
| Staging project ref re-confirmed | TBD |
| Test window (UTC) | TBD |
| Operator | TBD |
| Independent reviewer | TBD |
| Test-run ID | TBD |
| Approved test cases | TBD |
| Read-only permission | TBD |
| Write permission / exact actions | TBD |
| Synthetic account confirmation | TBD |
| Baseline evidence pointer | TBD |
| Cleanup plan approval | TBD |
| Rollback authorization | TBD |
| Status | NOT STARTED |

Per testcase record: timestamp UTC, run ID, testcase ID, role/fixture label, preconditions, expected result, observed result, PASS/FAIL/BLOCKED/NOT TESTED, redacted evidence pointer, cleanup status, reviewer.

## 5. Stop conditions
Stop and do not proceed if:
- Environment identity is uncertain or Production appears in any context.
- Existing accounts/data cannot be confirmed synthetic or safely scoped.
- Test session/account ownership is unclear.
- Test exceeds the authorized cases, roles, time window, or action types.
- Unexpected data changes, elevated access, sensitive data, or secrets appear.
- Cleanup target ownership is ambiguous.
- Evidence cannot be redacted safely.
- A failure suggests a potential exposure; preserve minimal redacted evidence and escalate without probing further.

## 6. Execution safeguards
- No credentials, tokens, passwords, or personal data in chat, Git, screenshots, or reports.
- No broad deletes, reset, or cleanup of objects not clearly owned by the test run.
- No production data copy or Production testing.
- Do not treat a blocked/not-tested case as PASS.
- Remediation and rollback are separate approvals and separate records.

## 7. Entry decision
- Authorization checklist: **NOT CONFIRMED**
- Read-only execution: **BLOCKED pending scoped approval**
- Synthetic writes: **BLOCKED pending explicit write authorization**
- Configuration/remediation: **NOT AUTHORIZED**
- Production: **OUT OF SCOPE / UNTOUCHED**

## 8. Milestone result
**PARTIAL PASS — ENTRY GATE DESIGN READY; EXECUTION BLOCKED.**

This milestone is documentation-only. Security gate remains **NO-GO / SECURITY HOLD** until environment confirmation, synthetic-only assurance, scope approval, test execution with reviewed evidence, migration provenance resolution, and independent release review are complete.
