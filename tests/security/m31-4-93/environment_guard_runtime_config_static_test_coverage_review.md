# M31.4.93 — Environment Guard & Runtime Config Static Test Coverage Review

- Classification: DOCUMENT-ONLY / STATIC REPOSITORY REVIEW
- Repository: `kimlee1987/lien-hoa-hsk`
- Branch: `test/m31-4-4-rls-isolated`
- Predecessor: M31.4.92
- Security posture: **NO-GO / SECURITY HOLD**
- Production: strictly excluded
- Scope: read-only review of source and test files; no test execution, build, lint, environment access, database operation, migration, Auth/account change, provisioning, deployment, merge, publishing or secrets retrieval.

## 1. Executive result

**PARTIAL PASS — test source and corresponding pure utility implementations were inspected; coverage boundaries and follow-up gaps recorded. Test execution is NOT TESTED.**

The reviewed files are:
- `lib/security/environment-guard.mjs`
- `lib/security/supabase-runtime-config.mjs`
- `tests/security/m31-4-91/environment-guard.test.mjs`
- `tests/security/m31-4-92/supabase-runtime-config.test.mjs`
- `package.json`

The package manifest currently exposes `dev`, `build`, `start`, and `lint`; no dedicated test or type-check script is declared in the inspected manifest. This review does not establish whether external CI invokes the Node test runner.

## 2. Static coverage inventory

| Area | Existing source-level case | Review assessment |
|---|---|---|
| Missing URL / public key | M31.4.91 rejects empty/missing values | Covered in test source |
| URL parsing and host validation | malformed URL, unexpected host, nonstandard port | Covered in test source |
| HTTPS and endpoint shape | remote HTTP, credentials, query, fragment, non-root path | Covered in test source |
| Project ref validation | malformed ref, missing allowlist, ref mismatch | Covered in test source |
| Production exclusion | production environment and known Production ref | Covered in test source; no runtime environment accessed |
| Local endpoint | disabled by default; explicit development opt-in; staging denied | Covered in test source |
| Error data minimization | malformed URL/key values not included in result/error | Covered in test source |
| Runtime config mapping | development/staging, missing values, allowlist mismatch | Covered in M31.4.92 test source |
| Supabase client integration | actual browser/server client construction and failure path | Not covered by these two pure utility suites |
| Next.js build/runtime | build-time environment substitution, server rendering, route execution | Not established |
| CI invocation | workflow actually runs both test files on relevant PRs | Not established in this review |
| Type-check/lint | actual outcomes for current branch | Not tested |

## 3. Positive design observations

- The environment guard is a pure module: caller supplies values; module documentation says it has no process.env, Next.js, Supabase, filesystem or network dependency.
- Production is excluded by the guard and the known Production ref is explicitly blocked.
- Remote managed Supabase endpoints require HTTPS and a strict host/project-ref shape.
- URL credentials, query strings, fragments and non-root paths are rejected.
- Local HTTP is restricted to explicit opt-in and development/test environments.
- Validation returns structured error codes and does not return URL/key values.
- Runtime configuration resolves a single exact project-ref allowlist for the declared app environment before returning client config.

These are source-review observations, not proof that all application call sites use the guard correctly.

## 4. Coverage gaps and review questions

1. **Call-site completeness:** repository-wide call-site review is required to establish that every browser and server Supabase client uses the guarded resolver and no alternate constructor bypasses it.
2. **Environment trust boundary:** confirm `NEXT_PUBLIC_APP_ENV` and `NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF` are set by trusted deployment configuration, not user-controlled request data. This review did not inspect deployment settings.
3. **Build/runtime compatibility:** determine how Next.js handles the public environment variables in client bundles and server execution; source-level utility tests alone do not validate build substitution.
4. **CI wiring:** verify a workflow invokes `node --test` for both suites, fails on non-zero exit, and runs on the intended pull-request events. No workflow execution was triggered.
5. **Negative integration cases:** add isolated tests around client factory wrappers to verify rejected config prevents client construction, without contacting any real Supabase project.
6. **Preview environments:** define whether preview deployments are intentionally unsupported or require their own explicit environment/ref policy. Do not silently treat previews as staging.
7. **Local opt-in:** ensure local endpoint opt-in cannot leak into shared Staging/preview/Production build settings.
8. **Error handling:** verify callers surface safe actionable errors without logging environment values or public keys.
9. **Test naming/claims:** the tests use synthetic identifiers and keys. Their presence is not evidence of synthetic-only status for any live project and must not be used as such.

## 5. Suggested next repository-only work

- Perform a bounded static call-site inventory of `createClient`, `createServerClient`, and imports of `resolveSupabaseClientConfig`.
- Inspect CI workflow definitions (without running workflows) to map triggers and test commands.
- Add a traceability matrix from each production client factory to guard invocation and corresponding test evidence.
- Keep any code change separate until a review identifies a narrow, reversible patch and the applicable authorization boundary.

## 6. Execution and evidence status

| Activity | Status |
|---|---|
| Fetch source/test/manifest files | Repository retrieval completed |
| Static source review | Completed for the five named files |
| Node test execution | NOT TESTED |
| Build / lint / type-check | NOT TESTED |
| CI workflow execution | NOT TESTED |
| Supabase live connectivity | NOT ACCESSED |
| Staging / Production | NOT ACCESSED |
| Database/Auth/data changes | None |

Do not label the test suite PASS based on its source text. A PASS requires authorized execution and retained output tied to the exact commit/runtime.

## 7. Gate decision

**PARTIAL PASS — STATIC REVIEW DOCUMENTED; TEST EXECUTION AND INTEGRATION COVERAGE REMAIN UNVERIFIED.**

Security Gate remains **NO-GO / SECURITY HOLD**. No live security validation occurred. Production ref `kpqvmfmcbhqdkhukknfk` remains strictly excluded; no live project was accessed.
