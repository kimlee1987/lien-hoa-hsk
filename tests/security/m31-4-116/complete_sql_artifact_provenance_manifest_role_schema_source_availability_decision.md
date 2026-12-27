# M31.4.116 — Complete SQL Artifact Provenance Manifest & Role-Schema Source Availability Decision

**Status:** PARTIAL PASS — complete recursive-tree inventory of SQL blobs on the pinned security-branch snapshot and bounded static classification completed. No authoritative `public.user_roles` table-creation DDL was located in the reviewed current SQL artifacts. This is a repository-source finding only; deployed schema and migration application state remain UNKNOWN / NOT TESTED.

**Repository:** `kimlee1987/lien-hoa-hsk`  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline branch head:** `add3c2f5e7a315f75d599f5c8549dbc5e8b972cf`  
**Baseline tree SHA:** `edec22587937bb1910f5e627ad2e0ce39fca6109`  
**Recursive tree:** 396 entries; 240 blobs; 156 tree entries; `truncated=false`.  
**Compare against main:** 228 ahead / 13 behind; status diverged; merge base `fe9e5fa75a829c66050ff5f22c8d33920f7d7b21`.  
**Prior milestone:** M31.4.115.  
**Review mode:** Read-only GitHub branch/tree/blob inspection and documentation-only output. No SQL execution, test execution, live database access, identity/PII inspection, or remediation.

## 1. Snapshot and count reconciliation

The current security branch head was independently resolved through the GitHub branch ref and branch commit history. The head remains `add3c2f5e7a315f75d599f5c8549dbc5e8b972cf`; its parent is `239a11072805906c0b90c88fabbd2ee59b4e5d63`. The head commit is dated 2026-12-26T02:25:14Z and is unsigned (`verification.verified=false`, reason `unsigned`).

A fresh recursive tree read at the head tree SHA returned `truncated=false`. The tree contains 396 entries, including 240 blobs and 156 tree entries.

**Important reconciliation:** the earlier M31.4.115 report recorded 394 entries / 239 blobs / 155 tree entries for its reviewed baseline. The fresh immutable tree read for that same head tree SHA now returns 396 entries / 240 blobs / 156 tree entries. This discrepancy is recorded rather than silently overwriting the earlier report. The recursive response used for this milestone is the current observed evidence; investigate whether the earlier counts were transcription or parsing errors. The SQL file count is independently 40.

## 2. SQL artifact classification

The 40 SQL blobs are separated by repository role, not by assumption that every `.sql` file is an executable migration:

| Class | Count | Interpretation |
|---|---:|---|
| `supabase/migrations/` | 13 | Versioned migration-directory artifacts; still requires provenance and deployment mapping |
| `tests/security/` | 24 | Test, assertion, setup, candidate, behavior, and rollback artifacts; not production migration authority |
| `docs/migrations/drafts/` | 1 | Draft outside the Supabase migration directory; header explicitly marks it draft/staging-only |
| `docs/superadmin-role-rls.sql` | 1 | Supporting function/policy artifact; header contains a repository claim of prior remote application, not independently verified |
| `supabase/bootstrap-admin-template.sql` | 1 | Commented bootstrap template; no active INSERT statement in the retrieved file |

The prior M31.4.115 statement about **13 migration-directory SQL files** is consistent with the current tree. It must not be misread as a count of all SQL blobs: the full repository snapshot contains 40 SQL blobs.

## 3. Static classification of key artifacts

The following observations are based on file content fetched by explicit branch ref and compared with the corresponding tree blob SHA:

- `docs/migrations/drafts/hsk-1.17.3-quiz-attempts-writing-submissions-staging-draft.sql` is explicitly labelled DRAFT ONLY and says it is not yet a Supabase migration. It contains table/policy/grant SQL text; it must not be treated as applied migration history.
- `docs/superadmin-role-rls.sql` contains a `private.is_superadmin()` function definition and policy/grant statements, but does not create `public.user_roles`. Its header's Production application statement remains an unverified repository comment.
- `supabase/bootstrap-admin-template.sql` contains only commented placeholder INSERT lines; it is not active schema DDL or proof of role assignment.
- The 13 files under `supabase/migrations/` include two table-creation files for Hanzi/writing objects, seed/index/policy artifacts, and a comment-only CMS policy stub. The reviewed migration directory does not contain `CREATE TABLE public.user_roles` or an equivalent role-table creation declaration.
- The migration-directory source scan found no `CREATE FUNCTION` or `CREATE TRIGGER` declarations in those 13 files. This bounded source observation does not prove the deployed database has no functions or triggers.
- The two 2026-12-01 RLS artifacts carry review/Staging-oriented headers; their presence in Git does not prove they were applied to any environment.
- SQL under `tests/security/` includes setup, assertions, behavior, candidate, compatibility, and rollback artifacts. No test or candidate SQL was executed during this milestone.

