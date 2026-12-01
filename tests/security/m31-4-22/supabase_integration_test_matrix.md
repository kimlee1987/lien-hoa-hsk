# Supabase Integration Test Matrix — M31.4.22

Test only in an authorized isolated Supabase environment with synthetic fixtures. No production data.

| ID | Feature / Role | Scenario | Expected | Evidence |
|---|---|---|---|---|
| S01 | Data API, anon | Read published learning content | Published rows only; no private tables/data | REST response + policy snapshot |
| S02 | Data API, anon | Read unpublished vocabulary/lesson | Denied or zero rows per design | Request/response |
| S03 | Authenticated user A | Read own profile/progress/review state | Own rows only | JWT role + results |
| S04 | Authenticated user A | Read/update user B rows | Denied/zero affected rows | Negative test |
| S05 | Authenticated user A | Update row owner/user_id to B | WITH CHECK blocks reassignment | SQL/API result |
| S06 | Authenticated user | INSERT/UPDATE/DELETE on curriculum tables | Only matrix-allowed operations succeed; RLS enforced | Privilege matrix |
| S07 | Editor role | CMS content CRUD | Allowed within policy scope; no admin-only delete | Role tests |
| S08 | Admin role | CMS CRUD/delete | Expected admin permissions only | Role tests |
| S09 | SuperAdmin | Privileged access | Correct app role only; role source not user-editable metadata | Auth claims + result |
| S10 | API roles | Direct EXECUTE trigger functions | Denied as intended; trigger operation still works | ACL and trigger tests |
| S11 | Subscription trigger | INSERT/UPDATE with actor | Audit row created; actor correct; payload allowlisted | Event row synthetic |
| S12 | Subscription audit | Sensitive field change | Sensitive provider refs/notes excluded | Event payload assertion |
| S13 | Vocabulary publish | INSERT published, approved/verified/required text | Success only when all conditions true | API/SQL test |
| S14 | Vocabulary publish | INSERT published, NULL/unapproved/unverified/blank | Rejected | Negative tests |
| S15 | Vocabulary publish | UPDATE draft to published, valid | Success | Positive test |
| S16 | Vocabulary publish | UPDATE draft to published, invalid | Rejected | Negative tests |
| S17 | Vocabulary publish | Published row ordinary update | No unintended blocking or bypass | Behavior test |
| S18 | RLS & grants | Table owner/bypass role behavior | Explicitly understood; FORCE RLS decision table per table | Catalog + design |
| S19 | Auth config | Leaked-password protection | Staging config change; signup/reset/change UX validated | Config and flow tests |
| S20 | Rollback | Restore trigger/function/ACL baseline | Baseline definitions/ACLs restored | Catalog snapshots |
| S21 | App regression | Course, unit, lesson, vocab, progress, writing, exam, CMS, profile | No regressions or unauthorized access | Test results |
| S22 | Secrets | Frontend bundles/env | No service_role/secret keys exposed | Static scan |

## Required test users / roles
- Anonymous request.
- Authenticated synthetic learner A and learner B.
- Synthetic Editor, Admin, SuperAdmin accounts created through controlled admin path.
- Service role test only in server-side harness; never browser/client.
- Database owner role and API roles for catalog/behavior tests, documented separately.

## Evidence and reporting
For every case: environment/version, commit SHA, test ID, role/JWT claims (redacted), request/query, expected/actual, result, evidence location, reviewer. Do not store access tokens, passwords, API secrets, or real personal data in logs/artifacts.

## Run order
1. Environment identity and synthetic fixture verification.
2. Baseline schema/function/trigger/ACL snapshots.
3. Role/grant/RLS tests.
4. Auth and app-flow regression.
5. Candidate apply in staging.
6. Trigger/function behavioral tests.
7. Rollback rehearsal.
8. Repeat baseline comparisons and document deviations.
9. Independent review; no production rollout in this test milestone.
