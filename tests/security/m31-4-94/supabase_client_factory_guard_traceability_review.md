# M31.4.94 — Supabase Client Factory Guard Traceability Review

**Status:** PARTIAL PASS — both canonical client factories visibly call the shared fail-closed config resolver before constructing Supabase clients; repository-wide call-site closure and runtime behavior remain unverified.
**Branch:** test/m31-4-4-rls-isolated
**Scope:** Read-only source review and documentation commit. No tests executed, no live environment access, no database/Auth changes, no provisioning, secrets retrieval, deployment, merge, publishing, or Production access.

## 1. Repository state reviewed
- Repository: kimlee1987/lien-hoa-hsk
- Security branch exists: test/m31-4-4-rls-isolated
- Latest commit observed at review start: 1aa7709d2fd42adadff6d2e50ce2f3254825dbad (grammar fallback documentation).
- Comparison against main: diverged, 202 commits ahead and 13 behind at review time. Do not merge/rebase/cherry-pick based on this inventory alone.
- package.json on both main and the security branch has scripts dev, build, start, lint; no dedicated test or typecheck script is declared there.

## 2. Source artifacts and immutable blob identities
| Artifact | Blob SHA | Review result |
|---|---|---|
| lib/supabase/client.ts | ea67ddcafdf0d28c95ca4c0e06e4148fbd50a024 | Browser factory imports and invokes shared resolver before createBrowserClient |
| lib/supabase/server.ts | 41b5ef84b04d73673c8503d2e48cfcdb8eb40da5 | Server factory imports and invokes shared resolver before awaiting cookies and createServerClient |
| lib/security/supabase-runtime-config.mjs | d3148124fb9bff8deebf2f75dc6a3c9512d59994 | Rejects unknown environment; validates exact configured ref; throws code-only errors before returning URL/key |
| lib/security/environment-guard.mjs | 6511e4b831c6502496d35cd7369e9b2d2fd9e922 | Pure fail-closed validator; excludes production; checks allowlist, host, HTTPS, URL components and reserved Production ref |
| tests/security/m31-4-91/environment-guard.test.mjs | 219656a22f07a3d770f2884fda5abd9a216fc0f2 | Source contains allowlist, Production exclusion, URL rejection and non-disclosure cases |
| tests/security/m31-4-92/supabase-runtime-config.test.mjs | 64034249dc8017d5ac3f2a0bfc9bb662f6962e67 | Source contains environment, ref mismatch, local endpoint and error non-disclosure cases |

Blob SHA identifies the fetched Git object, not a deployed artifact or runtime result.

## 3. Factory-to-guard traceability
### Browser path
createClient() in lib/supabase/client.ts
→ resolveSupabaseClientConfig(process.env allowlisted NEXT_PUBLIC_* values)
→ validateSupabaseEnvironment(...)
→ on invalid result, throw a generic code-only Error
→ only on valid result, call createBrowserClient(url, publicKey).

### Server path
createClient() in lib/supabase/server.ts
→ resolveSupabaseClientConfig(process.env allowlisted NEXT_PUBLIC_* values)
→ validateSupabaseEnvironment(...)
→ on invalid result, throw a generic code-only Error
→ only on valid result, await cookies()
→ call createServerClient(url, publicKey, cookies adapter).

### Shared validation behavior observed
- Runtime resolver accepts only development, test, staging, or production labels, then delegates validation. The underlying validator explicitly rejects Production.
- A single configured project ref is placed in the allowlist for the selected environment.
- Local endpoint is allowed only when explicitly enabled, in development/test, with the literal local allowlist entry.
- Validator rejects malformed/credential-bearing/query/fragment/path URLs, unexpected hosts, insecure managed endpoints, nonstandard managed ports, invalid refs and mismatched/blocked refs.
- Validation result does not return the URL or public key; resolver errors contain only the error code.
- The known Production ref kpqvmfmcbhqdkhukknfk is blocked in the reviewed validator.

## 4. Coverage map and limits
| Control | Source evidence | Status |
|---|---|---|
| Browser factory calls resolver before client construction | Direct source review | PASS — source only |
| Server factory calls resolver before cookie/client construction | Direct source review | PASS — source only |
| Both factories use same resolver | Direct source review | PASS — source only |
| Resolver delegates to pure environment guard | Direct source review | PASS — source only |
| Production ref excluded in validator | Source + test case present | PASS — source only |
| Unit test execution | Not run in this review | NOT TESTED |
| All application imports use only canonical factories | Full repository call-site inventory not obtained | UNKNOWN |
| No alternate direct Supabase client construction paths | Full repository call-site inventory not obtained | UNKNOWN |
| Next.js build-time env substitution and runtime behavior | No build/runtime run | NOT TESTED |
| CI executes M31.4.91/92 tests | Workflow linkage not proven here | UNKNOWN |
| Browser/server failure behavior under actual app routes | No runtime integration test | NOT TESTED |

## 5. Residual risks / follow-up inventory
1. Obtain a complete repository tree or code-search result for imports and direct calls to createBrowserClient, createServerClient, createClient, and other Supabase client constructors. Confirm every app entry point routes through the canonical guarded factories.
2. Inspect middleware, route handlers, server actions, admin utilities, scripts, and test helpers for alternate construction paths.
3. Confirm CI workflow invokes the Node test files and records their exit status.
4. Add isolated unit tests with mocked Supabase constructors to prove invalid configuration prevents constructor invocation; do not connect to any live project.
5. Add a safe local/dev build test only when a clean repository runtime is available and no credentials or external side effects are required.
6. Review .env.example separately; do not change environment defaults in this milestone.

## 6. Security and authorization boundary
- Production project ref kpqvmfmcbhqdkhukknfk remains strictly excluded.
- Staging ref nacgwurchpnqdjrnmbaj was not accessed or reconfirmed.
- Synthetic-only assurance remains unconfirmed; no identities or PII were inspected.
- No live read-only checks, active security tests, synthetic writes, migrations, Auth/account changes, remediation, configuration changes, or deployment were performed.
- Owner authorization remains pending.

## 7. Milestone decision
**PARTIAL PASS — CANONICAL BROWSER AND SERVER FACTORIES ARE SOURCE-TRACED TO THE SHARED FAIL-CLOSED GUARD. REPOSITORY-WIDE FACTORY CLOSURE, CI EXECUTION, AND RUNTIME INTEGRATION REMAIN UNKNOWN/NOT TESTED.**

Security Gate remains **NO-GO / SECURITY HOLD**. This is a static source review, not security test acceptance.
