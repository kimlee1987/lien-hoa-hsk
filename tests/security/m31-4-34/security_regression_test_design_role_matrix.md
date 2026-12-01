# M31.4.34 — Security Regression Test Design & Role Matrix

Date: 2026-12-01  
Environment target: Lien Hoa HSK Staging (`nacgwurchpnqdjrnmbaj`)  
Branch: `test/m31-4-4-rls-isolated`  
Status: **DESIGN READY / EXECUTION NOT AUTHORIZED YET**

## Safety and execution boundaries
- This milestone defines test cases and expected outcomes only.
- No tests that write, modify, delete, publish, activate subscriptions, or change Auth settings were executed.
- Staging account synthetic status and test authorization still require project-owner confirmation.
- No Production access or tests.
- All write-oriented test scenarios, once authorized, must use dedicated synthetic fixtures, explicit cleanup/rollback, and an approved test window.
- Never use real learner records or real personal data as fixtures.

## Role assumptions to validate (not assertions about current implementation)

| Role | Intended scope | Expected boundary |
|---|---|---|
| Learner | Own learning/progress records; read published curriculum | Cannot access other learners' records or editorial/admin functions |
| Editor | Curriculum drafts and review workflow, within assigned scope | Cannot administer users, change billing/subscriptions, or bypass publication controls |
| Admin | Administrative operations explicitly granted by app policy | No implicit access to secrets or unrestricted database privileges |
| Superadmin | Exceptional platform-level operations with controlled authorization | High-risk actions audited; least privilege still applies |

Role names and capabilities must be confirmed against the actual application authorization model before execution. This matrix is a target design, not proof that current policies enforce it.

## Regression matrix

| ID | Area | Scenario | Expected result | Status |
|---|---|---|---|
| R-01 | Auth | Unauthenticated request to protected user resource | Denied/redirected; no protected data |
| R-02 | Auth | Valid synthetic learner session | Only permitted learner functions available |
| R-03 | Auth | Expired or invalid session | Rejected; no authenticated access |
| R-04 | Auth | Role claim absent or invalid | Fail closed; no elevated access |
| R-05 | Learner isolation | Learner reads own progress | Allowed for own records |
| R-06 | Learner isolation | Learner attempts to access another synthetic learner's progress | Denied or empty result; no disclosure |
| R-07 | Learner isolation | Learner modifies role/profile fields outside allowed self-service fields | Denied; protected fields unchanged |
| R-08 | Curriculum | Learner accesses published content | Allowed |
| R-09 | Curriculum | Learner accesses draft/unpublished content | Denied/not exposed |
| R-10 | Editor | Editor reads and edits assigned draft content | Allowed within scope |
| R-11 | Editor | Editor attempts privileged administrative operation | Denied |
| R-12 | Review workflow | Editor submits content for review | State transition follows configured workflow |
| R-13 | Review workflow | Editor attempts unauthorized approval/publish transition | Denied unless explicitly permitted by policy |
| R-14 | Admin | Admin performs permitted user/content administration | Allowed and auditable |
| R-15 | Admin | Admin attempts superadmin-only operation | Denied |
| R-16 | Superadmin | Authorized superadmin performs designated privileged operation | Allowed only with verified role and audit record |
| R-17 | API | Direct API access matches UI authorization | No API-only privilege bypass |
| R-18 | RLS | Anonymous role accesses protected tables | Denied or limited to explicitly public data |
| R-19 | RLS | Authenticated role queries protected data outside permitted scope | Denied/filtered according to policy |
| R-20 | RLS | Role boundary is consistent across SELECT/INSERT/UPDATE/DELETE | Each operation follows approved permission matrix |
| R-21 | Trigger | Approved action invokes expected trigger behavior | Correct state/audit outcome; no unintended side effects |
| R-22 | Trigger | Unauthorized or invalid transition | Rejected; state remains unchanged |
| R-23 | Subscription | Synthetic test account activation path | No real payment; status changes only through authorized test flow |
| R-24 | Subscription | Unauthorized activation/deactivation attempt | Denied; no status change |
| R-25 | Audit | Privileged action produces expected audit record | Actor/action/target/time recorded; sensitive data not logged |
| R-26 | Secrets | Client-visible configuration review | No server secrets/service-role key exposed in client |
| R-27 | Error handling | Denied request and validation failure | No sensitive internal detail leaked |
| R-28 | Session lifecycle | Sign-out and session invalidation | Protected access ceases as expected |
| R-29 | Regression | Existing core learner flows after security checks | No unintended functional regression |
| R-30 | Rollback | Rehearsed rollback for approved test-only changes | Restores expected staging baseline; evidence recorded |

## Test execution evidence template
For each test case record:
- Test ID and timestamp (UTC)
- Environment/project ref confirmation
- Synthetic fixture identifier (non-PII)
- Role/session type
- Test precondition
- Expected result
- Observed result
- PASS / FAIL / BLOCKED / NOT TESTED
- Evidence reference (redacted; no tokens, secrets, personal data)
- Reviewer
- Cleanup/rollback confirmation if test created data

## Entry criteria (must be met before execution)
1. Project owner confirms this exact project is authorized Staging.
2. Confirms all existing Auth accounts are synthetic test accounts; no PII review needed.
3. Approved test window and scope, with write-test permission if applicable.
4. Synthetic role accounts and fixtures prepared; no real learner data.
5. Baseline capture and cleanup/rollback plan approved.
6. Independent reviewer assigned for test results.

## Exit criteria
- All applicable tests are PASS or documented exceptions.
- Any FAIL is triaged and remediated only with separately authorized changes.
- No BLOCKED tests are misreported as PASS.
- Regression evidence is reviewed and reproducible.
- Rollback/cleanup evidence is recorded.
- Release gate is reassessed independently.

## Current milestone outcome
**PARTIAL PASS — TEST DESIGN READY; EXECUTION BLOCKED.**

The role matrix and 30 test cases are defined. No tests were executed. Staging data synthetic-only status, test authorization, and entry criteria remain unconfirmed. Production remains untouched. Security Gate remains **NO-GO**.
