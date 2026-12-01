# M31.4.18 — Trigger/function trace and candidate review

**Status:** PARTIAL PASS / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`  
**Scope:** Read-only inspection of live definitions, trigger ACL, policies, and source-search results. No live mutation.

## Live objects and definitions

### 1. `private.audit_subscription_change()`
- Trigger function; SECURITY DEFINER.
- Owner: postgres.
- `search_path`: `pg_catalog, public`.
- EXECUTE ACL: postgres only (catalog ACL `{postgres=X/postgres}`).
- Called by `subscription_change_audit`, AFTER INSERT OR UPDATE on `public.user_subscriptions`.
- Writes into `public.subscription_events`, capturing `auth.uid()`, event type, and JSON old/new row snapshots.

**Review observations**
- Privileged function has fixed search_path but includes `public`; candidate hardening is empty search_path plus fully-qualified object names (candidate only, not live).
- Audit payload serializes complete OLD/NEW subscription records. Potential data-minimization concern: evaluate which columns are necessary and whether details contain sensitive attributes. Do not expose raw subscription snapshots to client roles.
- Trigger executes on INSERT and UPDATE, not DELETE; audit coverage limitation should be a product/security decision.
- Function ACL indicates execute limited to postgres in catalog; trigger invocation remains part of trigger execution model.

### 2. `public.guard_vocabulary_publish()`
- Trigger function; SECURITY INVOKER.
- No function-level search_path override.
- EXECUTE ACL includes anon, authenticated, service_role, postgres (metadata).
- BEFORE UPDATE OF `is_published` trigger on `public.vocabulary`.

Guard validates on transition to published:
- review_status must be approved;
- source_verified must be true;
- hanzi, pinyin, meaning_vi non-empty.

**Review observations**
- Trigger guard logic is a useful publish gate.
- Search_path candidate: explicitly set empty search_path and schema-qualify references if any are introduced; current body has no table references.
- Verify column semantics and null handling: `NEW.review_status <> 'approved'` does not catch NULL in SQL three-valued logic; if NULL is possible, candidate test should ensure publication fails. Existing checks for source_verified and text fields catch nulls.
- Current trigger only fires on UPDATE of is_published, not INSERT with is_published=true; review INSERT policy and test that direct insertion cannot bypass required review/verification.
- Trigger is a guard, not a substitute for RLS.

## Policy context inspected
- `user_subscriptions`: own SELECT; SuperAdmin SELECT/INSERT/UPDATE policies.
- `vocabulary`: public read only for published; CMS read/insert/update for Admin/Editor with restrictions; delete Admin only.
- Policies were read-only inspected, no changes.

## Repository source trace
- GitHub code search for `audit_subscription_change`, `vocabulary_publish_guard`, `guard_vocabulary_publish` returned no results in the repository. Search tool indexes default branch only; it did not directly search the test branch. Therefore source/migration origin remains **unverified**, not confirmed absent.
- Need a complete migration-tree scan from a local checkout or GitHub tree API/tool before asserting drift.

## Candidate hardening/tests — not applied
1. SECURITY DEFINER candidate uses empty search_path and explicit `public.subscription_events`, `auth.uid()`, and `pg_catalog.coalesce/jsonb_build_object/to_jsonb` qualification as appropriate.
2. Consider reducing subscription audit details to approved fields rather than whole-row snapshots; define retained fields and access controls.
3. Add tests for audit trigger INSERT/UPDATE, actor ID, payload minimization, and event table access.
4. Publish guard tests: approved + source_verified + non-empty fields succeeds; unapproved, unverified, missing text, NULL review_status, and INSERT published=true must be assessed.
5. Inspect migration history and role grants in isolated Supabase before candidate execution.
6. Do not change live trigger/function/policies/grants.

## Status
- Live definition review: PASS (read-only).
- Function security review: PARTIAL PASS; candidates identified.
- Source/migration trace: OPEN.
- Isolated regression: OPEN (no isolated Supabase staging).
- Production gate: **HOLD**.
