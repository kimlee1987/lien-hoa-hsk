# M31.4.4 — Isolated RLS migration test harness

These files are for a disposable PostgreSQL runtime only.

- `setup_disposable_pg.sql`: minimal stub tables, roles, helper functions and RLS setup.
- `test_plan.md`: test sequence and expected role checks.

**Do not run against the production/main Supabase project.** The stub may need adaptation to the actual reviewed migration dependencies. The harness is not a runtime test result and cannot certify migration safety by static inspection alone.

A Supabase development branch creation was attempted but requires cost confirmation. Current quoted compute cost: **$0.01344/hour** (~$0.32/day continuously). Branch creation is pending user confirmation of cost. No Supabase database writes have occurred.
