# Staging Schema Audit — 2026-12-01

## Scope and safety
- Read-only inspection of Production Supabase project `kpqvmfmcbhqdkhukknfk`.
- No Production writes performed.
- No Production data copied to Staging.
- Staging project `nacgwurchpnqdjrnmbaj` remains empty (0 public tables, 0 Auth users, 0 buckets, 0 objects per owner-run SQL check).

## Verified Production metadata
- PostgreSQL 17.12, Supabase project status ACTIVE_HEALTHY.
- 18 public tables inspected with columns, types, defaults, checks, primary keys and foreign keys.
- Public tables currently include row counts: curriculum_versions 1; hsk_levels 9; units 6; lessons 12; vocabulary 10,960; grammar_points 231; lesson_activities 12; user_profiles 0; user_roles 1; lesson_progress 0; vocabulary_review_state 0; exam_attempts 0; user_subscriptions 0; hanzi_writing_sessions 0; hanzi_radicals 12; hanzi_character_catalog 6; hanzi_vocabulary_character_map 0; subscription_events 0.
- RLS is enabled on all 18 public tables.\n- Effective table privileges query showed anon and authenticated have SELECT/INSERT/UPDATE/DELETE privileges across all 18 tables. RLS currently constrains row access; do not copy this broad privilege pattern into Staging blindly. Add a least-privilege grant matrix after mapping application operations.
- Read-only catalog inspection identified indexes, RLS policies, two private functions and a public vocabulary-publish guard function, plus subscription audit and vocabulary publishing triggers.

## Public table inventory (18)
1. curriculum_versions
2. hsk_levels
3. units
4. lessons
5. vocabulary
6. grammar_points
7. lesson_activities
8. user_profiles
9. user_roles
10. lesson_progress
11. vocabulary_review_state
12. exam_attempts
13. user_subscriptions
14. hanzi_writing_sessions
15. hanzi_radicals
16. hanzi_character_catalog
17. hanzi_vocabulary_character_map
18. subscription_events

## Existing migration gaps
- The repo does not contain a complete schema-from-empty baseline for all current Production tables.
- `20261129_cms_role_based_content_policies.sql` is a comment-only documentation artifact, not executable policy SQL.
- `20261201_subscription_activation_system.sql` depends on existing `user_subscriptions`, `private.is_superadmin()`, and Auth schema.
- `20261201_editor_draft_admin_publish.sql` assumes existing content tables and role structure.
- Seed migrations require a curriculum version code to exist first; seed ordering and required FK relationships need explicit review.
- CMS editor/publisher policies and subscription policies need complete, table-by-table policy export before baseline is approved.

## Security and governance observations
- RLS enabled on all 18 inspected public tables.
- Role system includes admin, editor, teacher, superadmin. Role provisioning must remain privileged; no self-escalation.
- Subscription audit function records old/new subscription row JSON. Before Staging baseline, review data minimization and whether sensitive fields such as provider reference should be excluded.
- Vocabulary publish guard requires review_status approved, source_verified true, and non-empty Hanzi/Pinyin/Vietnamese meaning when changing to published.
- GitHub main branch currently reports no branch protection. Recommend required checks/reviews before production deployment changes; no repository settings changed in this audit.

## Baseline implementation checklist
- [ ] Schema-only DDL: tables, constraints, indexes, sequences, functions, triggers.
- [ ] Export exact policies and grants, including private schema function permissions.
- [ ] Exclude all row data, Auth users, secrets, Storage objects and private content.
- [ ] Review migration ordering and idempotency.
- [ ] Apply only to empty Staging after review.
- [ ] Verify schema parity and security tests.
- [ ] Configure Vercel Preview to Staging only; Production remains on Production project.

## Status
Audit document only. This is not a baseline migration and must not be executed as SQL.
