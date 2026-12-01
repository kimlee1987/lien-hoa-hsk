# M31.4.11 — Remediation candidate package & disposable regression

**Scope:** candidate remediation package, CI testing only. No Supabase Main/Production writes, no migration application, no merge/deploy, no Auth setting change.

## Package
- `remediation_candidate.sql`: restrict Hanzi DELETE policies to Admin/SuperAdmin; revoke TRUNCATE/TRIGGER/REFERENCES from anon/authenticated on the three Hanzi tables; pin `guard_vocabulary_publish()` search_path.
- `rollback_candidate.sql`: restores the observed prior Editor+Admin DELETE policy behavior and broad privileges for those three Hanzi tables; resets function search_path.
- `test_assertions.sql`: catalog and privilege checks.
- `test_plan.md`: limitations and manual follow-up.

## Important limitations
- Grant minimization across all 18 public tables is intentionally **not** included as a blanket GRANT/REVOKE. Build a table-by-table access matrix from a fresh live catalog snapshot, Data API exposure requirements, and dependencies before authoring that separate patch.
- Function search_path rollback resets the setting rather than restoring a captured value. This is acceptable only in disposable CI; a live rollback must restore the exact prior function configuration.
- The harness stubs the trigger function. The function-hardening assertion validates its setting only in the disposable environment and does not prove production dependency safety.
- These artifacts are not authorized for production application.
