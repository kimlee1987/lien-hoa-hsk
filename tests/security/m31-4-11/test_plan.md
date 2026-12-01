# M31.4.11 disposable test plan

Run in the workflow's disposable PostgreSQL service only.

1. Create PostgreSQL 16 service container.
2. Apply the existing repository harness setup.
3. Create a stub `guard_vocabulary_publish()` function solely for the function config check.
4. Apply remediation candidate SQL; repeat it to check idempotency.
5. Assert policy catalog: DELETE policies use only Admin and SuperAdmin predicates, and no Editor predicate remains.
6. Assert anon/authenticated do not hold TRUNCATE, TRIGGER, REFERENCES on Hanzi tables.
7. Assert the function's search_path setting is empty.
8. Behavior test: Editor delete is blocked, Admin and SuperAdmin delete succeeds.
9. Assert published vocabulary remains readable to anon and unpublished remains hidden.
10. Apply rollback candidate and assert prior Editor DELETE policy restored in disposable CI only.

Limitations: harness is not a full Supabase isolated branch. Role grants, dependencies, trigger behavior and live Data API exposure are only approximated. No production/Main test or change.
