# M31.4.20 Completion Report

**Status:** PACKAGE PASS; CI RUN NOT YET OBSERVED  
**Scope:** Disposable PostgreSQL CI wiring for M31.4.19 candidate only.

## Added
- `tests/security/m31-4-20/setup.sql`: isolated synthetic schema with auth.uid(), trigger functions, triggers, subscription/vocabulary tables, no real user data.
- `assertions.sql`: catalog/search_path/ACL and INSERT+UPDATE trigger assertions.
- `behavior.sql`: subscription audit INSERT/UPDATE event assertions and publish guard tests (unapproved, NULL review status, unverified, blank text, approved insert, approved update).
- `rollback_assertions.sql`: confirms update-only trigger and observed guard EXECUTE ACL restored.
- Workflow `.github/workflows/m31-4-20-trigger-function-regression.yml`: disposable Postgres 16 service, setup → candidate → assertions → behavior → rollback → rollback assertions.

## Candidate refinement
The isolated test package now extends the candidate vocabulary trigger to BEFORE INSERT OR UPDATE OF is_published, closing the INSERT-published bypass found in M31.4.19 test planning. This change is test-branch-only and not Live. Existing rollback returns the observed update-only trigger shape.

## Status limitations
- Workflow files and SQL committed, but CI execution is not yet confirmed in this report.
- PostgreSQL disposable harness does not reproduce Supabase JWT/PostgREST/API settings, full RLS environment, or managed services.
- No dedicated staging Supabase project provisioned.
- Migration source trace remains open.

## Safety
Only test branch files and disposable CI harness. No Live SQL writes, DDL/DML, grants, policies, Auth configuration, migrations, deploy, merge, or publish. Main/Production unchanged.
