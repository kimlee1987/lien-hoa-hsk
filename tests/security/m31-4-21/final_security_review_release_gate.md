# M31.4.21 — Final Security Review & Release Gate

**Status: RELEASE GATE HOLD — candidate regression PASS, production remediation not applied.**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Review date:** 2026-12-01

## 1. Evidence reviewed

- M31.4.11–13 least-privilege grant candidate and disposable regression (CI run #9 PASS, prior evidence); live broad grants remain unchanged.
- M31.4.14–18 dependency/indirect dependency, read-only live catalog, function and trigger review, discrepancy review.
- M31.4.19 candidate SQL and rollback package.
- M31.4.20 disposable PostgreSQL 16 regression workflow, job logs and final status.

## 2. M31.4.20 regression result

**PASS — GitHub Actions run #4**, run ID `46682232747`, commit `f08c0ad8e21d871b3ea43fb7ed37deef865e1b8f`.

All workflow steps completed successfully:
1. synthetic PostgreSQL schema setup;
2. apply candidate;
3. catalog/search_path/ACL assertions;
4. behavior regression tests;
5. candidate rollback;
6. rollback assertions.

Test coverage includes subscription audit INSERT/UPDATE with actor and allowlisted payload, rejection of publish attempts for unapproved/NULL status, unverified source and missing required text, approved publish INSERT/UPDATE acceptance, trigger shape and function search_path/ACL assertions, and rollback verification. Disposable PostgreSQL 16 is not a full Supabase environment; this PASS does not establish production behavior for JWT/PostgREST/Auth integration.

Run: https://github.com/kimlee1987/lien-hoa-hsk/actions/runs/46682232747

## 3. Live read-only status (rechecked)

- RLS enabled: **18/18 public tables**.
- FORCE RLS: **0/18**.
- Broad API-role privileges identified in prior read-only grant matrix remain present; M31.4.13 least-privilege candidate has not been applied.
- Live triggers still observed:
  - `user_subscriptions.subscription_change_audit`: AFTER INSERT OR UPDATE, calls `private.audit_subscription_change()`.
  - `vocabulary.vocabulary_publish_guard`: BEFORE UPDATE OF `is_published`, calls `public.guard_vocabulary_publish()`.
- `private.audit_subscription_change()`: SECURITY DEFINER, search_path `pg_catalog, public`; candidate hardens to empty search_path and limits event payload fields.
- `private.is_superadmin()`: SECURITY DEFINER, empty search_path (no remediation proposed in this package).
- `public.guard_vocabulary_publish()`: SECURITY INVOKER, search_path unset; live trigger is UPDATE-only. Candidate uses empty search_path, rejects NULL review status, and extends trigger coverage to INSERT publishing.
- Leaked Password Protection remains reported disabled in earlier read-only review.
- Migration/source trace for live trigger/function definitions is still incomplete; discrepancy is not yet classified as confirmed drift.

## 4. Remaining blockers / risk register

| ID | Finding | Required closure |
|---|---|---|
| RG-01 | Broad grants on exposed public tables | Review and approve least-privilege grant candidate; run role/RLS regression in isolated Supabase-compatible staging; reconcile all direct and indirect dependencies before applying |
| RG-02 | RLS not FORCE-enabled on 18/18 tables | Per-table owner/bypass role and application behavior analysis; candidate strategy; staging validation; no blanket FORCE change |
| RG-03 | Candidate function/trigger hardening is not Live | Verify migration/source provenance; review exact SQL; Supabase staging integration regression; authorized change window and rollback plan |
| RG-04 | Vocabulary publish trigger Live is UPDATE-only | Validate INSERT-published bypass in isolated Supabase-compatible staging and approve candidate trigger coverage change |
| RG-05 | Leaked Password Protection reported disabled | Owner/admin review and enablement plan; validate user impact and auth configuration in staging |
| RG-06 | No dedicated Supabase staging environment | Create/authorize an isolated environment with synthetic data and no Production data; cost/organization approval required before provisioning |
| RG-07 | CI is disposable PostgreSQL, not full Supabase | Add tests for JWT claims, PostgREST role mapping, RLS, Auth behavior, and trigger execution under actual API roles |
| RG-08 | Live trigger/function source mapping incomplete | Trace migration history and repository artifacts; document confirmed drift vs. missing source before release |

## 5. Gate decision

**NO-GO for Security Release / production remediation rollout.**

M31.4.20 candidate regression and rollback are verified in disposable PostgreSQL. However, the Live database remains unchanged and has unresolved access-control, configuration, source-provenance, and Supabase-integration validation blockers. No candidate SQL should be applied to Main/Production from this milestone.

## 6. Approved safe next steps

1. Finish migration/source trace and dependency reconciliation.
2. Build a staging-only synthetic test plan (or use an already-authorized isolated Supabase environment); do not provision/bill without cost approval.
3. Validate candidate grant, function, trigger, and RLS changes against actual Supabase Auth/JWT/PostgREST roles and application flows.
4. Re-review rollback, expected audit payload changes, and release runbook.
5. Re-run read-only Production gate checks after any separately authorized rollout.

## 7. Safety / scope confirmation

This review used read-only Live SQL and test-branch artifacts only. No Live SQL write, DDL/DML, grant/revoke, policy, Auth configuration, migration, deployment, merge, or publication was performed. Main/Production remains untouched.
