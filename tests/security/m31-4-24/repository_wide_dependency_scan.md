# M31.4.24 — Repository-wide Static Dependency Scan & Migration Artifact Verification

**Status: PARTIAL PASS / SECURITY HOLD**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Evidence commit scanned:** `d42ffcbe07c79c7b3d45268d49cf3e2d6d41eac3`  
**Date:** 2026-12-01  
**Scope:** Git tree inventory, targeted source-file retrieval, static callsite scan, migration filename inventory and cross-check against M31.4.23 Live migration-history snapshot. No Live writes or app execution.

## 1. Repository inventory / scan method
- Git tree API: 201 entries, recursive result not truncated.
- Reviewed 71 source/document/migration files from the tree inventory; focused source retrieval covered learning, learner progress, lesson runner, quiz/mock exam, smart review, writing/Hanzi, curriculum routes, CMS and SuperAdmin routes, auth callback, profile/subscription, shared components and Supabase clients.
- Static patterns: Supabase `.from()`, `.rpc()`, `.storage`, Auth methods, SQL schema/policy/trigger references.
- GitHub code-search was not considered authoritative for test-branch content because index scope is default branch. Branch tree and fetched file contents are the primary evidence.
- Not a local checkout/full parser execution; no runtime test or build.

## 2. Direct callsite findings

| Table/object | Observed source callsites | Operations / evidence |
|---|---|---|
| `vocabulary` | `app/vocabulary/page.tsx`, `app/quiz/page.tsx`, `app/mock-exams/page.tsx`, `app/writing/page.tsx`, `app/smart-review/page.tsx`, `app/admin/content/page.tsx`, `app/ai-tutor/page.tsx` | SELECT published learner content; CMS SELECT/INSERT/UPDATE; review reads/writes separate state |
| `grammar_points` | `app/admin/content/page.tsx`; learner grammar page | CMS SELECT/INSERT/UPDATE; learner read path |
| `hsk_levels` | `app/admin/courses/page.tsx`, `app/lessons/page.tsx`, `app/roadmap/page.tsx` | SELECT |
| `units` | `app/admin/courses/page.tsx`, `app/lessons/page.tsx`, `app/roadmap/page.tsx` | SELECT |
| `lessons` | `app/admin/courses/page.tsx`, `app/lessons/page.tsx`, `app/lesson/[id]/page.tsx` | SELECT, UPDATE CMS; learner SELECT |
| `lesson_activities` | `app/lesson/[id]/page.tsx` | SELECT activity content |
| `lesson_progress` | `app/progress/page.tsx`, `app/lesson/[id]/page.tsx` | SELECT/INSERT/UPDATE learner progress; ownership required |
| `exam_attempts` | `app/quiz/page.tsx`, `app/mock-exams/page.tsx` | INSERT results for signed-in user |
| `vocabulary_review_state` | `app/smart-review/page.tsx` | SELECT and state writes; user ownership |
| `hanzi_radicals` | `app/writing/page.tsx` | SELECT reference data |
| `hanzi_character_catalog` | `app/writing/page.tsx` | SELECT character data |
| `hanzi_writing_sessions` | `app/writing/page.tsx` | SELECT/INSERT/UPDATE practice session history; user ownership |
| `user_profiles` | `app/profile/page.tsx` | SELECT + UPSERT self |
| `user_roles` | CMS pages, `app/superadmin/users/page.tsx` | SELECT role; SuperAdmin UI role management also writes |
| `user_subscriptions` | `app/subscription/page.tsx` | SELECT own subscription |
| `subscription_events` | Trigger function, not direct frontend callsite in reviewed files | Trigger-mediated INSERT; private audit details |
| `curriculum_versions` | No direct callsite found in reviewed scan | Not proven unused; migration/policy dependency unresolved |
| `hanzi_vocabulary_character_map` | No direct callsite found in reviewed scan | Not proven unused; possible data/feature dependency |

## 3. Non-table / indirect dependency observations
- Auth: `auth.getUser()` used in profile, subscription, lesson, progress, smart review, quiz/mock exam, writing, CMS, and SuperAdmin pages.
- `private.is_superadmin()` appears as policy dependency from prior live policy review.
- `private.audit_subscription_change()` writes `public.subscription_events`; trigger fires on `user_subscriptions` INSERT/UPDATE.
- `public.guard_vocabulary_publish()` is attached to `vocabulary`; live trigger scope is UPDATE OF `is_published`, not INSERT. Candidate insertion bypass requires isolated regression and source trace.
- `app/auth/callback/route.ts` remains the reviewed route-handler auth callback; no additional route handlers or server actions were identified in earlier scan. Confirm this against complete branch tree before declaring absence.
- No reviewed frontend `.rpc()` or Storage client calls were observed in the fetched direct-callsite set.
- UI role flags are not enforcement; RLS, grants, and trigger behavior must be tested independently.

