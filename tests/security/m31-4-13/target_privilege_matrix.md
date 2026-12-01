# M31.4.13 — Table-by-table grant target matrix

Derived from the 2026-12-01 read-only live pg_policies and information_schema.table_privileges snapshots. Candidate is not approved for Production until application call sites and API exposure are dependency-reviewed.

| Table | anon target | authenticated target | Policy/RLS intent |
|---|---|---|---|
| curriculum_versions | SELECT | SELECT, INSERT, UPDATE, DELETE | Published public; CMS roles |
| grammar_points | SELECT | SELECT, INSERT, UPDATE, DELETE | Published public; CMS roles |
| hsk_levels | SELECT | SELECT, INSERT, UPDATE, DELETE | Published public; CMS roles |
| lesson_activities | SELECT | SELECT, INSERT, UPDATE, DELETE | Published public; CMS roles |
| lessons | SELECT | SELECT, INSERT, UPDATE, DELETE | Published public; CMS roles |
| units | SELECT | SELECT, INSERT, UPDATE, DELETE | Published public; CMS roles |
| vocabulary | SELECT | SELECT, INSERT, UPDATE, DELETE | Published public; CMS roles |
| hanzi_character_catalog | SELECT | SELECT, INSERT, UPDATE, DELETE | Read; role-scoped writes; DELETE Admin/SuperAdmin candidate |
| hanzi_radicals | SELECT | SELECT, INSERT, UPDATE, DELETE | Read; role-scoped writes; DELETE Admin/SuperAdmin candidate |
| hanzi_vocabulary_character_map | SELECT | SELECT, INSERT, UPDATE, DELETE | Published-related read; role-scoped writes; DELETE Admin/SuperAdmin candidate |
| exam_attempts | none | SELECT, INSERT, UPDATE | Owner-scoped |
| hanzi_writing_sessions | none | SELECT, INSERT | Owner-scoped |
| lesson_progress | none | SELECT, INSERT, UPDATE | Owner-scoped |
| subscription_events | none | SELECT | Owner/SuperAdmin read policies |
| user_profiles | none | SELECT, INSERT, UPDATE | Self-scoped |
| user_roles | none | SELECT, INSERT, DELETE | Self-read / SuperAdmin manage; no UPDATE policy observed |
| user_subscriptions | none | SELECT, INSERT, UPDATE | Owner read / SuperAdmin writes |
| vocabulary_review_state | none | SELECT, INSERT, UPDATE | Owner-scoped |

## Global target
- Remove anon/authenticated TRUNCATE, TRIGGER, REFERENCES from all 18 tables.
- Remove anon INSERT/UPDATE/DELETE from public content and Hanzi; anon SELECT only.
- Revoke all anon privileges from the eight private/identity tables.
- Authenticated receives only table privileges needed to match observed policy command types. RLS continues to enforce row-level/role-level boundaries.
- service_role is not altered in candidate. Never expose its key to client code.
- Candidate is not a substitute for checking frontend/backend usage, RPC, views, triggers, storage, or dependency grants.
