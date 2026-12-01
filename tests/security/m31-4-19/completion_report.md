# M31.4.19 Completion Report

**Status:** PARTIAL PASS — CANDIDATE PACKAGE PREPARED; REGRESSION NOT EXECUTED  
**Branch:** `test/m31-4-4-rls-isolated`

## Candidate files
- `candidate.sql`: empty search_path hardening for both trigger functions; subscription audit JSON field allowlist (plan_code/status/starts_at/ends_at/provider); direct EXECUTE ACL restrictions candidate.
- `rollback.sql`: restores observed M31.4.18 function definitions and guard EXECUTE ACL.
- `assertions.sql`: catalog assertions for empty search_path and audit payload minimization.
- `behavior_matrix.md`: synthetic test scenarios for publish transitions, NULL status, INSERT bypass, audit payload, and role behavior.
- `README.md`: safe execution boundaries and package overview.

## Security observations addressed in candidate
1. `audit_subscription_change` no longer serializes whole OLD/NEW rows in candidate; it uses a limited field allowlist and omits provider_reference and activation_note.
2. SECURITY DEFINER function candidate uses empty search_path and qualified destination table.
3. Publish guard candidate uses empty search_path and `IS DISTINCT FROM 'approved'` to reject NULL review status.
4. Candidate revokes direct EXECUTE privileges from API roles/PUBLIC for trigger functions; rollback restores observed guard ACL. Function ACL does not replace RLS and trigger execution behavior must be tested in disposable Supabase.
5. INSERT with `is_published=true` remains a known open test because existing trigger is UPDATE-only; candidate does not yet modify trigger definition.

## Verification
- Live catalog/schema reads used only to ground candidate field names and function definitions.
- Candidate SQL/rollback/assertions were committed to test branch.
- **No regression execution:** no isolated Supabase staging available and this milestone's package has not yet been wired into a disposable CI PostgreSQL workflow. Syntax/behavior/rollback therefore remain unverified.

## Safety
No Live SQL write, DDL/DML, grants, policy/Auth settings, migration, deploy, merge, or publication. Main/Production unchanged.

## Gate
Security gate remains **HOLD** pending isolated regression and migration/source trace. Next milestone should wire a disposable test workflow and execute candidate/rollback tests, including the publish-on-INSERT edge case.
