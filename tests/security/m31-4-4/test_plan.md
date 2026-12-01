# M31.4.4 disposable test plan

## Boundary
Run only in a throwaway PostgreSQL database or isolated Supabase development branch. No production data. Do not merge the branch or deploy.

## Sequence
1. Create a disposable DB.
2. Run setup_disposable_pg.sql.
3. Load the reviewed M31.4.2 policy SQL (review artifact).
4. Execute migration once; require successful transaction.
5. Execute the same SQL a second time; verify idempotency.
6. Inspect pg_policies across the ten scoped tables and compare names, commands, roles, USING, WITH CHECK.
7. Test Editor: draft insert/update allowed; published insert and draft-to-published transition denied; published update and CMS delete denied; Hanzi delete denied; Hanzi insert/update allowed; curriculum Draft writes allowed and non-Draft transition denied.
8. Test Admin and SuperAdmin paths separately for intended write/delete/publish rights.
9. Test anon read/write boundary; note public SELECT policies are not modeled in the minimal stub.
10. Capture outputs/errors and tear down the disposable database.

## Caveats
- The stub schema omits project-specific triggers, grants, constraints, existing policies and helper dependencies.
- It is not a substitute for testing on a full isolated Supabase branch.
- Runtime SQL syntax, execution, RLS behavior and repeat-run idempotency remain unverified until run.

## M31.4.6 CI status note
The disposable PostgreSQL CI has been extended with the test-only policy mirror, a second-run idempotency check, and Editor/Admin/SuperAdmin behavior assertions. Do not interpret these mirror tests as validation of the exact reviewed migration SQL; that artifact must be transferred unchanged and tested separately.
