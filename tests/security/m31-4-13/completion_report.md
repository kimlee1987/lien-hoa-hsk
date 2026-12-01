# M31.4.13 Completion Report

Date: 2026-12-01
Branch: `test/m31-4-4-rls-isolated`
Scope: Least-privilege table GRANT candidate, exact catalog assertions, disposable regression, rollback.

## Final CI
- Workflow: M31.4.13 Least Privilege Grant Regression
- Run: #9
- Run ID: 46677748277
- Result: SUCCESS
- URL: https://github.com/kimlee1987/lien-hoa-hsk/actions/runs/46677748277
- Commit SHA: 770ef47530441282ac2b4adc1159da8004348b46

All steps succeeded:
1. Disposable 18-table PostgreSQL harness setup.
2. Apply grant candidate.
3. Grant catalog assertions.
4. Role matrix privilege assertions.
5. Apply rollback candidate in disposable database only.
6. Verify rollback restores baseline observed grants.

## Scope of test claims
The CI confirms table-level privilege matrix assertions and rollback privilege restoration in disposable PostgreSQL 16. It does NOT validate actual Supabase API/Frontend integration, full policy predicates with real auth identities, deployed staging, or production behavior.

## Live Supabase read-only reconciliation (2026-12-01)
- 18/18 public tables still have RLS enabled.
- FORCE RLS remains 0/18.
- Anon/authenticated table grants remain broad (including TRUNCATE, TRIGGER, REFERENCES).
- Observed policies are unchanged.
- No live privileges/policies/functions/Auth settings changed.

## Result
M31.4.13: **CI PASS / PACKAGE VERIFIED / LIVE REMEDIATION NOT APPLIED**.
Production security gate remains **HOLD**.

## Next milestone — M31.4.14
Application Dependency Audit & Staging Readiness:
1. Enumerate all frontend/server call sites for the 18 tables, including select/insert/update/delete/upsert, RPCs, views, triggers and storage dependencies.
2. Verify each candidate grant against concrete code usage; revise target matrix if a legitimate operation is missing.
3. Add full RLS behavior tests with authenticated identities (owner vs non-owner; Editor/Admin/SuperAdmin; anon Published-only; CMS Draft/Approved/Published boundaries) to disposable harness.
4. Check available staging/branching environment; if Supabase Branching is unavailable, document a separate isolated project strategy instead of using Main.
5. Prepare a deployment runbook, pre-apply snapshots, transaction/rollback plan, post-apply smoke tests, and explicit authorization gate.
6. Do not execute candidate SQL on Main/Production or change Auth settings without explicit, separately scoped authorization.
