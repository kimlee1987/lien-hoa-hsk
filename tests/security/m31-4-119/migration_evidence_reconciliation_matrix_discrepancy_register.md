# M31.4.119 — Migration Evidence Reconciliation Matrix & Discrepancy Register

**Status:** Documentation-only reconciliation completed. Deployment/database state remains UNKNOWN / NOT TESTED.
**Repository:** kimlee1987/lien-hoa-hsk
**Branch:** test/m31-4-4-rls-isolated
**Pinned commit:** 269f22c8490aacae759942c865f361504d8a12e0
**Tree SHA:** 2090949b487d2e73506877ccbd8ce984e3d6006f
**Prior milestone:** M31.4.118

## 1. Fresh repository verification

GitHub branch ref resolves to 269f22c8490aacae759942c865f361504d8a12e0; parent is 74ede23e5181fc1e26bc453bd4a1786f84baf41c. Commit signature is unverified (unsigned). Branch protection is disabled (protected=false).

A fresh recursive tree read returned truncated=false, 402 entries and 40 SQL blobs. This differs from the prior M31.4.116 count of 396 entries for the same tree SHA. Preserve both observations; do not silently rewrite history.

Comparison against main: diverged, 231 ahead / 13 behind; merge base fe9e5fa75a829c66050ff5f22c8d33920f7d7b21. No merge, rebase, reset, or branch rewrite performed.

## 2. Evidence state vocabulary

- SOURCE-VERIFIED: exact artifact identity observed at a pinned Git ref.
- OWNER-ATTESTED: traceable owner statement with project/environment, migration, operator, reviewer, UTC timestamp, approval reference, and evidence location.
- RUNTIME-OBSERVED: separately authorized, scoped live observation.
- RECONCILED: all evidence required by acceptance criteria agrees.
- UNKNOWN: evidence absent or insufficient.
- NOT TESTED: no test executed.
- BLOCKED: authorization absent.
- CONFLICT: evidence sources disagree.
- NOT APPLICABLE: approved rationale documented.

Never infer deployment from a filename, migration directory, commit message, SQL header, or existence of a template. UNKNOWN, NOT TESTED, BLOCKED, and CONFLICT are never PASS.

## 3. Complete 40-SQL artifact manifest

All paths and blob SHAs below were read from the pinned recursive tree. Blob SHA is a Git object identifier, not a separately computed SHA-256 digest.

