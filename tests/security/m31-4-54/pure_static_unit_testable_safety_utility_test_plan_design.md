# M31.4.54 — Pure Static/Unit-Testable Safety Utility & Test Plan Design

**Date:** 2026-12-02  
**Branch:** `test/m31-4-4-rls-isolated`  
**Reviewed head:** `57c4546c877d1a85f3592f6ba9bdf8b7b5782425` (M31.4.53)  
**Review type:** Repository static review + design/test plan; no source code modifications.

## Status

**PARTIAL PASS — NO-GO / SECURITY HOLD remains.**

This milestone defines pure-function contracts and deterministic test plans for environment configuration, redirect validation, and publication-state validation. It is a design artifact only; functions and tests are not implemented or executed.

## Source observations

- `lib/supabase/client.ts` and `lib/supabase/server.ts`: require URL and public anon key but only check presence.
- `app/auth/callback/route.ts`: accepts `next` if it begins with `/` and not `//`; redirects through request origin.
- `app/admin/courses/page.tsx`: client updates lesson content and publication boolean; basic JSON and non-empty `focus` validation.
- `app/admin/content/page.tsx`: client CRUD for vocabulary/grammar, sends content and publication state in same mutation.
- `package.json`: no dedicated typecheck/test script.
- `tsconfig.json`: strict mode is configured, but no execution evidence of tsc exists for this milestone.

## Utility design contracts

The proposed utilities should be pure, deterministic, side-effect-free, independent of Next.js, Supabase, cookies, filesystem and network. They should receive all configuration as explicit input. Errors should be safe and avoid echoing keys/tokens.

### U-54-01 — Supabase environment config validator

**Input design:** environment label, Supabase URL, anon/publishable key, environment-specific allowed project refs, local-development mode.

**Output:** discriminated result `{ ok: true, normalizedUrl, projectRef, environment }` or `{ ok: false, code }`; never return/log secret-like values.

**Rules:**
1. Missing URL or key => fail.
2. URL parse failure => fail.
3. Non-HTTPS remote => fail; local URL only under explicit local mode.
4. Reject malformed host/ref; only expected Supabase hostname shape.
5. Project ref must exactly match environment allowlist.
6. Dev/test must reject Production ref.
7. Staging must not accept Production or unknown refs.
8. Production accepts only exact configured Production ref, never inferred from request headers.
9. Key remains public anon/publishable type; do not accept service-role as a client key.
10. Do not log URL credentials, key, token or query string; errors use code only.

**Important:** allowlist IDs must be sourced from controlled deployment config, not hardcoded secrets and not request data. Production remains excluded from this review and testing.

### U-54-02 — Auth callback destination validator

**Input:** raw `next` parameter and known internal route allowlist/prefix policy.

**Output:** safe relative path or fixed fallback `/`.

**Rules:**
- reject missing, empty, absolute URL, protocol-relative path, scheme, control characters, backslash, encoded separator tricks after normalization, and any path escaping the allowlisted internal destinations;
- normalize before validation; avoid double-decode inconsistencies;
- reject fragments/query if not explicitly allowed by route policy, or parse and preserve only approved query fields;
- return only a relative destination; caller constructs same-origin redirect.

### U-54-03 — Publication transition validator

**State model:** Draft, Review, Approved, Published, Rejected (with rejection reason); immutable content revision IDs.

**Pure input:** current state, target state, actor role, actor identity, revision identity, review/publish metadata, validation result, parent publication state.

**Rules:**
- Draft → Review only when required schema/quality checks pass.
- Review → Approved only by authorized reviewer distinct from author, where policy requires separation.
- Review → Rejected requires reason.
- Rejected → Draft requires correction/new revision; rejection history retained.
- Approved → Published only by authorized publisher, exact approved revision, all parents published, validation passes.
- Published content is immutable; editing creates a new Draft revision.
- No direct Draft → Published.
- Unknown state/role/revision => deny.
- These rules are UI-independent and must also be enforced at trusted server/DB policy boundary.

### U-54-04 — Content/parent integrity validator

Pure validator checks required fields, type/length constraints, structured lesson content, reference existence in supplied catalog snapshot, parent-child relationships, parent publication state, stable revision/checksum metadata, and prohibited empty focus/lesson structure. It must not fetch data; caller supplies trusted validation snapshot.

## Unit test plan

### Config validator matrix

| ID | Input/condition | Expected |
|---|---|---|
| C-01 | URL absent | Fail `MISSING_URL` |
| C-02 | Key absent | Fail `MISSING_PUBLIC_KEY` |
| C-03 | URL malformed | Fail `INVALID_URL` |
| C-04 | Remote HTTP | Fail `HTTPS_REQUIRED` |
| C-05 | Unexpected host | Fail `INVALID_HOST` |
| C-06 | Missing/malformed ref | Fail `INVALID_PROJECT_REF` |
| C-07 | Dev + Production ref | Fail `ENV_PROJECT_MISMATCH` |
| C-08 | Test + unknown ref | Fail `ENV_PROJECT_MISMATCH` |
| C-09 | Staging + Production ref | Fail `ENV_PROJECT_MISMATCH` |
| C-10 | Staging + approved Staging ref | Pass |
| C-11 | Production + non-Production ref | Fail |
| C-12 | Production + exact Production ref | Pass only in validator unit test with mocked controlled config; no live access |
| C-13 | URL with username/password | Fail |
| C-14 | URL with query/fragment | Fail or strip only under explicit rule; choose strict rejection |
| C-15 | Local URL + local mode | Pass if local host allowlisted |
| C-16 | Local URL + non-local mode | Fail |
| C-17 | Service-role key marker supplied | Fail client-key classification |
| C-18 | Error serialization | No URL/key/token in output |
| C-19 | Environment input from request | No API accepts request-controlled env |
| C-20 | Project-ref allowlist missing | Fail closed |

