# M31.4.35 — Staging Test Readiness & Synthetic Test Account Plan

**Status:** PARTIAL PASS — readiness plan prepared; execution BLOCKED pending owner confirmation and explicit test authorization.  
**Branch:** `test/m31-4-4-rls-isolated`  
**Scope:** Documentation only. No Auth users created, no fixtures inserted, no settings changed, no SQL writes/migrations run, no tests executed, no deployment or Production access.

## 1. Objectives
- Define readiness requirements for Staging security regression testing.
- Specify synthetic role-account and fixture plan without creating accounts or exposing credentials.
- Separate read-only checks from write tests that require explicit authorization.
- Establish evidence, cleanup, and rollback expectations.

## 2. Environment confirmation (must be reconfirmed at test time)
- Staging project ref: `nacgwurchpnqdjrnmbaj`
- Project name: `Lien Hoa HSK Staging`
- Region: Singapore (`ap-southeast-1`)
- Status observed in prior read-only check: ACTIVE_HEALTHY
- Auth user aggregate count observed: 2; identities were not inspected and synthetic status remains UNCONFIRMED.
- Production ref `kpqvmfmcbhqdkhukknfk` is out of scope and must not be used.
- Staging synthetic-only assurance is NOT established. Owner must confirm the existing two Auth users are test-only or authorize a privacy-safe account review.

## 3. Synthetic account plan (proposed, not provisioned)
Use disposable accounts and non-personal test data only. Account labels are logical IDs; no real email addresses, names, phone numbers, passwords, or secrets are specified here.

| Logical fixture | Intended role | Purpose | Provisioning |
|---|---|---|---|
| `SYN-LEARNER-A` | Learner | Own progress; isolation baseline | Not created |
| `SYN-LEARNER-B` | Learner | Cross-learner isolation checks | Not created |
| `SYN-EDITOR` | Editor | Draft/review workflow permissions | Not created |
| `SYN-ADMIN` | Admin | Admin scope/boundary checks | Not created |
| `SYN-SUPERADMIN` | Superadmin | Elevated scope boundary checks | Not created |

**Credential handling:** create accounts only after written scope approval, through the approved Staging Auth workflow. Credentials must be stored in an approved secret manager, never committed, pasted into chat, or included in test evidence. Prefer temporary credentials and revoke/delete disposable accounts after approved cleanup.

## 4. Fixture plan (synthetic data only)
- Two learner-owned progress records with distinct synthetic fixture IDs.
- Published and draft curriculum fixtures, clearly marked synthetic.
- Draft content and review-state fixture for Editor workflow.
- Synthetic admin audit events, if audit testing is authorized.
- Subscription/access fixtures only in Staging and only after explicit write authorization.
- Every fixture must include a unique test-run prefix and ownership map to support cleanup.

No fixtures are inserted by this milestone.

## 5. Test classification
### Read-only / observational (still requires project identity and test-window authorization)
- Confirm project ref/name/status and environment banner.
- Inspect role/policy catalog and aggregate counts without exposing personal data.
- Verify app navigation and expected error handling using approved test sessions.
- Review existing logs with secrets and personal data redacted.
- Capture baseline state and approved configuration snapshots.

### Write tests (explicit write authorization required)
- Auth account creation/deletion or password/session operations.
- Creating/updating/deleting synthetic content, progress, subscriptions, or audit fixtures.
- Trigger/API tests that create or mutate records.
- Role changes, policy/config changes, migrations, or remediation.
- Any rollback/cleanup operation that deletes or modifies data.

Read-only is not automatically authorized: confirm exact Staging target, approved identities/sessions, scope, and time window first.

## 6. Entry checklist
- [ ] Owner confirms exact project ref is Staging: `nacgwurchpnqdjrnmbaj`.
- [ ] Owner confirms existing Auth users are synthetic test accounts, or provides authorization for privacy-safe verification.
- [ ] Approved test window and scope recorded.
- [ ] Explicit permission states whether write tests, account provisioning, fixture creation, and cleanup are allowed.
- [ ] Role accounts/sessions are available through approved workflow; no secrets shared in chat.
- [ ] Synthetic fixture IDs and run prefix agreed.
- [ ] Baseline and cleanup plan approved.
- [ ] Independent reviewer assigned.
- [ ] Production ref excluded from all test scripts/configuration.

## 7. Evidence record template
For each test: UTC timestamp; Staging ref; run ID; synthetic fixture ID; role; test case ID; preconditions; expected result; observed result; status (PASS/FAIL/BLOCKED/NOT TESTED); redacted evidence pointer; cleanup status; reviewer.

Do not capture tokens, passwords, personal data, or full identity details in screenshots/logs.

## 8. Cleanup / rollback
- Inventory every created object using the test-run prefix before cleanup.
- Cleanup only objects/accounts explicitly authorized and confirmed to belong to the run.
- Prefer reversible cleanup steps; record pre/post counts and evidence.
- Never perform broad deletes or reset the Staging project as a shortcut.
- If ownership is ambiguous, stop and escalate; do not delete.
- Rollback is not automatic: requires explicit authorization and a reviewed scope.
- No cleanup was performed in this milestone.

## 9. Exit criteria
- Project and synthetic-only status confirmed.
- Entry checklist complete.
- Authorized test cases executed with evidence, or blocked/not-tested states documented.
- Failures triaged; remediation requires a separate scoped approval.
- Cleanup/rollback verified and independently reviewed.
- Release/security gate reassessed based on evidence.

## 10. Milestone result
**PARTIAL PASS — PLAN READY; TEST EXECUTION BLOCKED.**  
The readiness plan is prepared. No accounts, fixtures, tests, writes, migrations, settings changes, deployment, or Production operations were performed. Security gate remains **NO-GO / SECURITY HOLD** until required confirmations, authorization, testing, evidence review, and unresolved migration provenance work are completed.
