# M31.4.15 Completion Report

**Status:** PARTIAL PASS / SECURITY HOLD
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed snapshot:** `d592075bfba62caf326b213354f028bf2c30c55e`

## Completed
- Reviewed application route tree, server Supabase helper, auth callback, relevant migrations and draft SQL, RLS artifacts, grant candidate and rollback.
- Found only `app/auth/callback/route.ts` as app route handler; no app/api tree, server action files, Edge Function directory, frontend RPC calls, trigger/view declarations, or Storage calls/policies identified in reviewed repository snapshot.
- Reviewed `lib/supabase/server.ts`: uses public URL and anon key with cookie-backed SSR client; no service-role key.
- Auth callback `next` redirect validation accepts single-slash local path and rejects protocol-relative path.
- Documented role-based RLS regression matrix for anon, owner, non-owner, Editor, Admin, SuperAdmin.
- Artifacts committed to test branch.

## Findings
- Repo static indirect-dependency scan: PARTIAL PASS.
- Live Supabase function/trigger/view/Storage catalog reconciliation: OPEN.
- Existing Hanzi policies in migration artifact still permit Editor DELETE on Hanzi reference tables; M31.4.11 candidate proposes Admin-only DELETE. Live policy status must be verified read-only and remediation remains un-applied.
- M31.4.13 broad candidate privileges remain unvalidated against live-only/indirect dependencies.
- Regression matrix is test design only; no behavioral identity tests were executed because no isolated Supabase staging environment exists.

## Safety
- No production/main SQL writes, grants/revokes, policies, migrations, Auth settings, data copy, branch/project creation, deployment, merge, or publication performed.
- No service-role key exposed or used.

## Next milestone: M31.4.16
1. Perform read-only live Supabase catalog inventory for functions (including security-definer), triggers, views, Storage buckets/policies, table grants, and RLS policies.
2. Compare live catalog with repository artifacts and produce discrepancy report.
3. Prepare executable test harness for owner/non-owner/role identities in disposable CI or local Supabase, keeping limitations explicit.
4. Re-evaluate M31.4.13 grant candidate only after discrepancies resolved.
5. Keep Main/Production gate HOLD.
