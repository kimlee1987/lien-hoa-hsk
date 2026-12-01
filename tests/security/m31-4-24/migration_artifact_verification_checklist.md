# M31.4.24 — Migration Artifact Verification Checklist

Status: **PARTIAL / OPEN**. This checklist records exact evidence required to close migration source gaps; it does not assert equivalence.

## Live entries with no exact branch artifact name
- [ ] `20261129140815_initial_lien_hoa_hsk_schema`
- [ ] `20261201021834_vocabulary_review_workflow`
- [ ] `20261201034246_subscription_activation_20261201`

## Candidate mappings — require SQL content comparison
- [ ] `20261129_add_missing_fk_indexes.sql` vs `20261129141309_add_missing_fk_indexes`
- [ ] `20261129_seed_initial_hsk_levels.sql` vs `20261129141640_seed_initial_hsk_levels`
- [ ] `20261129_cms_role_based_content_policies.sql` vs `20261129141712_cms_role_based_content_policies`

## Trigger/function source
- [ ] Locate exact SQL creating `private.audit_subscription_change()` and `subscription_change_audit`
- [ ] Locate exact SQL creating `public.guard_vocabulary_publish()` and `vocabulary_publish_guard`
- [ ] Confirm function bodies, owner, security mode, search_path, EXECUTE ACL, trigger events, and dependencies against read-only Live catalog snapshot
- [ ] Verify source artifact/commit checksum and provenance; direct changes must have approval/source evidence

## Closure rules
- Never reconstruct SQL by guessing from current catalog state.
- Do not mark a candidate migration equivalent based on filename similarity.
- Do not replay Live migration history.
- No Live mutation or Production remediation authorized by this milestone.
