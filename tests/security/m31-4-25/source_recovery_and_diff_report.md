# M31.4.25 — Source Migration Recovery & SQL Artifact Diff

**Status: PARTIAL PASS — live migration metadata reconfirmed; source recovery and SQL equivalence remain BLOCKED.**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Evidence baseline:** `2b6e01548548d09aa0c8948c293cb3fc209a9737` (M31.4.24 artifacts); repository source files fetched at this branch.  
**Scope:** Read-only live migration metadata, GitHub history search, branch SQL artifact retrieval and content/hash inventory.

## 1. Safety and scope
- Read-only Supabase migration-history listing only.
- No live SQL query/write, schema change, migration replay, Production deployment, merge, or publishing.
- GitHub commit search and branch source fetch used for evidence; no migration SQL reconstructed.
- SQL diff is **blocked** for missing authoritative counterparts; filename/time similarities are not treated as equivalence.

## 2. Live migration ledger (15 entries)
Read-only migration listing reconfirmed all 15 versions:
| Version | Name |
|---|---|
| 20261129140815 | initial_lien_hoa_hsk_schema |
| 20261129141309 | add_missing_fk_indexes |
| 20261129141640 | seed_initial_hsk_levels |
| 20261129141712 | cms_role_based_content_policies |
| 20261129150834 | create_hanzi_writing_sessions |
| 20261129151051 | create_hanzi_catalog_and_radicals |
| 20261129151141 | seed_hanzi_catalog_examples |
| 20261129151251 | refine_hanzi_catalog_rls_and_indexes |
| 20261129153110 | seed_hsk1_starter_batch |
| 20261129153525 | expand_hsk1_vocabulary_batch |
| 20261129153635 | hsk1_complete_150_curated |
| 20261130144303 | superadmin_role_and_rls |
| 20261130144416 | superadmin_rls_helper |
| 20261201021834 | vocabulary_review_workflow |
| 20261201034246 | subscription_activation_20261201 |

## 3. Exact source recovery results
GitHub commit-search queries for the six migration names/versions did not return matching commits. This search is supplementary and not proof the source never existed.
The Supabase migration-history tool returned version/name metadata only; it did not expose the historical SQL bodies. No authorized SQL export/archive containing the missing source was available in the reviewed tools/context.

### Missing exact filename/source
| Live migration | Branch source | Result |
|---|---|---|
| 20261129140815 initial_lien_hoa_hsk_schema | Not located | Source recovery BLOCKED |
| 20261201021834 vocabulary_review_workflow | Not located | Source recovery BLOCKED |
| 20261201034246 subscription_activation_20261201 | Not located | Source recovery BLOCKED |

## 4. Candidate SQL artifacts — content inventory, no equivalence assertion
| Branch artifact | Blob SHA | Content summary | Live counterpart | Diff status |
|---|---|---|---|---|
| `supabase/migrations/20261129_add_missing_fk_indexes.sql` | `31ef393a06c12c03f1c2c12209560ae287fb1e4b` | 8 CREATE INDEX IF NOT EXISTS statements on grammar_points, lesson_activities, lesson_progress, units, user_subscriptions, vocabulary, vocabulary_review_state, hsk_levels | 20261129141309 add_missing_fk_indexes | BLOCKED: live SQL unavailable |
| `supabase/migrations/20261129_seed_initial_hsk_levels.sql` | `8a506ae8410b037f33b2c506b7bee6519e3095f4` | Curriculum-version upsert and 9 HSK level rows, unpublished; conflict handling | 20261129141640 seed_initial_hsk_levels | BLOCKED: live SQL unavailable |
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | Comment-only artifact documenting policies applied directly to project; no executable policy SQL | 20261129141712 cms_role_based_content_policies | BLOCKED: live SQL unavailable |

### Observations (artifact-only)
- Index artifact: eight statements; source file fetched and blob SHA recorded. Cannot confirm deployed index definitions/expressions, duplicate indexes, or exact migration content without authoritative Live SQL.
- Seed artifact: code uses ON CONFLICT behavior. Cannot establish actual Live seed rows or whether deployed migration used same descriptions/keys.
- CMS artifact is comment-only. Its presence is **not evidence** of the SQL that created Live policies.

## 5. Git-history search
Queries searched the repository for each of the three missing migration identifiers/names and the three candidate counterpart names. Search results were empty for these exact terms. A recent-commit retrieval showed unrelated app changes and subscription feature code, not recovered migration source. GitHub search is index-based and cannot establish complete history absence.

## 6. Trigger/function provenance
Source recovery for the two Live trigger/function pairs remains OPEN/BLOCKED:
- `private.audit_subscription_change()` and `public.subscription_change_audit`
- `public.guard_vocabulary_publish()` and `public.vocabulary_publish_guard`

No authoritative creating migration was recovered in this milestone. Existing Live catalog findings from prior security milestones are not substitutes for original source SQL.

## 7. Classification
- **PASS:** Live migration ledger metadata re-read and all 15 entries listed.
- **PASS:** Three candidate branch SQL artifacts retrieved; their exact Git blob SHAs recorded.
- **PASS:** GitHub history search attempted for migration names/versions.
- **BLOCKED:** SQL body recovery for three exact missing migration artifacts.
- **BLOCKED:** SQL artifact diff for the three possible filename mappings.
- **OPEN:** Source of two Live trigger/function pairs; catalog-vs-source reconciliation.
- **NOT EXECUTED:** isolated migration replay from authoritative source; staging Supabase validation.
- **HOLD:** release/security gate remains blocked.

## 8. Required evidence to close
1. Export or retrieve authorized original SQL for the three missing Live migrations (e.g. source archive, developer backup, CLI migration files from originating machine, or approved SQL history artifact).
2. Provide original SQL for Live migration versions 20261129141309, 20261129141640 and 20261129141712 to compare against candidate files.
3. Recover source migration(s) that create the two trigger/function pairs.
4. Compute artifact checksums and compare normalized SQL (review normalization only; retain raw bytes/hash).
5. Rebuild schema in disposable isolated database from verified source, then compare catalog and run regression tests.
6. Only after evidence/review, document canonical migration provenance. No Production change is authorized by this report.

**Conclusion:** M31.4.25 is evidence-complete for the sources available to the current tools, but source recovery and SQL diffs are incomplete. Do not claim migrations are equivalent or drift is confirmed. **SECURITY HOLD remains.**
