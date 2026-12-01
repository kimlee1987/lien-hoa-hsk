# M31.4.49 — Curriculum/CMS & Learner Experience Static Review

**Status:** PARTIAL PASS (route/source review; no execution or content mutation)  
**Reviewed baseline:** `e04d2b80abfeeecc53e6855b5025434e99b4614f`  
**Security gate:** NO-GO / SECURITY HOLD

## Scope reviewed

Route inventory confirms learner modules including account, AI tutor, grammar, lessons, levels, listening, mock exams, profile, progress, quiz, reading, roadmap, skills, smart review, speaking, statistics, subscription, vocabulary, and writing.

Admin routes include content CMS, courses/curriculum, users, setup and admin portal. SuperAdmin route layout wraps children in `SuperAdminGuard`.

Static inspection:
- `components/AdminGuard.tsx`
- `components/SuperAdminGuard.tsx`
- `app/admin/content/page.tsx`
- `app/admin/courses/page.tsx`
- `app/superadmin/layout.tsx`

## Findings

| ID | Priority | Finding | Evidence / limitation | Follow-up |
|---|---|---|---|---|
| F-49-01 | P0 gate / architecture | Admin and SuperAdmin guards are client-side role checks using Supabase browser client. These guards are useful for UI gating but are not authoritative security boundaries. | Guards call `auth.getUser()` and query `user_roles`; no server authorization layer inspected for every action. | Verify database RLS policies and server-side authorization independently. Keep publishing and writes blocked unless RLS/server policy verified. |
| F-49-02 | P1 | Content CMS permits editors to access CMS UI; publishing capability is derived from client role list. The content write payload includes publication state. | Static CMS code; DB policies and role assignment source not validated. | Ensure RLS enforces editor draft-only and admin/superadmin publication authority. Test negative cases only in approved synthetic Staging. |
| F-49-03 | P1 | Curriculum editor writes structured JSON; publish validation checks a non-empty `focus` array but does not establish full lesson schema/content quality. | Static code; schema validation and rendered activity coverage not verified. | Define typed schema (e.g. Zod), validate all required lesson fields, activity type contracts, localized explanations, and content-review metadata before approval/publish. |
| F-49-04 | P1 | CMS vocabulary and grammar content CRUD is directly browser-side Supabase CRUD. Security relies on database RLS. | Client writes via Supabase; policy definitions not fully reviewed in this pass. | Audit RLS and mutation permissions for insert/update/delete and publication state; include cross-user and role-denial tests. |
| F-49-05 | P2 | Curriculum editor has JSON textarea rather than structured activity editor, increasing authoring errors and accessibility burden. | UI inspection. | Build validated, guided forms and preview with error path once content model is finalized. |
| F-49-06 | P2 | Route inventory shows breadth of learning modules but route listing alone does not prove modules are complete, responsive, accessible, or data-backed. | No runtime/app walkthrough. | Perform module-by-module static and runtime QA when an authorized runtime is available; record functional acceptance checklist. |
| F-49-07 | P2 | CMS uses list limits (vocabulary 2,000; grammar 1,000) and has client-side search; large curriculum may require pagination. | CMS query code. | Add server-side search, pagination, filtering and loading/empty/error state review. |
| F-49-08 | P2 | Content publish state appears managed from client form; review/approval metadata and immutable history not verified. | Current code and migration evidence limited. | Ensure Draft → Review → Approved → Published states, reviewer identity, timestamps, version, and audit trail are enforced server/database side. |

## Positive observations (limited static evidence)

- Admin and SuperAdmin UI have loading and denied states.
- Role check for SuperAdmin specifically looks for `superadmin`.
- Admin role check accepts admin/editor/superadmin.
- Course editor constrains duration in save logic and requires JSON parse; publish additionally requires nonempty `focus`.
- CMS validates required vocabulary fields and grammar examples array shape.
- UI contains explicit descriptions of draft/publish role behavior.
- Learner route inventory covers major Chinese learning skills.

These are source observations only and do not validate actual RLS, API, usability, or live behavior.

## QA status

- Static source review: PARTIAL PASS.
- Runtime interaction, responsive, accessibility, learner data flows: NOT TESTED.
- Database RLS/role permissions: NOT VERIFIED in this milestone.
- Production content: no inspection or changes.
- Staging: no tests or writes.
- Publishing: none.

## Next

M31.4.50 — Migration Provenance & Authorization Blocker Closure Review. Reconcile repository evidence against historical milestone claims, source mapping, and the approval gates. Continue safe static work while all live security execution remains held.
