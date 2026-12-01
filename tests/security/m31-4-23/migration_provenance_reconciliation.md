# M31.4.23 — Migration Provenance Reconciliation

**Status: PARTIAL PASS — migration/source discrepancies confirmed by inventory; provenance remains unresolved.**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Date:** 2026-12-01  
**Scope:** Read-only Supabase migration history + GitHub branch tree comparison.

## 1. Evidence sources
- Supabase migration history listing for project `kpqvmfmcbhqdkhukknfk` (read-only list).
- Git tree of branch `test/m31-4-4-rls-isolated`, recursive.
- Live function/trigger findings documented in M31.4.17–18.
- Current repo migration directory inventory (13 SQL files).

## 2. Migration count reconciliation
- Live migration history: **15 entries**.
- Test branch `supabase/migrations`: **13 files**.
- This is a count discrepancy; count alone does not prove migrations were omitted, because some repository files use non-versioned names and may represent equivalent artifacts.

## 3. Live history entries not found as exact repository filenames
| Live version | Live migration name | Repository exact filename | Status |
|---|---|---|---|
| 20261129140815 | initial_lien_hoa_hsk_schema | Not found | **Critical provenance gap** |
| 20261201021834 | vocabulary_review_workflow | Not found | **Critical provenance gap** |
| 20261201034246 | subscription_activation_20261201 | Not found | **Critical provenance gap** |

## 4. Potential filename/time mapping requiring SQL diff
The branch includes these migration artifacts, but filenames/version identifiers do not exactly match Live history:
| Repository file | Possible Live counterpart | Classification |
|---|---|---|
| `20261129_add_missing_fk_indexes.sql` | `20261129141309_add_missing_fk_indexes` | Possible equivalent; SQL/history diff required |
| `20261129_seed_initial_hsk_levels.sql` | `20261129141640_seed_initial_hsk_levels` | Possible equivalent; SQL/history diff required |
| `20261129_cms_role_based_content_policies.sql` | `20261129141712_cms_role_based_content_policies` | Possible equivalent; artifact comment says direct project application; diff required |
| `20261201_editor_draft_admin_publish.sql` | No exact name in Live list | Repo artifact likely captures a direct change; verify Live definition and history |
| `20261201_rls_editor_draft_lockdown.sql` | No exact name in Live list | Review-only candidate; must not assume applied |
| `20261201_rls_select_policy_consolidation.sql` | No exact name in Live list | Staging review candidate; must not assume applied |

## 5. Trigger/function provenance
Live application trigger/function pair:
- `public.user_subscriptions.subscription_change_audit` → `private.audit_subscription_change()` (AFTER INSERT OR UPDATE).
- `public.vocabulary.vocabulary_publish_guard` → `public.guard_vocabulary_publish()` (BEFORE UPDATE OF is_published).

Repository scan of branch migration tree and code tree did not locate exact function/trigger source declarations matching the live object names. GitHub search was empty but default-branch-indexed; treat it as supplementary, not conclusive. Full migration history and exact live function definitions must be reconciled.

## 6. Classification
- **Confirmed inventory gap:** Live migration-history entries do not have exact filename matches in the branch.
- **Not confirmed drift:** The gap may represent migrations not committed, renamed/legacy files, direct project changes, or historical artifacts.
- **Open:** SQL-equivalence comparison for possible mappings, origin of trigger/function definitions, and canonical source of truth.

## 7. Required closure evidence
1. Retrieve/export full SQL for the three missing Live migrations through authorized migration history/source archive; do not export secrets/data.
2. Review and compare SQL to branch files; record SHA-256/commit for each reviewed artifact.
3. Identify exact migration that creates the two application triggers and functions, or document direct project change and approval context.
4. Compare Live catalog definitions with reconstructed migration result in isolated database.
5. Assign canonical source; create missing repository migration documentation/artifacts only after verified SQL and review. Do not recreate guessed SQL.
6. Confirm migration ledger reconciliation and repeat read-only gate.

**Release implication:** RG-08 remains BLOCKED. No production remediation or migration replay is authorized.
