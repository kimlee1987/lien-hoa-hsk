# M31.4.16 — Live Supabase Catalog Security Audit

**Status:** PARTIAL PASS — Security Gate remains HOLD  
**Scope:** READ-ONLY catalog inspection of Supabase project `lien-hoa-hsk` (`kpqvmfmcbhqdkhukknfk`)  
**Branch:** `test/m31-4-4-rls-isolated`  
**Production safety:** No SQL writes, DDL/DML, policy/grant changes, migrations, deployment, merge, or publishing performed.

## Audit scope and results

| Area | Live catalog result | Status |
|---|---|---|
| Public RLS | 18/18 public tables report RLS enabled | PASS (catalog only) |
| FORCE RLS | 0/18 public tables FORCE RLS | OPEN / risk |
| Application routines | 3 routines in public/private schemas observed | Reviewed |
| SECURITY DEFINER | `private.audit_subscription_change()`, `private.is_superadmin()` | Reviewed |
| SECURITY INVOKER | `public.guard_vocabulary_publish()` (default invoker) | Reviewed |
| Triggers | 2 non-internal triggers in public schema | Reviewed |
| Views | 0 public/private views observed | PASS (catalog snapshot) |
| Materialized views | 0 public/private materialized views observed | PASS (catalog snapshot) |
| Storage buckets | 0 buckets observed | PASS (catalog snapshot) |
| Storage policies | 0 policies observed in storage schema | PASS (catalog snapshot) |

## Routine findings

1. **`private.audit_subscription_change()`** — SECURITY DEFINER, owner postgres, trigger invoked after INSERT/UPDATE on `public.user_subscriptions`. Function setting is `search_path=pg_catalog, public`. Anon and authenticated EXECUTE privileges were false in privilege checks; service_role EXECUTE false. Trigger invocation does not require caller EXECUTE on the trigger function.
   - Risk: SECURITY DEFINER routine uses a non-empty search_path that includes mutable `public`. `pg_catalog` is first, which reduces risk, but hardening candidate should pin empty search_path and schema-qualify all references. It references `public.subscription_events` and `auth.uid()`; candidate must explicitly qualify these references and be regression-tested.
   - Function writes old/new subscription record snapshots into audit event details. Review data-minimization and sensitive-field retention separately before changing implementation.

2. **`private.is_superadmin()`** — SECURITY DEFINER, owner postgres, `search_path=''`; EXECUTE checked false for anon, true for authenticated, false for service_role. Function uses qualified `public.user_roles` and `auth.uid()`. Search-path setting is hardened. Confirm policy dependency and behavior in isolated Supabase staging before any live changes.

3. **`public.guard_vocabulary_publish()`** — SECURITY INVOKER (not SECURITY DEFINER), trigger function. Validates approved review status, source verification, and non-empty Hanzi/Pinyin/Vietnamese meaning before publish transition. EXECUTE privilege check true for service_role; routine is invoked by its trigger. Previously noted mutable search_path advisor finding remains candidate hardening item.

## Trigger inventory

- `public.user_subscriptions.subscription_change_audit`: AFTER INSERT OR UPDATE → `private.audit_subscription_change()`
- `public.vocabulary.vocabulary_publish_guard`: BEFORE UPDATE OF is_published → `public.guard_vocabulary_publish()`

## RLS / grants reconciliation

The current read-only snapshot confirms RLS enabled on 18/18 public tables, FORCE RLS enabled on 0/18. Broad table grants previously observed remain a separate remediation candidate; this milestone did not change privileges or policies.

## Scope limitations

- Catalog queries were read-only and executed against the connected Live project. The test branch is the Git documentation target, not a Supabase database branch.
- Catalog visibility is limited to what the connected role can inspect. Results are a snapshot.
- No behavior tests were run for these routines, triggers, policies, or storage.
- No production changes were made.

## Follow-up

M31.4.17: reconcile live catalog snapshot with repository migrations/policies, list drift and missing artifacts. Keep production gate HOLD until isolated Supabase integration tests and role behavior regressions pass.
