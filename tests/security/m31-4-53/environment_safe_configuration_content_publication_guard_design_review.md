# M31.4.53 — Environment-Safe Configuration & Content Publication Guard Design Review

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Review ref:** `b6df337c364fc2426b136653d50fa36c4cac6b0d` (M31.4.52 head)  
**Method:** Repository-only static inspection; no live environment access.

## Executive status

**PARTIAL PASS — Security gate remains NO-GO / SECURITY HOLD.**

The Supabase browser/server helpers require both public URL and anon key and throw when absent. However, the committed example environment file targets the known Production project by default. This is a high-risk onboarding/configuration footgun: copying the example can direct local development to Production. The public URL and anon key are not themselves secrets, but environment targeting and data access risk are significant.

No code/config/workflow, database, secret, deployment, or publication changes were made. No runtime validation, build, lint, tests, or live Supabase/Vercel checks were performed.

## Scope and evidence inspected

- `.env.example`
- `README.md`
- `lib/supabase/client.ts`
- `lib/supabase/server.ts`
- `app/auth/callback/route.ts`
- `app/lessons/page.tsx`
- `app/admin/content/page.tsx`
- `app/admin/courses/page.tsx`
- `components/AdminGuard.tsx`
- `components/SuperAdminGuard.tsx`
- `.github/workflows/ci.yml`
- `package.json`

Not found at the reviewed ref: `middleware.ts`. (This is a path lookup result at the reviewed ref, not a statement about other refs.)

## Findings

### F-53-01 — HIGH: Environment example defaults to Production project

`.env.example` contains `NEXT_PUBLIC_SUPABASE_URL=https://kpqvmfmcbhqdkhukknfk.supabase.co`, the known Production project reference. README instructs users to copy it to `.env.local`. Therefore the copy-and-start workflow defaults to Production endpoint unless the operator replaces the URL.

**Risk:** accidental local changes, test activity, content editing or account interaction against Production; cross-environment data exposure and unintended impact. Public anon key is correctly placeholder-only; no service-role key appears in the inspected sample.

**Recommended remediation:** neutral placeholder (non-routable example URL) or explicit safe-development/staging guidance; require project ref confirmation and environment banner; prevent local workflows from using Production by default. Keep Production reference out of onboarding defaults.

### F-53-02 — MEDIUM: Configuration validation is presence-only

Browser and server helpers check that URL/key exist and then pass values to Supabase client. They do not visibly validate URL scheme/host, project-ref consistency, deployment environment, or disallowed Production target.

**Risk:** wrong project/environment can be silently accepted when variables are present.

**Recommended remediation:** shared pure validator; require HTTPS outside local development; validate hostname and project ref; explicit allowlist per deployment environment; fail closed on Production ref in development/test and on mismatched/unknown refs. Keep service-role credentials server-only and never expose through NEXT_PUBLIC variables.

### F-53-03 — MEDIUM: Auth callback redirect guard is partial

`app/auth/callback/route.ts` accepts `next` only when it starts with `/` and does not start with `//`; otherwise it falls back to `/`. Redirect destination is constructed using the request origin. This reduces obvious external redirects, but edge cases involving encoded or unusual path forms are not tested.

**Recommended remediation:** allowlist known internal paths or normalize/parse destination and enforce same-origin; add tests for absolute URLs, protocol-relative paths, encoded slash/backslash, whitespace, empty values and valid internal destinations.

### F-53-04 — HIGH: Publication authorization is UI/client-side and workflow is not immutable

CMS components query `user_roles` from browser client to set UI role state. Lesson edit/save uses browser Supabase update and sends `is_published`; vocabulary/grammar CRUD similarly saves content and publication boolean in the same update/insert payload. Client guards and UI flags are not authoritative. Static review does not establish database policy correctness or an approved review/publish workflow.

**Risk:** unauthorized state transition if backend/RLS policy permits an operation that the UI intends to restrict; author/editor may edit published content without immutable reviewed revision.

**Recommended remediation:** backend/RLS-enforced transition matrix; separate Draft, Review, Approved, Published; immutable revision snapshots; reviewer/publisher identities and timestamps; audit events; publish only a specific approved revision; validation and parent-child publication integrity. UI role flags should only be presentation hints.

### F-53-05 — MEDIUM: Learner publication filtering is row-level, hierarchy consistency not verified

`app/lessons/page.tsx` queries lessons, units and levels with `is_published=true` filters. It then builds client-side hierarchy from these rows. Static code does not prove backend RLS isolation, parent consistency, or that all lesson-detail routes independently enforce publication and authorization.

**Recommended remediation:** server-side/RLS publication checks for every learner read and detail route; enforce parent level/unit published state; test direct-ID access to draft/unpublished lessons, units and levels.

