# M31.4.15 — Role-Based RLS Regression Matrix (Test Design Only)

**Environment:** Disposable CI / future isolated Supabase staging only. Do not run against Main/Production.

## Roles and test identities
- anon: no JWT user
- owner-A: authenticated test user A, owns seeded rows
- owner-B: authenticated test user B, non-owner for A's rows
- editor-A: role editor, synthetic identity
- admin-A: role admin, synthetic identity
- superadmin-A: role superadmin, synthetic identity

## Behavior cases

| Area | Identity | Expected | Mutation? |
|---|---|---|---|
| Published vocabulary/grammar/lesson/unit/level | anon | SELECT published only | No |
| Draft curriculum/content | anon | Cannot read draft | No |
| Draft content | owner-A (ordinary user) | Cannot read CMS draft unless policy grants role | No |
| CMS draft read | editor-A | Can read Draft and Published within intended CMS scope | No |
| CMS draft create | editor-A | Can INSERT Draft; reject Published insert | Test-only |
| CMS draft update | editor-A | Update Draft; reject transition to Published | Test-only |
| CMS publish | admin-A | Allowed only under policy | Test-only |
| CMS delete | editor-A | Reject unless explicit approved policy permits | Test-only |
| CMS delete | admin-A | Policy-specific expected; verify | Test-only |
| Hanzi catalog/radicals write | editor-A | Policy-specific; candidate requires explicit role review | Test-only |
| Hanzi DELETE | editor-A | Expected deny after proposed remediation | Test-only |
| Hanzi DELETE | admin-A / superadmin-A | Verify policy allow | Test-only |
| Owner-scoped exam_attempts | owner-A | SELECT/INSERT own row | Test-only |
| Owner-scoped exam_attempts | owner-B | Cannot read/update/delete A's row | Test-only |
| lesson_progress | owner-A | Read and UPSERT own progress | Test-only |
| lesson_progress | owner-B | Cannot access A's row | Test-only |
| user_profiles | owner-A | Read/update self only | Test-only |
| user_profiles | owner-B | Cannot read/update A profile | Test-only |
| user_roles | owner-A | Self-read only unless role policy permits more | No |
| user_roles management | editor/admin | Deny absent SuperAdmin policy | Test-only |
| user_roles management | superadmin-A | Manage eligible roles; protect SuperAdmin self/target constraints | Test-only |
| subscription_events | owner-A | Verify owner-read policy; no cross-user read | No |
| vocabulary_review_state | owner-A | Read/upsert own state | Test-only |
| vocabulary_review_state | owner-B | Cannot access A's state | Test-only |
| hanzi_writing_sessions | owner-A | Insert own session only | Test-only |
| hanzi_writing_sessions | owner-B | Cannot insert with A user_id; cannot read A sessions | Test-only |
| anon privilege boundary | anon | No DML/private-table privileges after grant candidate | No |
| table privilege boundary | anon/authenticated | No TRUNCATE/TRIGGER/REFERENCES after grant candidate | No |

## Execution rules
1. Seed only synthetic users and rows.
2. Run each case with a real JWT/session or an accurately simulated Supabase role/claims context in isolated environment.
3. Capture expected vs actual, SQL/API error, policy/grant context.
4. Do not mark RLS behavior PASS based only on `has_table_privilege` checks.
5. Test grant candidate and rollback on disposable environment first.
6. Require complete live dependency snapshot and explicit review before staging apply.
7. Production/Main remains prohibited target.
