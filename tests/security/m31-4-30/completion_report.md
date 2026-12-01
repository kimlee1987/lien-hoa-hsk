# M31.4.30 — Staging Integration & Security Regression

**Status: BLOCKED / NOT TESTED — NO AUTHORIZED ISOLATED SUPABASE STAGING ENVIRONMENT**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline HEAD:** `984d128b978a8289a74e310330b169e69734aed2`  
**Scope:** Readiness assessment and blocked-test documentation only.

## 1. Environment gate
Dedicated Supabase staging environment has not been provisioned or authorized in the evidence available for this milestone. No environment credentials, project identity, or isolation proof were supplied. The existing read-only Live connection is not staging and must not be used for candidate execution.

## 2. Regression status
| Test scope | Status |
|---|---|
| Disposable PostgreSQL 16 candidate/rollback regression (M31.4.20) | PASS — run #4, 46682232747 |
| Supabase Auth/JWT/PostgREST integration | NOT TESTED |
| RLS/grant tests with synthetic learner/editor/admin/superadmin accounts | NOT TESTED |
| Trigger/function behavior through Supabase API | NOT TESTED |
| Application end-to-end regression after candidate changes | NOT TESTED |
| Auth leaked-password-protection configuration impact | NOT TESTED |
| Staging rollback rehearsal | NOT TESTED |
| Production verification/change | NOT AUTHORIZED / NOT PERFORMED |

## 3. Entry requirements to unblock
1. Provision or designate an isolated Supabase staging project; no Production data.
2. Confirm project identity and environment separation; credentials must not be exposed in logs or client code.
3. Establish synthetic role/account fixtures (anon, learner A/B, editor, admin, superadmin; server-only service-role harness).
4. Obtain authoritative original migration SQL and trusted mapping for unresolved live migration IDs.
5. Review candidate SQL and rollback independently before staging execution.
6. Run the M31.4.22 integration matrix; record environment version, commit, test ID, expected/actual, evidence, and reviewer.
7. Verify rollback restores baseline; independently review results.

## 4. Safety
No staging provisioning, SQL execution, DB writes, migrations, grants/policies/triggers, Auth settings, deployment, merge, or Production operation occurred in this milestone. No staging success is claimed.

## 5. Decision
M31.4.30 **cannot be completed** until the environment and authorization prerequisites are met. The disposable PostgreSQL test is useful but is not a substitute for Supabase integration. **Security Hold remains.**
