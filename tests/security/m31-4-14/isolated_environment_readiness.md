# M31.4.14 — Isolated Environment Readiness

## Current Supabase environment observation (read-only)
- Branch listing returned only the default `main` project reference `kpqvmfmcbhqdkhukknfk`.
- No separate preview/branch database was available in the listing at audit time.
- Supabase Branching remains unavailable/unsupported for this project's current setup as previously recorded.
- Disposable PostgreSQL CI is useful for SQL syntax/catalog regression, but it is **not** a Supabase isolated staging environment and does not reproduce Supabase Auth/Data API/JWT/storage/edge-function behavior.

## Safe test-environment options
1. Preferred: separate Supabase project explicitly designated staging, with synthetic test data and separate keys/secrets; never copy production personal data.
2. Alternative: local Supabase stack, if CLI/Docker environment is available; test migrations, RLS, Auth/JWT, Storage, RPC, and Data API locally.
3. Keep current disposable PostgreSQL CI as SQL regression only, clearly labeled as limited harness.

## Pre-authorization gates for any staging setup
- Identify and confirm organization/project ownership and possible billing.
- Confirm staging project is isolated and uses synthetic accounts/data.
- Use independent secrets and redirect URLs; no Production service-role keys in staging or CI.
- Run migration inventory and apply only to staging/local, not Main.
- Test anon Published-only, authenticated owner/non-owner, Editor Draft-only editing, Admin, SuperAdmin; include DELETE, UPDATE WITH CHECK, INSERT, UPSERT, RPC and trigger paths.
- Validate candidate grants, RLS, and rollback from snapshots.
- Document exact test URLs and test account roles.

## No-write boundary
No Supabase branch/project created, no billing action, no migration, no data copy, no SQL writes, and no Main/Production changes in this milestone. A separate staging project creation may incur cost and requires explicit cost/creation authorization.
