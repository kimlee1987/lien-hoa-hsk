# M31.4.13 — Least-Privilege Grant Patch Design (candidate)

Scope: candidate GRANT/REVOKE and rollback package for all 18 live public tables. Test branch only; not applied to Supabase Main/Production.

## Basis
- Live read-only policy catalog confirms public content and Hanzi SELECT policies for anon.
- CMS tables have authenticated INSERT/UPDATE/DELETE policies role-filtered by RLS.
- User/private tables policy commands determine allowed SQL operations, with row predicates still enforced by RLS.
- No public sequences observed in the current inventory.
- service_role grants are untouched.

## Candidate grant groups
1. 7 learning-content/CMS tables: anon SELECT; authenticated SELECT/INSERT/UPDATE/DELETE.
2. 3 Hanzi tables: anon SELECT; authenticated CRUD. RLS policies constrain Editor/Admin/SuperAdmin.
3. Private learning and identity tables: authenticated grants only as needed by observed policy commands.
   - exam_attempts: SELECT/INSERT/UPDATE
   - hanzi_writing_sessions: SELECT/INSERT
   - lesson_progress: SELECT/INSERT/UPDATE
   - subscription_events: SELECT
   - user_profiles: SELECT/INSERT/UPDATE
   - user_roles: SELECT/INSERT/DELETE (no UPDATE policy observed)
   - user_subscriptions: SELECT/INSERT/UPDATE
   - vocabulary_review_state: SELECT/INSERT/UPDATE

Candidate begins by revoking ALL table privileges from anon/authenticated for these 18 tables, then grants the exact target. It does not alter service_role, schema privileges, RLS, policies, functions, sequences, or Auth.

## Important verification gate
This matrix is derived from catalog policy command types and roles, not a complete frontend/backend dependency audit. Before any live apply, verify UI queries, Supabase client operations, triggers/functions, RPCs, views, and any hidden dependency on direct table grants. Check SQL transaction behavior, RLS policy expressions, and service_role backend-only exposure. Apply only after explicit authorization and staged verification.

## Test files
- `grant_candidate.sql`
- `rollback_candidate.sql`
- `grant_assertions.sql`
- `grant_behavior.sql`
- CI workflow `m31-4-13-grant-regression.yml`
