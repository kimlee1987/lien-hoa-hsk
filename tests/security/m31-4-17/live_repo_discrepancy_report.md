# M31.4.17 — Live catalog vs repository reconciliation

**Status:** PARTIAL PASS / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`  
**Scope:** read-only catalog audit of Supabase project `kpqvmfmcbhqdkhukknfk` and comparison against M31.4.15 repository inventory.  
**No live writes performed.**

## Live catalog snapshot

### Application routines
- `private.audit_subscription_change()`: SECURITY DEFINER; owner `postgres`; configured search_path `pg_catalog, public`. This is a live privileged routine and search_path should be reviewed; no change applied.
- `private.is_superadmin()`: SECURITY DEFINER; owner `postgres`; search_path empty. Consistent with hardening pattern observed in prior review.
- `public.guard_vocabulary_publish()`: SECURITY INVOKER; owner `postgres`; no function-level search_path override. Trigger target; inspect definition and dependencies before remediation.
- Storage schema has 24 routines; 3 SECURITY DEFINER routines are storage-owned internal routines with search_path `pg_catalog`. Not treated as application routines or remediation targets without vendor context.

### Triggers
Live non-internal triggers observed:
- `public.user_subscriptions.subscription_change_audit` → `private.audit_subscription_change()` (AFTER INSERT OR UPDATE)
- `public.vocabulary.vocabulary_publish_guard` → `public.guard_vocabulary_publish()` (BEFORE UPDATE OF is_published)
- Storage schema internal lifecycle/bucket/object triggers (9 on buckets, 2 on objects) are provider-managed.

**Discrepancy:** M31.4.15 repository scan reported no trigger declarations, while live catalog has two application triggers. Their migration/source ownership must be located and reconciled. This is not proof of manual drift: repository scan scope or migration history may have missed declarations.

### Views
No views or materialized views were returned for schemas `public`, `private`, or `storage`.

### Storage
- No buckets returned from `storage.buckets`.
- No Storage policies returned from `pg_policies` for schema `storage`.
- Storage provider routines/triggers exist as internal infrastructure; do not remove or alter.

### RLS/policy/grant context
M31.4.16 queries confirmed policies catalog exists and was read-only. Previous live snapshot: public tables RLS enabled 18/18, FORCE RLS 0/18; broad grants still present. This milestone did not modify or fully re-run the table-grant matrix. Keep grant candidate HOLD.

## Discrepancy register

| ID | Live finding | Repository snapshot status | Risk / action |
|---|---|---|---|
| D-17-01 | Audit trigger on user_subscriptions invokes SECURITY DEFINER routine | Trigger declaration not found in prior static inventory | Locate migration/source; inspect routine body and role access; test in isolated DB |
| D-17-02 | audit_subscription_change has search_path pg_catalog, public | Not previously captured | SECURITY DEFINER search-path hardening candidate; do not alter live |
| D-17-03 | vocabulary_publish_guard trigger is live | Prior scan reported no trigger declarations | Locate migration; validate guard logic and invoker context |
| D-17-04 | No public/private/storage views found | Prior scan likewise found no views | No discrepancy |
| D-17-05 | No Storage buckets or policies found | Prior scan likewise found no Storage usage/policies | No bucket/policy remediation identified; provider internals excluded |
| D-17-06 | Storage provider internal triggers/routines present | Not in application scan | Expected provider-managed catalog objects; excluded from app remediation |

## Method / limitations
- Read-only PostgreSQL catalog SELECTs only.
- No table data rows queried.
- No credentials, secrets, auth users, or subscription details exported.
- The function inventory query summarized function metadata, SECURITY DEFINER, owner, and search_path. Full function bodies and effective EXECUTE grants were not exhaustively reviewed in this milestone.
- Catalog visibility depends on connected role. Empty views/buckets/policies results are based on returned catalog rows.
- Comparison is against M31.4.15 report and reviewed repository snapshot, not a full migration-tree diff. Trigger source remains OPEN.

## Decisions
- Do not execute the M31.4.13 grant candidate.
- Keep live grant/policy/Auth/trigger/function state unchanged.
- Prioritize migration/source trace for the two application triggers and full function-body review in M31.4.18.
- Production/Main gate remains **HOLD**.
