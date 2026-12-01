# M31.4.20 Disposable CI Scope

- Uses GitHub Actions ephemeral PostgreSQL 16 service.
- Synthetic fixture only; no Supabase credentials or production data.
- Candidate SQL executes in this ephemeral service, then assertions/behavior and rollback assertions.
- Trigger function invocation via triggers is tested; direct EXECUTE ACL is separately checked.
- Workflow runs on manual dispatch or test-branch path changes.
- Not equivalent to a full Supabase staging integration; RLS/PostgREST/Auth managed context still requires later validation.
