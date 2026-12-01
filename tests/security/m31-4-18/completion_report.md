# M31.4.18 Completion Report

**Status:** PARTIAL PASS / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`

## Completed
- Read live definitions of two application trigger functions, trigger definitions, EXECUTE ACL metadata, and policies on `user_subscriptions` and `vocabulary`.
- `audit_subscription_change`: SECURITY DEFINER, owner postgres, search_path pg_catalog/public, EXECUTE ACL postgres-only; captures whole OLD/NEW rows into subscription_events.
- `guard_vocabulary_publish`: SECURITY INVOKER; checks approved status, source verified, and nonempty hanzi/pinyin/meaning when transitioning to published.
- Identified review candidates: empty search_path hardening, subscription audit payload data minimization, NULL review_status edge case, and INSERT-published bypass test.
- GitHub code search returned no matches for three trigger/function names; tool searches default branch only, so source trace is not definitive.

## Not completed
- Full source migration trace via complete branch tree/local repository.
- Isolated Supabase behavior tests.
- Remediation SQL and rollback validation.

## Safety
- Live work consisted of SELECT catalog queries only.
- No SQL DDL/DML, grant/revoke, policy/Auth settings, migration, deploy, merge, or publication.
- Main/Production unchanged.
- Security gate **HOLD**.

## Next milestone
M31.4.19 — create candidate SQL/tests and rollback on test branch/disposable PostgreSQL CI. Include function metadata assertions, publish-guard edge cases, subscription audit data-minimization review, and RLS behavior tests; do not apply to Live.