## 4. Complete SQL blob manifest

All 40 SQL paths in the recursive tree are listed below. Blob SHA identifies the exact Git object; file size is the tree-reported byte count. These are Git blob identifiers, not locally computed SHA-256 digests.

| Path | Git blob SHA | Bytes | Classification |
|---|---|---:|---|
| `docs/migrations/drafts/hsk-1.17.3-quiz-attempts-writing-submissions-staging-draft.sql` | `4150942eea9ca3adadbee4cd4616721e7ef477af` | 6359 | Unapplied draft outside migration directory |
| `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` | 1985 | Supporting policy/function artifact |
| `supabase/bootstrap-admin-template.sql` | `9b29600543f2a228874a241f7fab411c29b13a78` | 250 | Commented bootstrap template |
| `supabase/migrations/20261129_add_missing_fk_indexes.sql` | `31ef393a06c12c03f1c2c12209560ae287fb1e4b` | 801 | Versioned migration directory |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | 230 | Versioned migration directory |
| `supabase/migrations/20261129_seed_initial_hsk_levels.sql` | `8a506ae8410b037f33b2c506b7bee6519e3095f4` | 1498 | Versioned migration directory |
| `supabase/migrations/20261129150834_create_hanzi_writing_sessions.sql` | `f275c6b0bd0a5d6ca59aedc47342d45eb71827b2` | 1403 | Versioned migration directory |
| `supabase/migrations/20261129151051_create_hanzi_catalog_and_radicals.sql` | `f697c1db29e4f3b8ff84fd2df3a6eeead261da2f` | 2420 | Versioned migration directory |
| `supabase/migrations/20261129151141_seed_hanzi_catalog_examples.sql` | `d8e05d27b84222adcc6a1d1530c75b7075ce2656` | 2763 | Versioned migration directory |
| `supabase/migrations/20261129151251_refine_hanzi_catalog_rls_and_indexes.sql` | `b249b032086bf0d1177ebb2f90513609e681e061` | 3029 | Versioned migration directory |
| `supabase/migrations/20261129162000_seed_hsk1_starter_batch.sql` | `30d5be508daeede3b7fe2f59842f8ef4b8c67058` | 3697 | Versioned migration directory |
| `supabase/migrations/20261129163000_expand_hsk1_vocabulary_batch.sql` | `90ac73816146c6a26a3e46ba604de8896d1c2080` | 16338 | Versioned migration directory |
| `supabase/migrations/20261129164000_hsk1_complete_150_curated.sql` | `43c6dc2cbea809677f1510e4d95383827b53799c` | 1091 | Versioned migration directory |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | 5833 | Versioned migration directory |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | 6583 | Versioned migration directory |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | 5087 | Versioned migration directory |
| `tests/security/m31-4-11/remediation_candidate.sql` | `3fdff7754e62e269723bf86c573790dfb492a225` | 1904 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-11/rollback_candidate.sql` | `efa61c311b61a7b2bf846d53a69b952381e28f00` | 1244 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-11/test_assertions.sql` | `149b0b39a935fae0c5149e749641860a9c4d8fe1` | 1224 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-11/test_behavior.sql` | `fe97dac14d46a1c429120b4d0d3a357f5e92809a` | 3309 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-12/read_only_matrix_query.sql` | `6a73d2e053e1e6b31334960e98e90edd1913fbe0` | 1221 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-13/grant_assertions.sql` | `180fdd6029955803a3aae4c45d1e6a18122b3859` | 18884 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-13/grant_behavior.sql` | `2c270ae028c4c3fac5e280e5b27144c8979876bc` | 14712 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-13/grant_candidate.sql` | `11b5a66a6164ba0566f5e946ede43c6d9c7236f0` | 1911 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-13/rollback_assertions.sql` | `b6ace9be68e32dabc80ad60951258eb09815ca3f` | 22155 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-13/rollback_candidate.sql` | `8099d3ddc602971081be893c3ad87cf2855a2e66` | 696 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-19/assertions.sql` | `66fe552d624f80de4ae3e0a97497ac62a84e8db2` | 1108 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-19/candidate.sql` | `3b2876807cd3c2535e667cb241485732d5d9481b` | 2348 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-19/rollback.sql` | `4e50b7e5fecec346f7cf80f0b81b470d5f5739e8` | 1921 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-20/assertions.sql` | `b2e65ed2fb71f33971fbf1ce88b1eeb1f9863f63` | 1493 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-20/behavior.sql` | `110a4d3a9d317362454180ec76af60f3efa197c7` | 3275 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-20/rollback_assertions.sql` | `05939b33b04e08c4f37b797626e7bc920da68275` | 386 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-20/setup.sql` | `ed256fd900ab56c47b84a0fd42451307edb4f79b` | 2078 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-4/anon_visibility_test.sql` | `076b422bbba0a4564b0c3065f01116f183db7418` | 839 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-4/assert_harness.sql` | `17833529095f0ec60b2846fc3909876fe61ddd3c` | 2926 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-4/compatibility_post_migration.sql` | `132f0c78a63166833438db5fdcc94783e508b65a` | 3030 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-4/m31-4-2_review_migration_exact.sql` | `93f8e07875a9461034796fea8981d09cb0ba2e8e` | 18446 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-4/policy_mirror_test_only.sql` | `a84d596feef1110322b104f3c112b4c332cd4398` | 3346 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-4/role_behavior_test.sql` | `3673e1df48e63ed9d4ea76571a835ca36b926727` | 4463 | Security test / candidate / rollback artifact |
| `tests/security/m31-4-4/setup_disposable_pg.sql` | `0305b125bbbeb7ae3f87c41155f1e04d8d6a4847` | 13048 | Security test / candidate / rollback artifact |