### Redirect validator matrix

| ID | `next` | Expected |
|---|---|---|
| R-01 | null/empty | `/` |
| R-02 | `/account` | Accept if allowlisted |
| R-03 | `/lesson/uuid` | Accept only route policy allows |
| R-04 | `https://evil.example` | Reject |
| R-05 | `//evil.example` | Reject |
| R-06 | `/\\evil.example` | Reject |
| R-07 | encoded slash/backslash payload | Reject after normalization |
| R-08 | control chars/newline | Reject |
| R-09 | scheme-like path | Reject |
| R-10 | path traversal | Reject |
| R-11 | unknown route | Reject/fallback |
| R-12 | query injection | Reject or allow only explicit keys |
| R-13 | valid internal path with benign query | Accept per policy |
| R-14 | double-encoding | Reject safely |
| R-15 | validator output | Always relative; never external |

### Publication transition matrix

| ID | Transition / condition | Expected |
|---|---|---|
| P-01 | Draft → Review; author; valid revision | Allow |
| P-02 | Draft → Review; missing schema | Deny |
| P-03 | Draft → Published | Deny |
| P-04 | Review → Approved; reviewer not author | Allow if role and checks valid |
| P-05 | Review → Approved; author self-approval | Deny if separation policy |
| P-06 | Review → Rejected; no reason | Deny |
| P-07 | Review → Rejected; reason | Allow authorized reviewer |
| P-08 | Rejected → Draft; correction revision | Allow author/editor |
| P-09 | Approved → Published; publisher; exact revision | Allow only if parent and validation ready |
| P-10 | Approved → Published; revision mismatch | Deny |
| P-11 | Approved → Published; parent Draft | Deny |
| P-12 | Approved → Published; invalid content | Deny |
| P-13 | Published content update in place | Deny |
| P-14 | Published → Draft via state flip | Deny; create new revision or controlled unpublish event |
| P-15 | unknown role/state | Deny |
| P-16 | no actor identity | Deny |
| P-17 | repeated publish request | Idempotent/deny; no duplicate event |
| P-18 | publish metadata missing | Deny |
| P-19 | state validator result modified by client | Trusted server must recompute; reject client-only proof |
| P-20 | DB policy permits forbidden transition | Integration test must fail; unit tests alone insufficient |

### Content integrity matrix

- required title, lesson type, level/unit references
- valid JSON object; schema version recognized
- lesson focus is non-empty and structurally valid
- each referenced vocabulary/grammar ID exists in supplied snapshot
- unit belongs to intended HSK level
- lesson parent unit is Published for publication
- no duplicate stable IDs within revision
- maximum payload/array/string bounds
- valid revision checksum format and immutable revision linkage
- validation error output contains field paths and safe codes, no sensitive data

## Test architecture proposal

- Pure utility modules with no imports from Next.js or Supabase.
- Vitest or another lightweight test runner selected and pinned by dependency review.
- Tests use synthetic project refs, fake keys and fabricated content; never real account identities, data or tokens.
- Config tests test allowlist logic only; do not instantiate Supabase clients.
- Redirect tests avoid network and route-handler side effects.
- Transition tests test state machine; trusted integration tests later verify actual RLS/server enforcement in separately approved synthetic Staging.
- Add npm scripts: `typecheck`, `test`, `test:unit`; CI gates lint/typecheck/unit/build.
- Deterministic install from lockfile; no unpinned test dependency additions without review.
- Test reports avoid dumping environment values.

## Acceptance criteria for implementation milestone

1. Utility APIs and contracts reviewed and approved.
2. Test matrix implemented and all unit tests passing.
3. No Production ref accepted by dev/test/staging validator.
4. Callback destinations always safe same-origin internal relative routes.
5. Publication state transitions reject invalid, missing, mismatched, or untrusted inputs.
6. Test suite contains no real project keys, user IDs, or curriculum PII.
7. CI runs deterministic typecheck, tests, lint, build.
8. Server/DB enforcement remains separately proven; UI/unit tests are not treated as authorization evidence.
9. No deployment or content publish occurs as a test side effect.

## Scope boundaries

- No Production `kpqvmfmcbhqdkhukknfk` access.
- No Staging `nacgwurchpnqdjrnmbaj` access.
- No secrets, accounts, PII, live schema, or records inspected.
- No code/config/migration/CI changes or test execution in this design-only milestone.
- No deploy, merge, publication, remediation, or active security testing.

## Backlog

**P0:** remove Production default from example env; implement environment validator; verify trusted publication authorization/RLS.

**P1:** redirect allowlist utility; content schema validator; immutable revisions; approval/publisher separation; pure unit tests and CI quality gates.

**P2:** audit UX, rollback/revision compare, error observability (redacted), publication hierarchy consistency and pagination.

## Gate

**NO-GO / SECURITY HOLD.** This document is a design and test plan, not implementation evidence. Continue safe repository-only work. Staging synthetic-only validation requires explicit scoped authorization; Production remains excluded.
