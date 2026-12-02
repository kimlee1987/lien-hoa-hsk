# M31.4.49 — Curriculum/CMS Workflow Static Review

**Status:** PARTIAL PASS — targeted CMS and learner-facing source review completed; permission behavior and RLS remain unverified.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Read-only review of `app/admin/courses/page.tsx`, `components/AdminGuard.tsx`, `app/skills/page.tsx`, `app/grammar/page.tsx`, `app/vocabulary/page.tsx`, `README.md`, and M31.4.46–48. No database access, SQL inspection/execution, active tests, writes, Auth/account changes, provisioning, secrets, deployment, merge, publishing, or Production access.

## 1. Artifacts reviewed
| File | Blob SHA | Observation |
|---|---|---|
| `app/admin/courses/page.tsx` | `f304d69f70bc72a840ecbe52f79e97ccb0005dc6` | CMS lesson editor, role lookup, save/publish/draft actions |
| `components/AdminGuard.tsx` | `44e9d167961540e0ec7fb857e79d7114aaf88c3d` | Client-side CMS route role gate |
| `app/skills/page.tsx` | `8fddf21f6b19533123d7872348d7edaf5b67a8a6` | Four-skill module status disclosures |
| `app/grammar/page.tsx` | `104864bc0330e05858eba3813f5bfe9e74cf9bc7` | Published grammar fetch and sample fallback |
| `app/vocabulary/page.tsx` | `02bee2b7ae45a4b084a5e66437638779af56dda7` | Published vocabulary fetch, filters and learning state |
| `README.md` | `f481e765a6faab3a86df66a95ed3f07088c802d1` | Prototype and module maturity disclosures |

## 2. Findings
### CMS-49-01 — Editor can submit updates preserving an existing published state
**Severity:** HIGH — publication workflow authorization risk; server enforcement not assessed.  
**Evidence:** `app/admin/courses/page.tsx` computes update field `is_published: publish === undefined ? chosen.is_published : publish`. The ordinary Save action calls `save()`; therefore when the selected lesson is already published, an Editor can submit an update that retains `is_published=true`. The UI text says “Editor chỉ lưu Draft; Admin/SuperAdmin được xuất bản”, but the default save path does not force an Editor's update to Draft.  
**Impact:** The UI's stated Editor-only-draft behavior is not consistently enforced by client logic. Whether the database rejects the update is unknown because RLS/policies were not inspected.  
**Recommendation:** For Editor role, force `is_published=false` on every write, or block editing a published row until it is explicitly moved into a review/draft workflow. Enforce role/state transition constraints in database policy or trusted server-side logic; do not rely on client controls. Add role/state regression tests for draft, published, approve, publish and unpublish transitions.  
**Status:** Static issue confirmed in source; exploitability/DB outcome NOT TESTED.

### CMS-49-02 — “Chuyển Draft” action is not role-gated in the UI
**Severity:** MEDIUM/HIGH — state-transition authorization mismatch.  
**Evidence:** The “Chuyển Draft” button is rendered whenever `chosen.is_published` is true and is disabled only while saving; it is not conditioned on `canPublish`. `AdminGuard` admits editor, admin and superadmin. The `save(false)` path sets `is_published=false`.  
**Impact:** An Editor can invoke the unpublish path from the client UI. Database enforcement may reject it, but that is unverified.  
**Recommendation:** Gate the control by role and define who may unpublish; enforce the same rule in RLS/trusted server logic. Preserve an audit trail for publication-state changes.  
**Status:** UI authorization gap confirmed; backend enforcement NOT TESTED.

### CMS-49-03 — Client-side role checks are not a security boundary
**Severity:** HIGH — architectural control requirement.  
**Evidence:** `AdminGuard` fetches `user_roles` in a client component; `CoursesAdmin` independently reads the role to set `canPublish`. The UI gates visibility/disabled state, while CRUD is performed directly through the browser Supabase client.  
**Impact:** A user can bypass client UI controls and submit requests directly. Actual authorization must be enforced by RLS and/or trusted server-side APIs. This review does not establish whether current database policies are correct.  
**Recommendation:** Verify SELECT/UPDATE grants and RLS predicates for `lessons`, role table integrity, allowed state transitions, and column-level restrictions using an approved isolated test environment. No live checks or writes are authorized now.

