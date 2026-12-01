# Staging Bootstrap Verification & Security Test Matrix

**Status: partial smoke test PASS, security validation pending.** The combined bootstrap bundle has passed a PostgreSQL transaction/rollback smoke test on the actual empty Staging project. Structural counts (18 tables, 18 RLS-enabled, 71 policies, no anon privileges on learner/private tables) were checked inside the rolled-back transaction. Real role/JWT behavior, cross-user isolation, publish restrictions, bootstrap durability, and Preview integration are NOT validated. Do not perform durable bootstrap until those gates are passed.

## Gate 0 — prerequisites
- [ ] Validate all SQL files with PostgreSQL 17 parser/runner on disposable empty database.
- [ ] Confirm Supabase Auth schema/users prerequisite; no Auth users are copied.
- [ ] Confirm extensions and function owners/ACLs.
- [ ] Confirm baseline script ordering: extensions/schema prerequisites → table DDL → constraints/indexes → functions → triggers → RLS → grants → verification.
- [ ] Confirm bootstrap can be run once on a clean disposable database; do not assume idempotence.
- [ ] No Production SQL writes; no row-data copying.

## Anonymous (anon) negative/positive tests
- [ ] Can read published curriculum, levels, units, lessons, activities, vocabulary and grammar only where intended.
- [ ] Cannot read draft/unpublished rows (test each publication layer and curriculum-version status).
- [ ] Cannot INSERT/UPDATE/DELETE any public table.
- [ ] Cannot read learner profile, progress, exam, writing, review, subscription, role, or event records.
- [ ] Can read radicals/character catalog only as intended; character-map reads require published vocabulary.

## Authenticated learner tests
- [ ] Read own profile; create/update own profile only.
- [ ] Read/insert/update own progress only; cannot change user_id to another user.
- [ ] Read/insert/update own vocabulary review state only; cannot cross-user access.
- [ ] Read/insert/update own exam attempts only; cannot cross-user access or change ownership.
- [ ] Insert/read own writing sessions only; cannot change ownership or access another learner's sessions.
- [ ] Read own subscription and own subscription events only; cannot update subscription plan/status/expiry.
- [ ] Cannot read/write CMS draft rows or perform CMS mutations.
- [ ] Cannot insert/delete roles, including self-promotion.

## Editor tests
- [ ] Can read CMS draft rows.
- [ ] Can create/edit unpublished content as intended.
- [ ] Cannot publish content or set publication state true; includes curriculum_versions status='published'.
- [ ] Cannot delete content unless explicitly approved by policy.
- [ ] Cannot mutate learner data, subscription data, roles, or event logs.

## Admin tests
- [ ] Can perform intended CMS management and publish approved content.
- [ ] Cannot access learner private records unless explicitly required and approved.
- [ ] Cannot grant superadmin role or self-escalate.
- [ ] Subscription-management privileges are tested separately from CMS privileges.

## Superadmin tests
- [ ] Can access intended role/subscription/event administration.
- [ ] Can add/remove allowed roles but cannot create an unauthorized superadmin path.
- [ ] Role bootstrap is performed by a trusted owner/operator, not a public self-service flow.
- [ ] Subscription activation/renewal emits event with minimized details (plan/status/dates only); no provider_reference or credentials.
- [ ] No direct RPC access to trigger-only functions.

## Structural verification after bootstrap (metadata only)
- [ ] Exactly 18 public tables and expected columns/constraints.
- [ ] RLS enabled on every public table.
- [ ] Expected policy count and policy names; inspect effective policies per table.
- [ ] Expected functions and triggers exist; inspect SECURITY DEFINER, search_path, owners, and ACL.
- [ ] Least-privilege grants: anon catalog SELECT only; authenticated grants limited to reviewed application operations.
- [ ] Extensions present; no Auth users, learner rows, Storage buckets/objects or secrets copied.
- [ ] Run client-side integration tests against Preview connected only to Staging after environment variables are independently verified.

## Stop conditions
Any test failure, unexpected grant, policy allowing publication by Editor, self-role escalation, cross-user access, unminimized audit payload, or SQL parser error blocks bootstrap and deployment. Keep Production environment untouched.