| # | Path | Blob SHA | Classification / state |
|---:|---|---|---|
| 1 | docs/migrations/drafts/hsk-1.17.3-quiz-attempts-writing-submissions-staging-draft.sql | 4150942eea9ca3adadbee4cd4616721e7ef477af | Draft; deployment UNKNOWN |
| 2 | docs/superadmin-role-rls.sql | c80c358768e7b5a0ee913cfb817f627620b0d9a9 | Supporting policy/function; deployment UNKNOWN |
| 3 | supabase/bootstrap-admin-template.sql | 9b29600543f2a228874a241f7fab411c29b13a78 | Commented template; not deployment evidence |
| 4 | supabase/migrations/20261129150834_create_hanzi_writing_sessions.sql | f275c6b0bd0a5d6ca59aedc47342d45eb71827b2 | Migration directory; deployment UNKNOWN |
| 5 | supabase/migrations/20261129151051_create_hanzi_catalog_and_radicals.sql | f697c1db29e4f3b8ff84fd2df3a6eeead261da2f | Migration directory; deployment UNKNOWN |
| 6 | supabase/migrations/20261129151141_seed_hanzi_catalog_examples.sql | d8e05d27b84222adcc6a1d1530c75b7075ce2656 | Seed/DML; deployment UNKNOWN |
| 7 | supabase/migrations/20261129151251_refine_hanzi_catalog_rls_and_indexes.sql | b249b032086bf0d1177ebb2f90513609e681e061 | Policy/index DDL; deployment UNKNOWN |
| 8 | supabase/migrations/20261129162000_seed_hsk1_starter_batch.sql | 30d5be508daeede3b7fe2f59842f8ef4b8c67058 | Seed/DML; deployment UNKNOWN |
| 9 | supabase/migrations/20261129163000_expand_hsk1_vocabulary_batch.sql | 90ac73816146c6a26a3e46ba604de8896d1c2080 | Seed/DML; deployment UNKNOWN |
| 10 | supabase/migrations/20261129164000_hsk1_complete_150_curated.sql | 43c6dc2cbea809677f1510e4d95383827b53799c | Seed/DML; deployment UNKNOWN |
| 11 | supabase/migrations/20261129_add_missing_fk_indexes.sql | 31ef393a06c12c03f1c2c12209560ae287fb1e4b | Index DDL; deployment UNKNOWN |
| 12 | supabase/migrations/20261129_cms_role_based_content_policies.sql | ee2e4798a361e013c2f61ef4581a59d91bdde163 | Comment-only historical artifact |
| 13 | supabase/migrations/20261129_seed_initial_hsk_levels.sql | 8a506ae8410b037f33b2c506b7bee6519e3095f4 | Seed/DML; deployment UNKNOWN |
| 14 | supabase/migrations/20261201_editor_draft_admin_publish.sql | c06c6c87cbb4830a0e1ac8f79f18cb4eec101548 | Policy DDL; deployment UNKNOWN |
| 15 | supabase/migrations/20261201_rls_editor_draft_lockdown.sql | 15459e640114c81c9dcf6137d9299662e94ecc2c | Review/Staging-oriented policy artifact; NOT TESTED |
| 16 | supabase/migrations/20261201_rls_select_policy_consolidation.sql | c44443d505ed02730c0039105cf2735a3306edce | Review/Staging-oriented policy artifact; NOT TESTED |
| 17 | tests/security/m31-4-11/remediation_candidate.sql | 3fdff7754e62e269723bf86c573790dfb492a225 | Candidate; NOT TESTED |
| 18 | tests/security/m31-4-11/rollback_candidate.sql | efa61c311b61a7b2bf846d53a69b952381e28f00 | Rollback candidate; NOT TESTED |
| 19 | tests/security/m31-4-11/test_assertions.sql | 149b0b39a935fae0c5149e749641860a9c4d8fe1 | Assertions; NOT TESTED |
| 20 | tests/security/m31-4-11/test_behavior.sql | fe97dac14d46a1c429120b4d0d3a357f5e92809a | Behavior test; NOT TESTED |
| 21 | tests/security/m31-4-12/read_only_matrix_query.sql | 6a73d2e053e1e6b31334960e98e90edd1913fbe0 | Read-only query artifact; NOT TESTED |
| 22 | tests/security/m31-4-13/grant_assertions.sql | 180fdd6029955803a3aae4c45d1e6a18122b3859 | Assertions; NOT TESTED |
| 23 | tests/security/m31-4-13/grant_behavior.sql | 2c270ae028c4c3fac5e280e5b27144c8979876bc | Behavior test; NOT TESTED |
| 24 | tests/security/m31-4-13/grant_candidate.sql | 11b5a66a6164ba0566f5e946ede43c6d9c7236f0 | Candidate; NOT TESTED |
| 25 | tests/security/m31-4-13/rollback_assertions.sql | b6ace9be68e32dabc80ad60951258eb09815ca3f | Rollback assertions; NOT TESTED |
| 26 | tests/security/m31-4-13/rollback_candidate.sql | 8099d3ddc602971081be893c3ad87cf2855a2e66 | Rollback candidate; NOT TESTED |
| 27 | tests/security/m31-4-19/assertions.sql | 66fe552d624f80de4ae3e0a97497ac62a84e8db2 | Assertions; NOT TESTED |
| 28 | tests/security/m31-4-19/candidate.sql | 3b2876807cd3c2535e667cb241485732d5d9481b | Candidate; NOT TESTED |
| 29 | tests/security/m31-4-19/rollback.sql | 4e50b7e5fecec346f7cf80f0b81b470d5f5739e8 | Rollback; NOT TESTED |
| 30 | tests/security/m31-4-20/assertions.sql | b2e65ed2fb71f33971fbf1ce88b1eeb1f9863f63 | Assertions; NOT TESTED |
| 31 | tests/security/m31-4-20/behavior.sql | 110a4d3a9d317362454180ec76af60f3efa197c7 | Behavior test; NOT TESTED |
| 32 | tests/security/m31-4-20/rollback_assertions.sql | 05939b33b04e08c4f37b797626e7bc920da68275 | Rollback assertions; NOT TESTED |
| 33 | tests/security/m31-4-20/setup.sql | ed256fd900ab56c47b84a0fd42451307edb4f79b | Setup; NOT TESTED |
| 34 | tests/security/m31-4-4/anon_visibility_test.sql | 076b422bbba0a4564b0c3065f01116f183db7418 | Visibility test; NOT TESTED |
| 35 | tests/security/m31-4-4/assert_harness.sql | 17833529095f0ec60b2846fc3909876fe61ddd3c | Assertion harness; NOT TESTED |
| 36 | tests/security/m31-4-4/compatibility_post_migration.sql | 132f0c78a63166833438db5fdcc94783e508b65a | Compatibility check; NOT TESTED |
| 37 | tests/security/m31-4-4/m31-4-2_review_migration_exact.sql | 93f8e07875a9461034796fea8981d09cb0ba2e8e | Review artifact; NOT TESTED |
| 38 | tests/security/m31-4-4/policy_mirror_test_only.sql | a84d596feef1110322b104f3c112b4c332cd4398 | Test-only policy mirror; NOT TESTED |
| 39 | tests/security/m31-4-4/role_behavior_test.sql | 3673e1df48e63ed9d4ea76571a835ca36b926727 | Role behavior test; NOT TESTED |
| 40 | tests/security/m31-4-4/setup_disposable_pg.sql | 0305b125bbbeb7ae3f87c41155f1e04d8d6a4847 | Disposable setup; NOT TESTED |