### F-53-06 — LOW/MEDIUM: CI does not include configuration guard tests or typecheck script

The inspected CI workflow runs Node 20, `npm install`, `npm run lint`, `npm run build`. Package scripts have no dedicated typecheck/test commands. Environment validation tests and deployment-environment matrix are not visible in this workflow.

**Recommended remediation:** deterministic lockfile install; dedicated `tsc --noEmit`; unit tests for config validation, callback redirects and publication transitions; secret scanning/dependency audit; build and lint; branch protection/check enforcement.

## Positive observations

- Public browser/server clients use `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY`; no service-role key was present in the reviewed helper/sample.
- Helpers fail when URL/key are missing instead of silently creating an unauthenticated client.
- Callback has a basic same-origin-oriented internal path guard and fallback.
- Learner catalog explicitly filters published lessons, units and levels.
- CMS presents role-checked UI and Draft/Published state; these are not a substitute for backend enforcement.
- README explicitly warns not to commit local env files, credentials, service-role keys or private API keys.

## Environment-safe configuration design

| Environment | Allowed Supabase ref | Public client key | Service role | Publication |
|---|---|---|---|---|
| Local dev | local or dedicated non-Production project | anon/publishable | server-only if ever required; avoid by default | disabled / synthetic fixtures |
| CI | ephemeral/local test DB or dedicated isolated test ref | anon/publishable | secret CI server-side only if necessary | never production publish |
| Staging | explicitly approved Staging ref only | anon/publishable | server-only, scoped, approval-gated | synthetic-only, approval required |
| Production | Production ref only through deployment config | anon/publishable | server-only; least privilege and audited | approved immutable revision only |

Never derive deployment environment from user-controlled request data. Do not log credentials. Public anon key is intended for public client use; security must come from RLS, not key secrecy.

## Proposed fail-closed validator contract (design only)

- Parse Supabase URL with URL parser; reject malformed values and non-HTTPS remote endpoints.
- Require a valid Supabase host/project reference and verify it matches an environment-specific allowlist.
- Development/test reject Production project ref.
- Staging accepts only the exact approved Staging ref; no Production fallback.
- Production requires Production deployment context and exact Production ref; fail if ambiguous.
- Reject service-role/admin secret names with `NEXT_PUBLIC_` prefix through CI scanning.
- Return safe structured validation result; never include key material in error messages.
- Add non-secret environment indicator to admin UI; do not expose raw secrets.

## Test matrix required before implementation is accepted

1. Missing URL/key → startup/client creation fails safely.
2. Malformed URL, wrong host, HTTP remote URL, unknown project ref → rejected.
3. Development with Production ref → rejected.
4. Staging with Production ref or unknown ref → rejected.
5. Staging with exact approved Staging ref → accepted.
6. Production with wrong ref or non-production context → rejected.
7. Service-role/admin key under NEXT_PUBLIC → CI fails.
8. Auth callback: absolute URL, `//host`, encoded slash/backslash, invalid/empty next → safe fallback; valid allowlisted internal route → accepted.
9. Draft and unpublished parent direct-ID access → denied by server/RLS.
10. Editor, reviewer, publisher and admin transitions → backend matrix enforced; published revision immutable.
11. CI: typecheck, unit tests, lint, build, security/dependency checks.
12. Staging validation remains separately authorized; no Production test activity.

## Authorization and evidence limits

- No Production ref `kpqvmfmcbhqdkhukknfk` accessed.
- No Staging project `nacgwurchpnqdjrnmbaj` accessed.
- No secrets, accounts, PII, database policies, live schema or records inspected.
- No SQL, migration, DB writes, config edits, tests, builds, deployment, merge or publishing performed.
- This is static source evidence only; does not prove actual deployed configuration, RLS, environment variables, branch rules or runtime behavior.

## Prioritized backlog

**P0**
1. Remove Production endpoint from example onboarding defaults; add environment-safe setup guidance.
2. Implement shared fail-closed environment validator and project-ref allowlists.
3. Confirm backend/RLS authorization for publication and CMS writes from trusted policy source.

**P1**
4. Harden callback redirect destination using normalized allowlist + unit tests.
5. Implement immutable content revisions and explicit approval/publishing lifecycle.
6. Validate learner detail routes and published-parent consistency at server/RLS layer.
7. Add environment guard + callback + transition test suite.

**P2**
8. CI deterministic install, typecheck, unit tests, lint/build, secret/dependency checks.
9. Environment indicator and safe error messages.
10. Pagination, schema validation, audit trail and revision rollback UX.

## Gate decision

**NO-GO / SECURITY HOLD.** No live validation or authorized implementation was performed. Required follow-up is safe environment config remediation and trusted backend/RLS evidence, then separately approved Staging synthetic-only validation. Production remains excluded.
