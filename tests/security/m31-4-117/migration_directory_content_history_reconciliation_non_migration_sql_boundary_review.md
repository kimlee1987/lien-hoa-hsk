# M31.4.117 — Migration-Directory Content/History Reconciliation & Non-Migration SQL Boundary Review

**Status:** PARTIAL PASS — read-only review of all 13 SQL files under `supabase/migrations/`, their current branch blob identities, and their per-path Git history completed. No deployment state is inferred from file placement, comments, or commit messages. No SQL was executed.

**Repository:** `kimlee1987/lien-hoa-hsk`  
**Branch:** `test/m31-4-4-rls-isolated`  
**Pinned branch head:** `cb8a47a788970cad92951eb7e85a0b917b0e995a`  
**Pinned head tree:** `39c4a199290c7603b9e9710e06290fca2b4f31e4`  
**Prior milestone:** M31.4.116  
**Review mode:** GitHub read-only branch, tree, file and per-path commit-history inspection; documentation-only output.

## 1. Snapshot and retrieval scope

The branch endpoint resolved to `cb8a47a788970cad92951eb7e85a0b917b0e995a`. Its parent is `add3c2f5e7a315f75d599f5c8549dbc5e8b972cf`. The branch endpoint reports `protected=false` and protection `enabled=false`; this is a governance observation only. No protection settings were changed.

The immutable tree SHA is `39c4a199290c7603b9e9710e06290fca2b4f31e4`. M31.4.116 recorded 396 entries, 240 blobs and 156 tree entries with `truncated=false`. The 13 migration-directory paths were fetched explicitly from the named branch. Per-path commit history was queried for all 13 paths. Each returned one relevant commit in the requested history window; commit signatures are reported by GitHub as unverified/unsigned.

## 2. Reconciliation of all 13 migration-directory files

| Path | Current blob SHA | Content classification | Per-path Git history (commit / message) |
|---|---|---|---|
| `20261129_add_missing_fk_indexes.sql` | `31ef393a06c12c03f1c2c12209560ae287fb1e4b` | Executable index DDL (`CREATE INDEX IF NOT EXISTS`) | `81badd1a37c722dac1b6132e3aeaf3126935953d` — “record Supabase migration …” |
| `20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | Comment-only historical record; no executable SQL statement in current blob | `868ccff554e37a42ddfa1f546d5ba8ca2b4fffbc` — “record Supabase migration …” |
| `20261129_seed_initial_hsk_levels.sql` | `8a506ae8410b037f33b2c506b7bee6519e3095f4` | Executable DML seed/upsert for curriculum version and HSK levels | `9971d0910c634483501b85717613c9c139f3d31b` — “record Supabase migration …” |
| `20261129150834_create_hanzi_writing_sessions.sql` | `f275c6b0bd0a5d6ca59aedc47342d45eb71827b2` | Schema DDL / table creation | `36e3844e07cba202405003a16c26ad06045d3364` — “Track applied Supabase Hanzi schema migration …” |
| `20261129151051_create_hanzi_catalog_and_radicals.sql` | `f697c1db29e4f3b8ff84fd2df3a6eeead261da2f` | Schema DDL / catalog and radical objects | `eccf9c21b9cee5785c0042a6e37ad099c9afd1fc` — “Track applied Supabase Hanzi schema migration …” |
| `20261129151141_seed_hanzi_catalog_examples.sql` | `d8e05d27b84222adcc6a1d1530c75b7075ce2656` | Executable DML seed for catalog examples | `22c62de9b72680beed05ec30f32e11ec64869063` — “Track applied Supabase Hanzi schema migration …” |
| `20261129151251_refine_hanzi_catalog_rls_and_indexes.sql` | `b249b032086bf0d1177ebb2f90513609e681e061` | Schema/security DDL: policy/index refinement | `5b9ccc27d9232c2dc0c742e7ca394f4a2bd4d0ea` — “Track applied Supabase Hanzi schema migration …” |
| `20261129162000_seed_hsk1_starter_batch.sql` | `30d5be508daeede3b7fe2f59842f8ef4b8c67058` | Executable DML seed for HSK 1 vocabulary | `67f2c6466474497dc88d6bf7d6e54717b8c7fe26` — “Seed curated HSK 1 starter vocabulary batch” |
| `20261129163000_expand_hsk1_vocabulary_batch.sql` | `90ac73816146c6a26a3e46ba604de8896d1c2080` | Executable DML seed/expansion for HSK 1 vocabulary | `5c99d1427e8f2437b1d8ffe7576879b9452bdf20` — “Expand curated HSK 1 vocabulary dataset” |
| `20261129164000_hsk1_complete_150_curated.sql` | `43c6dc2cbea809677f1510e4d95383827b53799c` | Executable DML seed for final curated HSK 1 entries | `443998b3f6744deaa9254d28166e8cd86c6caddf` — “Complete 150-entry curated HSK 1 starter set” |
| `20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | Executable transactional RLS policy DDL; header says it matches a direct Supabase change | `fe9e5fa75a829c66050ff5f22c8d33920f7d7b21` — “Add migration for editor draft and admin publish permissions” |
| `20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | Executable transactional RLS policy DDL; header explicitly says review only / do not apply to Production; Staging requires approval | `40918771b1382c7e0be719860614934dedb429ce` — “Draft RLS hardening migration for HSK 1.17.8” |
| `20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | Executable transactional SELECT-policy DDL; header says intended for Staging review/application only | `fcdcc4bd991db4d315ca3624030002c14ab3afa2` — “Draft consolidate overlapping Staging SELECT RLS policies” |