Count check: 13 migration-directory files + 24 security test/candidate files + 3 other SQL artifacts = 40.

## 4. Cross-ledger reconciliation

| Evidence dimension | Result |
|---|---|
| Repository artifact identity | SOURCE-VERIFIED for 40 blobs at pinned tree |
| Owner-attested deployment ledger | No attestation evidence supplied; UNKNOWN |
| Database-state evidence ledger | Not collected; BLOCKED pending separate authorization |
| Migration-to-environment mapping | UNKNOWN |
| public.user_roles DDL provenance | Not located in reviewed SQL artifacts; UNKNOWN |
| Function ownership/effective grants | UNKNOWN / NOT TESTED |
| Effective RLS / FORCE RLS | NOT TESTED |
| Runtime authorization | NOT TESTED |
| Audit backend | PENDING |

## 5. Discrepancy register

| ID | Severity | Discrepancy | State | Closure evidence |
|---|---|---|---|---|
| D-119-01 | High | Same tree SHA previously reported as 396 entries; fresh response is 402 | CONFLICT | Preserve raw response and repeat immutable tree retrieval with documented counting method |
| D-119-02 | High | No authoritative CREATE TABLE public.user_roles in 40 SQL blobs | UNKNOWN | Authoritative historical DDL or approved source-of-origin record |
| D-119-03 | High | SQL headers/commit wording imply application without deployment receipt | UNKNOWN | Owner attestation with environment, migration, operator, reviewer, UTC time, approval, digest |
| D-119-04 | High | Migration-directory presence is not proof of application | UNKNOWN | Per-environment migration ledger and separately authorized state evidence |
| D-119-05 | High | Effective function owner, grants, RLS and FORCE RLS not established | NOT TESTED / BLOCKED | Explicitly authorized read-only catalog evidence |
| D-119-06 | High | Staging synthetic-only assurance and test authorization unconfirmed | BLOCKED | Exact project, synthetic-only assurance, testcase scope, window, operator, reviewer, explicit permission |
| D-119-07 | Medium | Branch unprotected and latest commit unsigned | SOURCE-VERIFIED | Separately approved policy change and verified enforcement |
| D-119-08 | Medium | Branch diverges from main by 231 ahead / 13 behind | SOURCE-VERIFIED | Owner-led divergence review; no merge/rebase in this milestone |

No discrepancy is closed because a template exists. No live evidence was collected.

## 6. Acceptance rules and boundaries

A discrepancy closes only when its acceptance criterion is explicit, evidence has immutable identifiers and digests, authority and collection method are clear, required independent review exists, and limitations/conflicts are recorded.

Production ref kpqvmfmcbhqdkhukknfk is excluded and was not accessed. Staging ref nacgwurchpnqdjrnmbaj was not accessed. No identities/PII, SQL execution, migrations, tests, database reads/writes, Auth/account changes, provisioning, secrets retrieval, deployment, merge, publishing, or remediation occurred.

## 7. Security gate

**NO-GO / SECURITY HOLD.** Documentation and Git provenance do not establish effective runtime security. No RLS, grants, function ownership, trigger, audit, or authorization control is marked PASS.

## 8. Next milestone

**M31.4.120 — Security Evidence Discrepancy Ownership & Immutable Evidence Index**

Create a documentation-only ownership and evidence index for D-119-01 through D-119-08, with accountable role, required evidence, acceptance rule, dependency, and status. Do not assign named individuals or imply owner acceptance without attestation. Keep live-environment items BLOCKED / NOT TESTED until authorization gates are satisfied.