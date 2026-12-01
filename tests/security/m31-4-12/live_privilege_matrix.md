# M31.4.12 — Live privilege matrix (read-only snapshot)

Snapshot: 2026-12-01 (Supabase project `lien-hoa-hsk`).
Scope: catalog metadata, table grants, RLS flags, policy names. No data rows read or changed.

## Baseline observation

- RLS enabled: 18/18 public tables.
- FORCE RLS: 0/18.
- For each of the 18 tables, `anon`, `authenticated`, and `service_role` have the same broad table-level grants: `DELETE, INSERT, REFERENCES, SELECT, TRIGGER, TRUNCATE, UPDATE`.
- This is an excessive privilege baseline. RLS filters row operations, but does not govern TRUNCATE; TRIGGER/REFERENCES are also not needed for ordinary client CRUD. Table-level grant inventory requires a table-by-table least-privilege review.
- `service_role` is privileged and is listed separately as expected backend access; it must not be exposed to client applications.
- Three Hanzi DELETE policies currently include Editor: `radicals delete editors`, `catalog delete editors`, `character map delete editors`. This is policy drift versus the intended Admin/SuperAdmin-only DELETE.

## Table-by-table policy/access classification

All rows below currently share the broad table grants described above. This is an access-policy classification, not approval of those grants.

| Table | RLS | Policy intent / observed policy names | Proposed access class |
|---|---|---|---|
| `curriculum_versions` | ON | CMS Admin/Editor/SuperAdmin; published curricula public | Curriculum/CMS |
| `exam_attempts` | ON | Own rows; own insert/update | User private learning data |
| `grammar_points` | ON | CMS role access; published public | Public learning content/CMS |
| `hanzi_character_catalog` | ON | Readable; Editor/Admin insert/update; Editor DELETE drift | Hanzi content/CMS |
| `hanzi_radicals` | ON | Readable; Editor/Admin insert/update; Editor DELETE drift | Hanzi content/CMS |
| `hanzi_vocabulary_character_map` | ON | Published-related read; Editor/Admin insert/update; Editor DELETE drift | Hanzi mapping/CMS |
| `hanzi_writing_sessions` | ON | Own insert/select | User private learning data |
| `hsk_levels` | ON | CMS role access; published public | Public learning content/CMS |
| `lesson_activities` | ON | CMS role access; published public | Public learning content/CMS |
| `lesson_progress` | ON | Own rows; own insert/update | User private learning data |
| `lessons` | ON | CMS role access; published public | Public learning content/CMS |
| `subscription_events` | ON | Own read; SuperAdmin read | Internal/billing event data |
| `units` | ON | CMS role access; published public | Public learning content/CMS |
| `user_profiles` | ON | Self insert/read/update | Personal data |
| `user_roles` | ON | Self read; SuperAdmin management/read | Authorization/security data |
| `user_subscriptions` | ON | Own read; SuperAdmin insert/read/update | Subscription/private data |
| `vocabulary` | ON | CMS role access; published public | Public learning content/CMS |
| `vocabulary_review_state` | ON | Own rows; own insert/update | User private learning data |

## Grant-remediation approach (not executed)

- Public learning content: determine required anon SELECT exposure, remove anon DML and nonessential table privileges; keep published-only SELECT RLS.
- CMS tables: authenticated client access limited to intended role and CRUD privileges; RLS remains Draft/review/publish authorization.
- User-private data: authenticated CRUD only as required by owning-user policies; revoke anon and unused privileges.
- Subscription/billing/security tables: minimize direct client access; prefer controlled backend/service functions where supported.
- Hanzi tables: public read if intended; authenticated CRUD constrained by role; revoke anon DML and nonessential `TRUNCATE/TRIGGER/REFERENCES`; DELETE Admin/SuperAdmin only.
- Service role: backend-only; never client-side.

## Gate

- Live snapshot: COMPLETE (read-only).
- Least-privilege matrix: DRAFT; policies need dependency/data-flow review before exact GRANT/REVOKE SQL.
- Remediation execution: NOT AUTHORIZED / NOT DONE.
- Production security gate: HOLD.