## 4. Dependency confidence matrix (18 public tables)
| Table | Static direct dependency status | Next evidence needed |
|---|---|---|
| `curriculum_versions` | No direct call found; OPEN | SQL/seed, indirect policy, future CMS workflow trace |
| `exam_attempts` | Confirmed direct | Role/ownership INSERT and SELECT policy behavior |
| `hanzi_character_catalog` | Confirmed direct | Catalog read policy and CRUD role regression |
| `hanzi_radicals` | Confirmed direct | Read grants and policy |
| `hanzi_vocabulary_character_map` | No direct call found; OPEN | Full feature/tree and SQL dependency trace |
| `hanzi_writing_sessions` | Confirmed direct | Owner SELECT/INSERT/UPDATE tests |
| `grammar_points` | Confirmed direct | Published-read and CMS role tests |
| `hsk_levels` | Confirmed direct | Public published read + CMS role tests |
| `lesson_activities` | Confirmed direct | Published-read/CMS policies |
| `lesson_progress` | Confirmed direct | User ownership and reassignment negative tests |
| `lessons` | Confirmed direct | Published read, editor draft, admin publish |
| `subscription_events` | Indirect trigger dependency | Trigger actor, payload minimization, ACL and access tests |
| `units` | Confirmed direct | Published read and CMS role tests |
| `user_profiles` | Confirmed direct | Self ownership, UPSERT conflict path |
| `user_roles` | Confirmed direct | Admin/SuperAdmin boundaries and self-lockout safeguards |
| `user_subscriptions` | Confirmed direct + trigger | Self read, privileged writes, audit event trigger tests |
| `vocabulary` | Confirmed direct | Published read, Draft workflow, publish INSERT/UPDATE gate |
| `vocabulary_review_state` | Confirmed direct | Owner-only read/write and upsert tests |

## 5. Migration artifact verification
- Repository branch migration directory inventory: **13 SQL files**.
- Supabase Live migration history snapshot from M31.4.23: **15 entries**.
- Exact filename mismatch persists for Live entries:
  - `20261129140815_initial_lien_hoa_hsk_schema`
  - `20261201021834_vocabulary_review_workflow`
  - `20261201034246_subscription_activation_20261201`
- Possible filename/version correspondences from M31.4.23 remain unverified by SQL content diff:
  - `20261129_add_missing_fk_indexes.sql` ↔ `20261129141309_add_missing_fk_indexes`
  - `20261129_seed_initial_hsk_levels.sql` ↔ `20261129141640_seed_initial_hsk_levels`
  - `20261129_cms_role_based_content_policies.sql` ↔ `20261129141712_cms_role_based_content_policies`
- Migration files describing direct edits or review-only candidates are not assumed to have been applied. In particular, editor draft/publish and RLS lockdown/consolidation artifacts require Live catalog and authorized history verification.
- Trigger/function source provenance remains open (M31.4.23).

## 6. Candidate dependency matrix decision
Do **not** reduce the M31.4.13 grant candidate based on this scan. 16/18 tables have direct/indirect dependencies identified in this scan; two direct callsites were not found, but absence is not proof of unused. Table privileges must be tied to callsite, role, operation, ownership predicate, and indirect dependency. Full role matrix regression remains a prerequisite.

## 7. Limitations
- Static scan is targeted retrieval of files identified by complete Git tree, not execution or local AST/parser scan.
- Some source files are large/minified single-line JSX, so callsite detection used text pattern extraction.
- GitHub code search default-branch indexing was excluded as definitive test-branch evidence.
- No application build, TypeScript check, Supabase Auth/JWT/PostgREST test, staging, migration replay, or production change.
- This milestone verifies inventory and identifies dependency evidence; it does not prove runtime access succeeds or policy behavior.

## 8. Gate
- Static callsite inventory: **PARTIAL PASS**
- 18-table direct/indirect dependency map: **PARTIAL PASS**
- Migration filename/history reconciliation: **PARTIAL; unresolved**
- Trigger/function source trace: **BLOCKED**
- Supabase staging integration: **NOT EXECUTED**
- Production remediation: **NOT AUTHORIZED / NOT APPLIED**
- Release Gate: **HOLD**

## 9. Next milestone
M31.4.25 — **Source Migration Recovery & SQL Artifact Diff**. Retrieve the authoritative SQL for missing Live migration history entries (only through authorized repository/history export), compare potential mappings byte/content-level, document canonical source and checksums, and leave unresolved entries explicitly open if source cannot be obtained. No guessed SQL and no Production replay.
