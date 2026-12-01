# M31.4.22 — Security Remediation Readiness & Supabase Integration Test Plan

**Status: PLAN PACKAGE READY — staging integration not executed; Release Gate remains HOLD.**  
**Branch:** test/m31-4-4-rls-isolated  
**Date:** 2026-12-01  
**Scope:** Readiness planning and test design only. No production remediation.

## Safety boundaries
- No live DDL/DML, grants/revokes, policies, Auth settings, migrations, deployment, merge, publish, or staging provisioning.
- Production is read-only for this milestone.
- Test data must be synthetic; never copy production user data.
- Candidate SQL is not an approved release artifact until staging regression, peer review, and change authorization.

## Entry criteria / current evidence
- M31.4.20 disposable PostgreSQL 16 candidate regression and rollback: PASS, run #4 (46682232747).
- Live RLS: 18/18 enabled; FORCE RLS: 0/18.
- Broad API role privileges remain from prior read-only grant audit.
- Live vocabulary publish trigger is UPDATE-only.
- audit_subscription_change is SECURITY DEFINER with search_path pg_catalog, public.
- guard_vocabulary_publish is SECURITY INVOKER with unset search_path.
- Leaked Password Protection was previously found disabled.
- Migration/source provenance remains incomplete; discrepancy is not yet classified as confirmed drift.

## Workstreams and closure evidence

### WS-01 — Provenance and schema reconciliation (RG-08)
1. Inventory repository migration files, Supabase migration history, trigger/function definitions and ownership.
2. Compare normalized SQL definitions (not only names) and timestamp/version evidence.
3. Classify each discrepancy as confirmed drift, missing repo artifact, benign environment difference, or unresolved.
4. Document source-of-truth and reproducibility; do not repair live during this work.

**Exit:** evidence table has a source reference and classification for each Live trigger/function; unresolved items explicitly accepted or remain blocking.

### WS-02 — Grant/RLS dependency review (RG-01/RG-02)
1. Review candidate privilege matrix for all 18 tables and role combinations anon/authenticated/service_role.
2. Trace direct application accesses, server routes, RPCs, triggers, indirect writes and CMS/admin flows.
3. For every privilege removed, test denied access and legitimate user/admin/editor behavior.
4. Review RLS policies, USING and WITH CHECK; ensure update path has required SELECT policy; test ownership changes, cross-user access and role elevation.
5. FORCE RLS is table-specific: evaluate table owner, SECURITY DEFINER, service-role bypass, trigger/function behavior, and operational maintenance before proposing it.

**Exit:** dependency trace complete, no unexplained privilege reductions, test matrix passes, and candidate policy/grant changes are reviewed.

### WS-03 — Trigger/function candidate integration (RG-03/RG-04)
1. Revalidate function definitions and trigger coverage in isolated Supabase environment.
2. Test subscription audit event payload allowlist and actor identity; verify no sensitive fields.
3. Test vocabulary publish INSERT and UPDATE transitions, rejection conditions, and role behavior.
4. Confirm trigger functions execute when direct EXECUTE is revoked from API roles (trigger execution context behavior must be tested, not assumed).
5. Check function owner, SECURITY DEFINER/INVOKER, empty search_path, fully qualified references, ACLs, and error behavior.
6. Confirm rollback restores baseline trigger shape, function definitions, and ACLs.

**Exit:** full integration suite passes in Supabase-compatible staging, rollback verified, and audit semantics reviewed.

### WS-04 — Auth configuration (RG-05)
1. Confirm current Auth setting with a read-only inspection/console review.
2. Draft change-impact and user experience checklist for leaked-password protection.
3. Enable only in authorized staging first; test sign-up, password change/reset, existing users, rejected weak/compromised passwords and error UX.
4. Production setting requires owner/admin approval and planned change window.

**Exit:** staging tests pass and configuration change has approved operational plan.

### WS-05 — Staging environment (RG-06/RG-07)
- No staging project is provisioned by this milestone.
- Before creation, obtain cost/ownership approval, define access controls, synthetic-data-only rules, project retention, secrets policy, and teardown plan.
- If an existing authorized staging environment is available, use it; otherwise stop and request authorization before provisioning.
- Staging credentials must never be committed; CI secrets must be scoped to the staging project only.

**Exit:** isolated Supabase environment is authorized, access-limited, synthetic, and documented.

## Release review prerequisites
All RG-01…RG-08 blockers have evidence and owners; integration and rollback pass; source trace reconciled; candidate SQL independently reviewed; Auth change validated; release runbook includes backup/monitoring/rollback and post-change read-only checks; owner explicitly authorizes a separate production change milestone.

## Gate
**HOLD.** This plan package closes planning/documentation only. It does not authorize or perform any production change.
