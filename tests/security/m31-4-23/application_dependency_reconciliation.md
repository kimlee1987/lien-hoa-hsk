# M31.4.23 — Application Dependency Reconciliation

**Status: PARTIAL — reviewed direct callsites; full dependency closure remains open.**  
**Scope:** Static review of selected application files from test branch; no live data accessed.

## 1. Direct callsite map (reviewed)
| Table / object | Observed application use | Access type | Dependency notes |
|---|---|---|---|
| `user_subscriptions` | `app/subscription/page.tsx` | SELECT own user, latest row | User subscription status page; relies on own-row read policy |
| `user_profiles` | `app/profile/page.tsx` | SELECT, UPSERT own user | Profile read/write; upsert requires insert/update privileges and policies |
| `user_roles` | `app/admin/content/page.tsx`, `app/admin/courses/page.tsx` | SELECT current user's role | UI publish affordance is not authorization; RLS remains enforcement |
| `vocabulary` | `app/vocabulary/page.tsx` | SELECT published | Public content dependency; query filters is_published=true |
| `vocabulary` | `app/admin/content/page.tsx` | SELECT, INSERT, UPDATE | CMS draft/publish controls; candidate policies and trigger gate must be tested |
| `grammar_points` | `app/admin/content/page.tsx` | SELECT, INSERT, UPDATE | CMS draft/publish workflow |
| `hsk_levels` | `app/admin/courses/page.tsx` | SELECT | Curriculum CMS read; policy dependencies |
| `units` | `app/admin/courses/page.tsx` | SELECT | Curriculum CMS read |
| `lessons` | `app/admin/courses/page.tsx` | SELECT, UPDATE | Lesson editor; update and publish flows |
| `subscription_events` | No reviewed frontend direct callsite | No direct call observed | Trigger-generated audit data; read policy/privileged workflow requires separate trace |
| `hanzi_character_catalog`, `hanzi_radicals`, `hanzi_vocabulary_character_map` | Hanzi modules/other paths require broader scan | Not fully reviewed in this milestone | Do not infer unused from limited scan |
| `curriculum_versions` | No direct callsite in selected reviewed pages | No direct call observed | Indirect dependency/static scan coverage incomplete |
| `exam_attempts`, `lesson_progress`, `vocabulary_review_state`, `hanzi_writing_sessions` | Learner feature paths require full scan | Not fully reviewed here | Preserve candidate grant until callsite and indirect dependencies are closed |
| `user_subscriptions` trigger | `subscription_change_audit` | AFTER INSERT/UPDATE | Trigger writes `subscription_events`; function ACL and audit fields are dependency |
| `vocabulary` trigger | `vocabulary_publish_guard` | BEFORE UPDATE of publish flag | INSERT bypass question is candidate; current live trigger definition reviewed previously |

## 2. Application/authorization notes
- UI role checks such as `canPublish` are user experience controls, not security boundaries. Database policy and trigger checks must independently enforce permissions.
- Profile upsert depends on correct INSERT/UPDATE/SELECT policy and conflict target behavior.
- CMS writes include `is_published`; draft/publish separation is database-enforced and requires positive/negative role tests.
- Subscription page is read-only from the reviewed client callsite; audit event creation is database-triggered, not a direct frontend insert.
- Direct frontend scan does not cover server-only, indirect, future, or external integration dependencies.

## 3. Scope limits
- Reviewed selected paths and migration tree; this is not a full repository-wide dependency closure.
- GitHub code-search results were empty and default-branch indexed; branch-specific tree and fetched files were the primary evidence.
- No app execution, staging, or Supabase Auth/PostgREST role tests performed.

## 4. Required closure
1. Full repository scan for all 18 public tables and all SQL/RPC/trigger dependencies.
2. Enumerate Server Components, route handlers, middleware, server actions, and external integrations.
3. Trace each table privilege to a real callsite, role, operation, row ownership predicate, and indirect dependency.
4. Validate privilege reduction candidate against synthetic Supabase integration tests.
5. Update grant matrix only with evidence; do not classify a table unused based on no callsite found in partial scan.

**Release implication:** RG-01/RG-02 remain BLOCKED pending dependency closure and staging regression.