**Classification totals (by dominant content purpose, not deployment state):**
- 4 schema/security DDL files (indexes, tables, RLS/policy changes; includes the comment-only file only as a historical artifact? No: the comment-only file is counted separately below).
- 5 executable DML seed files.
- 1 comment-only historical artifact.
- 3 RLS policy DDL files dated 2026-12-01.

The first category contains the index DDL, two Hanzi schema/security files, and one policy/index refinement; the three December 1 policy files are separated for clarity. Therefore the mutually exclusive totals are: **4 schema/index DDL, 5 DML seed, 1 comment-only record, 3 policy DDL = 13**.

## 3. History interpretation and deployment boundary

Git commit messages are repository history metadata, not independent deployment receipts:
- Messages containing “Track applied” are claims encoded in commit titles. They do not prove a specific Supabase project received the exact blob.
- “record Supabase migration” likewise records a repository artifact, not its runtime state.
- The 2026-12-01 policy migration commit and file headers identify intended changes/review scope but do not prove whether, when, or where the SQL ran.
- A file's presence under `supabase/migrations/` does not by itself prove that the Supabase migration ledger accepted it.
- Current blob SHA proves the content identity in this Git snapshot only.

No migration ledger, database catalog, live project or environment was queried.

## 4. Specific governance findings

1. `20261129_cms_role_based_content_policies.sql` is comment-only despite its migration-directory location and “record migration” commit title. Do not count it as executable policy DDL.
2. `20261201_rls_editor_draft_lockdown.sql` and `20261201_rls_select_policy_consolidation.sql` contain executable SQL but carry review/Staging-only wording. Their file presence is not authorization to execute them.
3. The vocabulary/Hanzi seed files contain executable DML. Their existence does not prove that records were inserted into any environment.
4. The 2026-12-01 editor/admin policy file says it matches a direct Supabase change. This remains a source comment, not independent environment evidence.
5. The per-path Git commit messages that say “Track applied” remain unsigned commits in the queried results (`verification.verified=false`). Content provenance and author-signature verification are separate controls.
6. The reviewed migration directory still contains no authoritative `CREATE TABLE public.user_roles` source, consistent with M31.4.114–116's bounded findings.

## 5. Applied-migration ledger decision

For governance, maintain three separate records rather than a single inferred “applied” list:

- **Repository artifact ledger:** path, current blob SHA, branch head/tree SHA, file classification, per-path commit SHA, retrieval timestamp.
- **Owner-attested deployment ledger:** exact project/environment, migration identifier, applied timestamp, operator, reviewer, approval reference, immutable artifact digest and execution outcome. Not available in this read-only review.
- **Database-state evidence ledger:** separately authorized, scope-limited catalog evidence and collection metadata. Not available and not authorized in this run.

Until those ledgers can be reconciled with approved evidence, mark deployment state **UNKNOWN / NOT VERIFIED** for every migration. Do not treat any file or commit message as a pass.

## 6. Security boundary

- Production project ref `kpqvmfmcbhqdkhukknfk`: **EXCLUDED — DO NOT ACCESS**.
- Staging project ref `nacgwurchpnqdjrnmbaj`: not accessed; synthetic-only assurance remains unconfirmed.
- No SQL, migrations, tests, database reads/writes, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing or remediation.
- No identities or PII inspected.
- No live environment checks were performed.

**Security gate: NO-GO / SECURITY HOLD.** Source classification is not deployment verification. Unknown, blocked and untested are not pass.

## 7. Next milestone

**M31.4.118 — Migration Ledger Evidence Requirements & Owner-Attestation Governance Package**

Prepare a documentation-only evidence template defining minimum owner-attested deployment provenance and the boundary between repository, deployment-ledger and database-catalog evidence. Do not query or alter any environment.
