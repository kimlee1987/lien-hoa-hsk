# M31.4.17 Completion Report

**Status:** PARTIAL PASS / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`

## Completed
- Read-only catalog reconciliation for application routines, SECURITY DEFINER/search_path metadata, triggers, views/materialized views, Storage buckets and policies.
- Compared live findings with M31.4.15 repository inventory.
- Discrepancy register created; documented two live application triggers absent from prior repository scan.
- Flagged SECURITY DEFINER audit function configured with search_path `pg_catalog, public` for review; no remediation applied.
- Confirmed `private.is_superadmin()` uses empty search_path.
- No application views, Storage buckets or Storage policies observed in queried catalogs.

## Open
- Locate source/migration for `subscription_change_audit` and `vocabulary_publish_guard`.
- Inspect application function bodies, EXECUTE ACLs, trigger behavior, and compare migration history with live definitions.
- Complete grant/policy matrix reconciliation and role-based tests in isolated environment.

## Safety
- Only catalog SELECT queries executed.
- No Main/Production SQL writes, DDL/DML, grants, policies, Auth settings, migrations, deploy, merge, branch provisioning, or publish.
- Gate: **HOLD**.

## Next milestone
M31.4.18 — trace the live trigger/function definitions to repository migration sources, build a candidate remediation package and regression assertions on the test branch only.
