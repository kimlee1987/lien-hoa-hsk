# M31.4.28 — SQL Artifact Diff & Drift Classification

**Status: PARTIAL PASS (REPOSITORY INVENTORY CLASSIFICATION) / APPLIED-SQL DIFF NOT POSSIBLE / SECURITY HOLD**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline HEAD:** `7567c5e121782f77f003fe31907d1b1799c0a6ec`  
**Scope:** Read-only classification of repository migration artifacts and branch differences. No live SQL execution.

## 1. Classification rules
- **Identical repository artifact:** Git blob SHA-1 matches between branches. Establishes repository object identity only.
- **Branch-only candidate:** Artifact appears on one reviewed branch but not on the compared branch set.
- **Unmapped live migration:** Live history ID lacks exact authoritative source mapping.
- **Candidate / test-only:** Branch file is not evidence of live deployment.
- **Unverified drift:** Live schema or migration history observation cannot be proven equivalent/different to source SQL without the original applied SQL.

## 2. Repository comparison observations
### Common migration artifacts
The reviewed branch inventories show common repository artifacts with matching Git blob SHA-1 identifiers, including the Hanzi-writing/catalog migrations, HSK1 seed/expansion batches, FK-index migration, CMS role-policy migration, HSK level seed, and editor draft/publish migration. These are classified **IDENTICAL REPOSITORY OBJECTS** for branches where the matching blob IDs were observed.

### Branch-specific candidates
| Artifact | Classification | Evidence boundary |
|---|---|---|
| `20261201_subscription_activation_system.sql` | Common candidate across main, staging-schema-audit, feature/subscription-activation, and feature/subscription-access-control | Repository artifact; not mapped byte-for-byte to applied live migration |
| `202612010001_subscription_access_control.sql` | Feature-branch-only candidate in feature/subscription-access-control inventory | Candidate source; deployment status not established |
| `20261201_rls_editor_draft_lockdown.sql` | Test-branch candidate | Not evidence of live deployment |
| `20261201_rls_select_policy_consolidation.sql` | Test-branch candidate | Not evidence of live deployment |

## 3. Live migration identifiers: drift classification
| Live migration identifier | Classification | Reason |
|---|---|---|
| `20261129140815_initial_lien_hoa_hsk_schema` | UNMAPPED / UNKNOWN | No exact original source artifact established |
| `20261201021834_vocabulary_review_workflow` | UNMAPPED / UNKNOWN | No exact original source artifact established |
| `20261201034246_subscription_activation_20261201` | UNMAPPED / UNKNOWN | Candidate filename similarity is insufficient; authoritative artifact unavailable |

No finding of **confirmed SQL drift** or **confirmed equivalence** is made for these live IDs. They remain **UNKNOWN / PROVENANCE GAP**.

## 4. SQL-level diff results
| Diff / validation | Result |
|---|---|
| Repository file inventory diff | PASS — branch-level presence/absence classified |
| Git blob object identity for common files | PARTIAL PASS — repository-to-repository |
| Full SQL text diff against authoritative applied originals | NOT POSSIBLE |
| Semantic diff against exact live-applied SQL | NOT VERIFIED |
| Drift classification for 3 unresolved live IDs | UNKNOWN / UNMAPPED |
| Staging schema comparison | NOT EXECUTED |

## 5. Safety
No SQL executed. No Supabase live or staging writes, migration replay, policy/grant/trigger modifications, deployment, merge, publishing, or Production changes.

## 6. Decision
**Security Hold remains.** M31.4.28 is complete only as an inventory-level candidate classification. It does not establish live drift or equivalence.

M31.4.29 may finalize the remediation documentation and isolated regression package with unresolved source provenance explicitly retained as a blocker. Do not present any remediation SQL as approved to apply.
