# M31.4.52 — CMS Content Schema, Approval Workflow & Publishing Safety Review

**Status:** PARTIAL PASS — static review completed; authorization/policy enforcement and data schema provenance remain unverified.  
**Gate:** NO-GO / SECURITY HOLD.

## 1. Scope
Repository-only static review on `test/m31-4-4-rls-isolated` at HEAD `c6cc66db88e6858a784444b43f938c92ed0982d7` before this report. Read source for CMS vocabulary/grammar, curriculum lessons, AdminGuard/SuperAdminGuard, learner lesson catalog and role-policy migration artifact. No live Supabase access, tests, data writes, migration, configuration change, deployment, merge, or publish.

## 2. Static findings

### F-52-01 — Approval lifecycle is represented primarily by a boolean (HIGH)
CMS entities use `is_published` with Draft/Published display. The repository UI does not demonstrate distinct `Review` or `Approved` states, approval assignment, reviewer decision, reason, timestamps, or version snapshot. The requested Draft → Review → Approved → Published governance cannot be evidenced from the UI examined.

### F-52-02 — Publish controls are client-side role-derived (HIGH)
Both CMS pages query `user_roles` and derive `canPublish` client-side. AdminGuard also client-side checks role for UI access. This is usability gating only; security depends on server/database RLS or privileged server-side validation. Policy enforcement has not been verified against live database or complete migration provenance.

### F-52-03 — Lesson publish validation is shallow (HIGH)
Course editor requires valid JSON and `focus` array non-empty when the publish action is used. It does not visibly validate the full lesson-content schema, field types/lengths, references, media licensing/availability, required translations, learning objective coverage, content quality, or child-resource publication state.

### F-52-04 — Publish and content edit are combined in one update (HIGH)
The lesson save handler sends title, description, duration, content, and `is_published` in the same direct update. No separate review/approval transition or immutable reviewed revision is evident. A reviewer could not be assured the exact content approved is the content published based on this UI alone.

### F-52-05 — Vocabulary and grammar editor allows state change with content save (HIGH)
Content CMS builds a row containing content fields and `is_published` and performs direct insert/update. Checkbox is disabled when the client role-derived publish permission is false. The reviewed UI lacks a separate approval record and immutable snapshot. Database constraints and RLS must be verified.

### F-52-06 — Role-policy migration is not a complete reproducible policy artifact (HIGH)
`supabase/migrations/20261129_cms_role_based_content_policies.sql` is a note that policies were applied directly and instructs review against live `pg_policies` before reapplying. This repository file is not executable policy definition/evidence. Live policy state is not checked in this milestone.

### F-52-07 — Learner catalog filters published records but joins hierarchy client-side (MEDIUM)
`app/lessons/page.tsx` queries published lessons, units and levels, then builds hierarchy in the browser. This supports visibility filtering in the client, but does not prove server-side row isolation or that a published lesson has a published parent. RLS, foreign-key constraints and publication consistency remain unverified.

### F-52-08 — CMS list query caps and no visible pagination (MEDIUM)
Vocabulary query caps at 2,000 rows, grammar at 1,000; course CMS reads all returned levels, units, lessons without pagination. Scale may silently omit records or degrade performance. Add explicit pagination and total counts.

### F-52-09 — No evidence of revision history or rollback (HIGH)
The reviewed CMS forms update records in place. No revision table, revision ID, diff, restore workflow, publish audit log, or actor/reason fields were visible. This is a static finding limited to reviewed paths; other modules may exist.

### F-52-10 — Role model UI copy and behavior need reconciliation (MEDIUM)
CMS content header states Editor creates/edits Draft and Admin/SuperAdmin approves/publishes. UI sets publish permission to Admin/SuperAdmin but direct CRUD behavior, delete restrictions, and transition policies are not independently confirmed. SuperAdmin-only actions are not distinguished from Admin actions in these pages.

## 3. Positive static observations
- Learner catalog explicitly filters `is_published=true` for lessons, units, and HSK levels.
- Course publish action has a minimal guard requiring non-empty `focus`.
- Admin UI surfaces loading and error states; access guard has loading/denied states.
- JSON parse validation exists for lesson and grammar example payloads.
- Admin/SuperAdmin UI checks roles through `user_roles`; this is not an authorization proof.

## 4. Recommended target state
Use a state machine, enforced server/database-side:
`Draft → Review → Approved → Published`; rejected review returns to Draft with review notes. Keep separate roles for author, reviewer, publisher, and platform superadmin as policy dictates; require separation of duties for high-risk curriculum releases.

Suggested content metadata (subject to schema design):
- `status` enum/state, `revision` or immutable content revision ID
- `created_by`, `updated_by`, `submitted_by`, `reviewed_by`, `approved_by`, `published_by`
- timestamps for each transition; review decision/reason; content checksum
- `reviewed_revision_id` and `published_revision_id` linkage
- audit events append-only; revisions immutable; rollback creates a new revision rather than rewriting history.

Publication gate should validate full schema and curriculum references: parent HSK level/unit state; lesson required sections and content types; focus items; vocabulary/grammar references; translation/pinyin; audio/image/video source and license metadata; accessibility fields; duplicate identifiers; expected skill coverage. Validate in trusted server/database path, not only client UI.

## 5. Priority backlog (documentation only)
| Priority | Item | Required evidence |
|---|---|---|
| P0 | Reconstruct and verify deployed RLS policy source | trusted SQL migration/source + independent policy review; no live Production access |
| P0 | Authorization server-side enforcement and publish transition | policy/RPC/server source review plus scoped test plan |
| P1 | Explicit review/approval state machine and separation of duties | schema, transition matrix, audit fields |
| P1 | Immutable revisions and rollback model | schema/design + test scenarios |
| P1 | Full lesson/vocabulary/grammar validation schema | typed schemas and validator coverage |
| P1 | Parent-child publication consistency | DB constraints/policies and negative test cases |
| P2 | CMS pagination/search/filters and stable sorting | UI design and query plan/test cases |
| P2 | Content quality, accessibility, license/asset metadata | checklist and validator |
| P2 | UI role matrix/copy alignment | role-per-action matrix and UX review |

## 6. Authorization / execution limits
- Production Supabase `kpqvmfmcbhqdkhukknfk` excluded.
- Staging `nacgwurchpnqdjrnmbaj` not accessed.
- No synthetic-data status or live authorization confirmed; no tests, remediation, migrations, CI, build, or deployment performed.
- Approval of current content, publish authorization, and policy correctness are **not** established.
- Security gate remains **NO-GO / SECURITY HOLD**.

## 7. Next safe milestone
**M31.4.53 — Environment-Safe Configuration & Content Publication Guard Design Review**: repository-only review of environment selection, config guardrails, public learner routes, and publishing transition design. No env/config changes, live system checks, or database actions.
