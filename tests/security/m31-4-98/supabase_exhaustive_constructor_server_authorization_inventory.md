# M31.4.98 — Supabase Constructor Inventory & Server Authorization Boundary Review

**Status:** PARTIAL PASS — complete recursive tree snapshot and selected source call-sites reviewed; constructor inventory is bounded to fetched files and filename-filtered application paths. No runtime tests or live environment checks performed.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed head:** `94f6b460a2398a85f38d4677ec3c046c110470d8`
**Tree:** recursive Git tree at reviewed head, 222 blobs, `truncated=false`.
**Prior milestone:** M31.4.97.

## 1. Scope and method
- Read branch metadata and recursive Git tree for the exact security branch.
- Confirmed branch head and parent commit from GitHub branch metadata.
- Fetched and inspected `package.json`, shared Supabase browser/server factories, CMS pages, selected admin/superadmin pages, guards, auth callback, security helpers, and prior M31.4.96–97 reports.
- Used filename/path inventory to select application source files; this is not a complete semantic scan of every blob's contents. Therefore findings are bounded and any absence claim is explicitly limited to the reviewed snapshot/path set.
- No source code was changed. No tests, builds, live checks, database operations, Auth identity inspection, or environment access occurred.

## 2. Repository and constructor inventory

| Source path | Observed constructor/import | Guard-path finding |
|---|---|---|
| `lib/supabase/client.ts` | `createBrowserClient` from `@supabase/ssr` | Calls `resolveSupabaseClientConfig` before constructor |
| `lib/supabase/server.ts` | `createServerClient` from `@supabase/ssr` | Calls the same resolver before awaiting cookies and constructing client |
| `app/auth/callback/route.ts` | Imports `createClient` from `@/lib/supabase/server` | Indirectly uses guarded server factory |
| `app/admin/content/page.tsx` | Imports browser factory | Uses guarded browser factory; direct table reads/writes |
| `app/admin/courses/page.tsx` | Imports browser factory | Uses guarded browser factory; lesson updates |
| `components/AdminGuard.tsx` | Imports browser factory | Client-side role lookup and UI gating |
| `components/SuperAdminGuard.tsx` | Imports browser factory | Client-side superadmin role lookup and UI gating |
| `app/superadmin/page.tsx` | Imports browser factory | Client-side aggregate table reads |
| `app/superadmin/users/page.tsx` | Imports browser factory | Client-side `user_roles` upsert/delete operations |
| `app/admin/page.tsx`, `app/admin/users/page.tsx`, `app/admin/setup/page.tsx` | No constructor/import match in fetched content | Not constructor sites in these fetched files |
| Other fetched Super Admin pages/sidebar files | No constructor/import match in fetched content, except dashboard/users above | No constructor observed in fetched files |

The reviewed recursive tree contained no root `middleware.ts` path. This statement is limited to the observed tree snapshot; no conclusion is made about other deployment/runtime middleware mechanisms.

## 3. Authorization boundary findings

### 3.1 Client-side checks are not authoritative server authorization
- `AdminGuard` and `SuperAdminGuard` obtain the current user and query `user_roles` from the browser client, then allow or deny rendering.
- These components are useful UI gates but cannot, by themselves, prove authorization for database writes or server-side operations.
- Effective authorization for browser-originated database requests depends on the deployed database grants and RLS policies. Those policies and their live behavior were not inspected or tested in this milestone.

### 3.2 Privileged role management surface
- `app/superadmin/users/page.tsx` contains browser-side upsert and delete operations against `user_roles`.
- The UI contains confirmation and self-revocation checks, but client-side checks are not a security boundary.
- Whether unauthorized callers can perform these operations depends on database policy/grant enforcement, which remains **UNKNOWN / NOT TESTED**.
- Do not infer a vulnerability or safety from the UI code alone. Record as P0 authorization evidence gap pending approved policy review.

### 3.3 CMS publication surface
- `app/admin/content/page.tsx` derives `canPublish` from a browser-side role query and disables the publication checkbox when false.
- The same page writes vocabulary and grammar rows directly from the browser client.
- `app/admin/courses/page.tsx` similarly gates the publish action in UI state and writes lesson updates directly.
- Server/database enforcement must independently restrict role and state transitions. No policy-level conclusion is made here.

## 4. Risk register updates

| ID | Risk / evidence gap | Priority | Status | Safe next action |
|---|---|---:|---|---|
| AUTH-01 | UI role guards are client-side only | P0 | OPEN / backend enforcement unknown | Repository-only mapping of existing policies and grants; no live test |
| AUTH-02 | Browser-side `user_roles` upsert/delete in Super Admin UI | P0 | OPEN / policy not verified | Trace source migrations and policy definitions; do not execute SQL |
| CMS-01 | Publish eligibility derived in client UI | P1 | OPEN / database enforcement unknown | Trace publication-related policies and migrations |
| FACTORY-01 | Shared browser/server factory guard observed | P1 | SOURCE REVIEWED | Complete semantic scan of every tracked JS/TS/TSX/MJS blob before claiming exhaustive coverage |
| ROUTE-01 | No root `middleware.ts` in reviewed tree | P2 | OBSERVATION ONLY | Inspect Next.js route handlers/server actions inventory; do not infer missing authorization solely from file absence |
| CI-01 | M31.4.91/92 Node test wiring gap documented in M31.4.96 | P1 | OPEN | Keep proposed CI change separate pending explicit code-change scope; no workflow changed |

## 5. Evidence limitations
- Tree completeness (`truncated=false`) proves the Git tree listing was not truncated, not that every file's contents were semantically scanned.
- The source excerpts establish client-side behavior in the fetched files, not deployed RLS state.
- No database migration was read as evidence of currently deployed policy state.
- No build, lint, typecheck, unit test, integration test, active security test, or deployment verification was run.
- No user identities, PII, credentials, secrets, Production or Staging environments were accessed.

## 6. Security gate and prohibited actions
**Security Gate remains NO-GO / SECURITY HOLD.**

Production ref `kpqvmfmcbhqdkhukknfk` remains strictly excluded. Staging ref `nacgwurchpnqdjrnmbaj` is not reconfirmed for test authorization; synthetic-only assurance remains unconfirmed. No read-only live checks or test execution are permitted under current scope. No database writes, migrations, Auth/account changes, provisioning, secrets retrieval, remediation/config changes, deployments, merges, publishing, or synthetic writes occurred.

Before any future Staging test, the owner must separately authorize the exact project/ref, synthetic-only assurance method, testcase scope, execution window, operator, reviewer, evidence handling and cleanup/rollback plan. Remediation/config changes require separate approval.

## 7. Milestone result and next step
**PARTIAL PASS — repository tree and selected source call-sites reviewed; client-side authorization boundaries and backend evidence gaps documented. No security acceptance claimed.**

Next milestone: **M31.4.99 — Existing RLS/Grant Source Mapping for `user_roles` and CMS Publication**. Perform repository-only migration/policy source tracing, record migration IDs and source hashes, and keep deployed-state conclusions UNKNOWN unless independently evidenced through an approved process.
