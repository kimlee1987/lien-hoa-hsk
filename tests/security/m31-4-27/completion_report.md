# M31.4.27 — Migration Source Chain Reconstruction & Hash Verification

**Status: PARTIAL PASS (REPOSITORY OBJECT COMPARISON) / AUTHORITATIVE SOURCE CHAIN NOT RECONSTRUCTED / SECURITY HOLD**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline HEAD:** `60f83bb9e2ccc0764ecf4122a04d3a7ee6d3fba6`  
**Scope:** Read-only comparison of repository migration inventories and Git blob object identifiers across selected branches. Evidence-only.

## 1. Branches inspected
- `main` — `1aa7709d2fd42adadff6d2e50ce2f3254825dbad`
- `staging-schema-audit-20261201` — `2e3fb6be3b9cf6d81a781c0878777175a55eda69`
- `feature/subscription-activation-20261201` — `7e391d44e23937725c5ebdcc74b3f69f352a0944`
- `feature/subscription-access-control-20261201` — `5c03f34554379ba7e7e49fcd72959217dbf3a321`
- `test/m31-4-4-rls-isolated` — `60f83bb9e2ccc0764ecf4122a04d3a7ee6d3fba6`

## 2. Repository object comparison
Repository tree inventories show identical Git blob SHA-1 object IDs for the common migration artifacts across several branches, including:
- `20261129150834_create_hanzi_writing_sessions.sql`
- `20261129151051_create_hanzi_catalog_and_radicals.sql`
- `20261129151141_seed_hanzi_catalog_examples.sql`
- `20261129151251_refine_hanzi_catalog_rls_and_indexes.sql`
- `20261129162000_seed_hsk1_starter_batch.sql`
- `20261129163000_expand_hsk1_vocabulary_batch.sql`
- `20261129164000_hsk1_complete_150_curated.sql`
- `20261129_add_missing_fk_indexes.sql`
- `20261129_cms_role_based_content_policies.sql`
- `20261129_seed_initial_hsk_levels.sql`
- `20261201_editor_draft_admin_publish.sql`

The Git object identifiers are evidence that the repository blobs are identical where the same object IDs were observed. They are **Git SHA-1 object IDs**, not SHA-256 hashes and not a comparison against the SQL bytes originally applied to Supabase.

Branch-specific differences observed:
- `20261201_subscription_activation_system.sql` is present in main, staging-schema-audit, feature/subscription-activation, and feature/subscription-access-control.
- `202612010001_subscription_access_control.sql` is present in feature/subscription-access-control.
- Test-only RLS candidate files are present on the test branch and are not proof of live deployment.

## 3. Live migration chain reconstruction
The following live migration identifiers still lack authoritative source mapping:
- `20261129140815_initial_lien_hoa_hsk_schema`
- `20261201021834_vocabulary_review_workflow`
- `20261201034246_subscription_activation_20261201`

No deployment archive, exact applied-SQL artifact, trusted signed provenance, or source-to-live-migration mapping was found in the repository evidence reviewed. Similar filenames, branch content, schema observations, and commit dates are not sufficient proof.

## 4. Verification results
| Check | Result |
|---|---|
| Repository migration inventories retrieved | PASS |
| Git blob SHA-1 identity compared for common repository artifacts | PARTIAL PASS — repository-to-repository only |
| SHA-256 of authoritative applied SQL | NOT AVAILABLE |
| Exact SQL artifact mapped to 3 unresolved live IDs | NOT ESTABLISHED |
| Signed/trusted source chain | NOT ESTABLISHED |
| Source SQL semantic equivalence to live | NOT VERIFIED |
| Live Supabase mutation | NOT PERFORMED |
| Staging integration | NOT EXECUTED |

## 5. Safety boundary
No SQL was run against Supabase. No migration replay, live grants/policies/triggers, data mutation, deployment, merge, publish, or Production change occurred. Do not fabricate or reverse-engineer missing migration files from the current schema.

## 6. Decision and next milestone
**Security Hold remains.** Repository object identity can be established for common candidate files, but authoritative source provenance and applied-SQL hash verification cannot be completed with current evidence.

M31.4.28 may proceed only as a clearly labeled **candidate artifact diff and drift classification**, not an equivalence finding, unless original applied SQL and trusted mapping are supplied. Preserve unresolved provenance as a release blocker.