## 5. Role-schema source availability decision

**Decision for this milestone:** do not reconstruct or invent `public.user_roles` DDL.

Evidence supports only the following bounded statement: no authoritative table-creation DDL for `public.user_roles` was found in the 40 current SQL blobs listed in this complete recursive-tree manifest, including the 13 migration-directory files and the historical/helper artifacts already reviewed. This does not rule out an external repository, a manual SQL operation, an untracked artifact, or an earlier database change outside the inspected Git history.

Required authoritative closure sources, if they exist:
1. Original schema/migration source from the system that created `public.user_roles`.
2. Attributable migration/change record with immutable version and reviewer.
3. Owner-confirmed canonical source-of-truth decision.
4. Separately authorized catalog evidence for deployed state, only after all live-check approvals and synthetic-only safeguards are satisfied.

Until then, table constraints, foreign keys, indexes, ownership, RLS/FORCE RLS, and deployed privileges remain UNKNOWN.

## 6. Evidence integrity and governance corrections

1. Distinguish `supabase/migrations/` count (13) from total SQL blob count (40).
2. Keep drafts, documentation artifacts, bootstrap templates, tests, candidates, and rollback files out of the applied-migration ledger unless independently attributable evidence proves otherwise.
3. Record repository, branch, head commit, tree SHA, path, blob SHA, retrieval timestamp, reviewer, and classification for every future source claim.
4. Treat GitHub unsigned commit metadata as unsigned; a blob match confirms content identity, not author signature authenticity.
5. Do not use source comments that claim remote application as deployment evidence.
6. Do not infer a database object is absent because its DDL is absent from the repository snapshot.
7. Do not run any SQL in this documentation milestone.

## 7. Security boundary and gate

- Production project ref `kpqvmfmcbhqdkhukknfk`: **EXCLUDED — DO NOT ACCESS**.
- Staging project ref `nacgwurchpnqdjrnmbaj`: not accessed; synthetic-only assurance remains unconfirmed.
- No database reads/writes, SQL, migrations, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, active security tests, or synthetic writes.
- No identities or PII inspected.
- No build, lint, type-check, or test suite executed.

**Security gate: NO-GO / SECURITY HOLD.** Source inventory is not deployment evidence. Unknown, unavailable, blocked, and untested are not pass.

## 8. Next milestone

**M31.4.117 — Migration-Directory Content/History Reconciliation & Non-Migration SQL Boundary Review**

Continue read-only reconciliation of the 13 migration-directory files against Git history and prior evidence reports. Clarify which artifacts are migration source, comment-only records, review candidates, or data seeds. Preserve the distinction between current Git contents and any historical/deployed state. Do not access live projects, replay migrations, or reconstruct missing SQL.
