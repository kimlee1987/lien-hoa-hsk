# M31.4.97 — Supabase Constructor Inventory & Guard-Path Static Review

**Status:** PARTIAL PASS — branch tree and selected source files inspected; static guard-path findings recorded. No tests or live environment checks performed.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed head before this report:** `08de1ff6ac440c9b4c8243352b9f2f8d9073e7c8`
**Tree:** `0e94c1ab2215a704dd291c397a7f536c81c99d47`, recursive response `truncated=false`, 221 blobs.

## 1. Scope and method
Read the recursive Git tree for the exact security branch, then fetched source files individually by that branch ref. Reviewed the browser/server Supabase factories, auth callback route, admin/superadmin guards, CMS and administrative pages. This is a source inspection only; no code execution, database access, Auth identity inspection, or external environment access.

## 2. Constructor inventory
| Path | Observed constructor/import | Guard-path assessment |
|---|---|---|
| `lib/supabase/client.ts` | `createBrowserClient` from `@supabase/ssr` | Direct call to `resolveSupabaseClientConfig` before client creation |
| `lib/supabase/server.ts` | `createServerClient` from `@supabase/ssr` | Direct call to `resolveSupabaseClientConfig` before client creation |
| `app/auth/callback/route.ts` | Imports `createClient` from server factory | Indirectly uses guarded server factory |
| `components/AdminGuard.tsx` | Imports browser `createClient` | Indirectly uses guarded browser factory |
| `components/SuperAdminGuard.tsx` | Imports browser `createClient` | Indirectly uses guarded browser factory |
| `app/admin/content/page.tsx` | Imports browser `createClient` | Indirectly uses guarded browser factory |
| `app/admin/courses/page.tsx` | Imports browser `createClient` | Indirectly uses guarded browser factory |
| `app/superadmin/users/page.tsx` | Imports browser `createClient` | Indirectly uses guarded browser factory |
| `app/admin/users/page.tsx` | No direct Supabase import observed in fetched file | Not a constructor site in inspected content |
| `app/admin/setup/page.tsx` | No Supabase client constructor observed; contains displayed SQL onboarding instructions | Not a constructor site in inspected content |
| `app/superadmin/layout.tsx` | No direct Supabase import observed | Not a constructor site in inspected content |
| `app/superadmin/curriculum/page.tsx` | No direct Supabase import observed | Not a constructor site in inspected content |
| `app/superadmin/security/page.tsx` | No direct Supabase import observed | Not a constructor site in inspected content |
| `app/superadmin/settings/page.tsx` | No direct Supabase import observed | Not a constructor site in inspected content |
| `app/superadmin/audit/page.tsx` | No direct Supabase import observed | Not a constructor site in inspected content |
| `app/superadmin/exams/page.tsx` | No direct Supabase import observed | Not a constructor site in inspected content |

The two shared factories are the only direct `@supabase/ssr` constructors found among the fetched source files. This is not yet a mathematically complete repository-wide proof: generated files, dynamic imports, aliases, dependency wrappers, and files outside the inspected set require further source-wide verification.

## 3. Security observations and limits
- Browser and server factory files both resolve/validate runtime config before calling the corresponding SSR constructor.
- The auth callback imports the shared server factory rather than constructing a client locally.
- The reviewed AdminGuard and SuperAdminGuard use the shared browser factory, then query `user_roles`. These are client-side portal guards; they do not replace database RLS or trusted server-side authorization.
- CMS and superadmin user-management screens use the shared browser factory. The user-management screen contains role upsert/delete operations; whether these are safely constrained depends on backend RLS/policies and must not be inferred from the UI.
- The setup page presents privileged SQL instructions. No SQL was executed or copied to an environment.
- No service-role key or secret was retrieved.

## 4. Evidence and follow-up
| Evidence | Value |
|---|---|
| Browser factory blob | `ea67ddcafdf0d28c95ca4c0e06e4148fbd50a024` |
| Server factory blob | `41b5ef84b04d73673c8503d2e48cfcdb8eb40da5` |
| Auth callback blob | `4da3ebae70fc4f867436310b6981173bbddb2654` |
| AdminGuard blob | `44e9d167961540e0ec7fb857e79d7114aaf88c3d` |
| SuperAdminGuard blob | `0bd68f4fcc64a713f91eff144db257fc76f566ba` |
| Admin content page blob | `ef5918ec00d51923b4ae947c4cd440d898fd5a85` |
| Admin courses page blob | `f304d69f70bc72a840ecbe52f79e97ccb0005dc6` |
| Superadmin users page blob | `4cf5689a186bc3712dd73b48894077f05dbde1cf` |

Next safe repository-only steps:
1. Perform exhaustive text search/AST inventory on the exact branch for `createClient`, `createBrowserClient`, `createServerClient`, `createClientComponentClient`, `createRouteHandlerClient`, `@supabase/supabase-js`, and dynamic imports.
2. Review every server action and route handler for authorization independent of client guards.
3. Compare CI workflow path filters and actual test invocation; do not trigger workflows as part of this review.
4. Inspect migration source files only as repository artifacts; do not apply them.

## 5. Gate
**NO-GO / SECURITY HOLD.** This milestone is a static source inventory, not proof of runtime guard coverage, RLS enforcement, role isolation, or test success. Production project ref `kpqvmfmcbhqdkhukknfk` remains excluded. Staging ref `nacgwurchpnqdjrnmbaj` was not accessed. No writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployment, merge, publishing, active security tests, or synthetic writes occurred.
