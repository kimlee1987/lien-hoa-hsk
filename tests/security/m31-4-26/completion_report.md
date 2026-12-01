# M31.4.26 — Authoritative SQL Source Acquisition & Provenance Validation

**Status: PARTIAL PASS (SOURCE DISCOVERY) / AUTHORITATIVE ORIGINALS NOT ESTABLISHED / SECURITY HOLD**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Observed branch HEAD at start:** `7d4de10cf227fa86c9f50468b1252614ae0640cb`  
**Scope:** Read-only GitHub repository branch and migration-directory inventory; evidence documentation only.

## 1. Repository-source discovery

Migration directories were enumerated on six branches: `main`, `staging-schema-audit-20261201`, `feature/subscription-activation-20261201`, `feature/vocabulary-import-review`, `feature/subscription-access-control-20261201`, and `test/m31-4-4-rls-isolated`.

Observed counts:
- main: 12 migration files
- staging-schema-audit-20261201: 12
- feature/subscription-activation-20261201: 12
- feature/vocabulary-import-review: 11
- feature/subscription-access-control-20261201: 13
- test/m31-4-4-rls-isolated: 13

Differences between branches include:
- `20261201_subscription_activation_system.sql` appears on main, staging-schema-audit, feature/subscription-activation, and feature/subscription-access-control branches.
- `202612010001_subscription_access_control.sql` appears on feature/subscription-access-control branch.
- The test branch contains `20261201_rls_editor_draft_lockdown.sql` and `20261201_rls_select_policy_consolidation.sql`, which are test/candidate artifacts, not evidence of what was applied live.

## 2. Historical live migration IDs still unresolved

The three identifiers previously observed in live migration history without exact repository filename matches remain unresolved:
- `20261129140815_initial_lien_hoa_hsk_schema`
- `20261201021834_vocabulary_review_workflow`
- `20261201034246_subscription_activation_20261201`

Repository branch inventory does not establish exact source provenance for these live IDs. Filename or feature-branch similarity is not proof of original applied SQL.

## 3. Provenance validation status

| Evidence type | Result |
|---|---|
| Repository branch inventory | PASS — discovery only |
| Candidate migration files across branches | PASS — inventory only |
| Exact source mapping for the 3 unresolved live IDs | NOT ESTABLISHED |
| Cryptographic hash comparison with applied SQL | NOT AVAILABLE |
| Trusted artifact/signature provenance | NOT ESTABLISHED |
| SQL content equivalence / semantic diff | NOT VERIFIED |
| Trigger/function migration provenance | OPEN |
| Staging integration | NOT EXECUTED |

Git commit objects and repository branch content are useful source artifacts, but no trusted deployment artifact, signed provenance, or exact applied-SQL archive was established in this milestone. Observed GitHub commits were not verified as signed.

## 4. Safety

No Supabase SQL was executed. No live DB write, migration replay, grant/policy/trigger change, deploy, merge, publish, or Production operation occurred. Do not reconstruct missing migrations or infer original SQL from live schema. Treat branch candidates as untrusted until independently provenance-validated and reviewed.

## 5. Decision

**Security Hold remains.** Source discovery improved but authoritative SQL recovery and provenance validation are incomplete. Do not proceed to SQL artifact diff as an equivalence verdict, remediation, staging integration, or release.

## 6. Next prerequisites

Obtain an authorized original artifact for each unresolved migration (for example, an archived exact SQL file from the deployment operator/source-control record), plus trusted evidence connecting that artifact to the applied migration ID. Then calculate content hashes, compare candidate sources byte-for-byte, and perform a reviewed semantic diff. Keep all subsequent validation isolated and explicitly authorized.