### CMS-49-04 — Workflow is Draft/Published rather than full review/approval lifecycle
**Severity:** MEDIUM — content governance gap.  
**Evidence:** Lesson type exposes boolean `is_published`; page updates lesson content and publication state directly. No review/approved state or reviewer metadata is visible in this component.  
**Impact:** The requested Draft → Review → Approved → Published governance lifecycle is not demonstrated by this UI. Other workflows/tables may exist but were not inspected.  
**Recommendation:** Design explicit status transitions, reviewer identity, timestamps, revision history and rejection/return-to-draft path. Require independent approval before publish. Keep current content unpublished until approved; no content was changed.

### CMS-49-05 — JSON content validation is shallow
**Severity:** MEDIUM — content integrity risk.  
**Evidence:** Save parses arbitrary JSON; publish only checks that `focus` is a non-empty array. No schema validation for focus item shape, lesson type, examples, vocabulary, grammar, or required learning objectives is visible here.  
**Impact:** Structurally valid but semantically incomplete content can pass this client-side check.  
**Recommendation:** Define a versioned runtime schema and validate on trusted server/database boundary; use per-lesson-type schemas and reviewer checklist. Preserve raw input safely and display field-level validation. No data was modified.

### LEARN-49-06 — Skill maturity is disclosed, but routes may still be prototypes
**Severity:** Informational / roadmap.  
**Evidence:** `app/skills/page.tsx` labels Listening/Speaking/Reading as “Đang phát triển” and Writing as “Prototype”; descriptions state limitations. README describes these modules as starters.  
**Recommendation:** Keep status labels visible on destination pages and avoid implying scoring/content completeness until implemented.

### LEARN-49-07 — Grammar sample fallback is visibly distinguished
**Severity:** Informational / positive control.  
**Evidence:** `app/grammar/page.tsx` initializes sample entries, queries only `is_published=true`, and displays a sample-content notice while fallback is in use. The fetched source in this branch does not show a dedicated load-error message in the excerpt reviewed; verify the full render branch before changing behavior.  
**Recommendation:** Preserve explicit sample labeling and ensure load failure is distinct from an empty published catalog.

### LEARN-49-08 — Vocabulary page uses only published rows and has empty-state/error state
**Severity:** Informational / positive control with limitations.  
**Evidence:** `app/vocabulary/page.tsx` filters `is_published=true`, exposes loading/error state and reads at most 2,000 rows.  
**Recommendation:** Add pagination or search strategy before exceeding the cap; ensure sample content is not silently mixed into the published catalog. Learner progress persistence and data completeness were not tested.

## 3. Priority remediation backlog (not authorized/executed)
| Priority | Item | Required evidence |
|---|---|---|
| P0 | Enforce Editor cannot preserve/publish/unpublish published content without approved workflow | RLS/server policy review + isolated role/state tests |
| P0 | Confirm database-side authorization for all direct browser CRUD | Policy/grant inventory and deny-path evidence |
| P1 | Introduce review/approval lifecycle and immutable audit trail | Approved state model, reviewer metadata, regression matrix |
| P1 | Add schema validation for lesson JSON by lesson type | Versioned schema and valid/invalid test cases |
| P2 | Validate learner-facing status/error disclosures across routes | Route inventory and UX review |
| P2 | Add vocabulary pagination and progress persistence review | Query/pagination design and data tests |

## 4. Limitations
- No RLS SQL/policies or live database were inspected.
- No identities, emails, user metadata or PII were accessed.
- No tests were executed; no authorization bypass was attempted.
- Findings describe client-side source behavior only. Backend enforcement may mitigate some UI gaps but has not been verified.
- No content was edited, approved, published or unpublished.

## 5. Security gate
**NO-GO / SECURITY HOLD.** Intended Staging ref `nacgwurchpnqdjrnmbaj` requires reconfirmation and full scoped authorization before any live test. Synthetic-only assurance remains unconfirmed. Production ref `kpqvmfmcbhqdkhukknfk` is strictly excluded.

## 6. Milestone result
**PARTIAL PASS — TARGETED CMS/LEARNER SOURCE REVIEW RECORDED; PUBLICATION AUTHORIZATION GAPS REQUIRE SERVER/RLS VALIDATION; NO LIVE TEST OR REMEDIATION.**

Next safe milestone: **M31.4.50 — Provenance & Authorization Blocker Closure Review**, then continue with repository-only evidence inventory if still blocked.
