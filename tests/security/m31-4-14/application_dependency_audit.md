# M31.4.14 — Application Dependency Audit (Read-only)

Branch reviewed: `test/m31-4-4-rls-isolated`
Reviewed commit: `d592075bfba62caf326b213354f028bf2c30c55e`
Scope: frontend direct Supabase table access via `.from()` and direct CRUD calls in app pages/components. This is static source inspection; it is not a full runtime/integration trace.

## Direct table call-site inventory

| Table | Call-site(s) | Observed direct operations | Dependency notes |
|---|---|---|---|
| vocabulary | admin/content, ai-tutor, mock-exams, quiz, smart-review, vocabulary, writing | SELECT, INSERT, UPDATE, UPSERT (review state), INSERT (writing) | Public learning read; CMS write; quiz/exam reads; review state separate |
| grammar_points | admin/content, grammar | SELECT, INSERT, UPDATE | Public read + CMS |
| hsk_levels | admin/courses, lessons, roadmap | SELECT, UPDATE | CMS edit + learning read |
| units | admin/courses, lessons, roadmap | SELECT, UPDATE | CMS edit + learning read |
| lessons | admin/courses, lesson/[id], lessons | SELECT, UPDATE, UPSERT (lesson progress is separate) | CMS + learner; progress mutation |
| lesson_activities | lesson/[id] | SELECT | Learner activity rendering |
| lesson_progress | lesson/[id], progress | SELECT, UPSERT | Owner-scoped learner progress |
| exam_attempts | mock-exams, quiz | SELECT, INSERT | User-owned exam/quiz records |
| user_profiles | profile | SELECT, UPSERT | Self-owned profile |
| user_roles | admin/content, admin/courses, superadmin/users | SELECT, UPSERT, DELETE | Role lookup and SuperAdmin management |
| user_subscriptions | subscription | SELECT | Subscription read; no direct client mutation observed |
| vocabulary_review_state | smart-review | SELECT, UPSERT | Owner-scoped review state |
| hanzi_radicals | writing | SELECT | Hanzi reference read |
| hanzi_character_catalog | writing | SELECT | Hanzi reference read |
| hanzi_writing_sessions | writing | INSERT | Writing-session save; no SELECT/UPDATE/DELETE direct call observed |
| curriculum_versions | No direct `.from()` call found in reviewed source files | — | Dependency may be via RPC, server code, or unused frontend path; investigate before grant decision |
| hanzi_vocabulary_character_map | No direct `.from()` call found in reviewed source files | — | Writing/character feature may not yet query mapping; investigate |
| subscription_events | No direct `.from()` call found in reviewed source files | — | Appears backend/administrative; investigate server/RPC/triggers |

## Key grant-candidate reconciliation

- The M31.4.13 candidate matrix is **not yet approved**. It gives broad authenticated CRUD to seven learning/CMS tables and all three Hanzi tables. Static call-sites show narrower direct frontend needs in the reviewed pages (notably `lesson_activities` SELECT only, `hanzi_character_catalog` SELECT only, `hanzi_radicals` SELECT only, and `hanzi_writing_sessions` INSERT only).
- Do not shrink grants based only on this static scan: server actions, RPC, triggers, edge functions, views, future CMS pages, and indirect dependencies still require inventory.
- Tables with no direct client call-site are not automatically dead; retain as **unknown dependency** until RPC/server/storage/trigger scan is completed.
- Public tables currently have RLS; direct grant reduction remains a separate candidate operation and must be tested with authenticated and anon identities, including role-based CMS paths and row ownership.

## Findings / status

- Direct source inventory: **PARTIAL PASS** — table call-sites found and categorized.
- RPC/server/view/trigger/storage dependency inventory: **OPEN**.
- Grant matrix reconciliation: **HOLD** pending complete dependency inventory and RLS behavior tests.
- Production/Main: **UNCHANGED**. No SQL writes, grants/revokes, policy changes, migration, deploy, merge, Auth settings, or publishing performed.
