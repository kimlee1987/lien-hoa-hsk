# M31.4.14 Completion Report

**Status:** PARTIAL PASS / SECURITY HOLD
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed source commit:** `d592075bfba62caf326b213354f028bf2c30c55e`
**Audit artifacts committed:** dependency audit at `4ceb9a0b5ee7a767bf47dd30db4131c26cdaf2d7`; isolation readiness at `91a9b429dec83881ca2bdb009c7ad9255673fcf3`.

## Completed
- Inspected repository tree and reviewed direct frontend Supabase `.from(table)` usage in app pages/components.
- Cataloged observed direct operations and usage for 15 of 18 grant-matrix tables.
- Identified three tables without direct client `.from()` call sites in reviewed sources: `curriculum_versions`, `hanzi_vocabulary_character_map`, `subscription_events`. These are unknown/indirect dependencies, not confirmed unused.
- Reconciled current M31.4.13 candidate with source evidence: several candidate CRUD grants appear broader than direct call sites, but no privilege changes recommended/applied until RPC/server/trigger/view/storage dependencies are inventoried.
- Read-only branch list shows only default Main; no separate branch staging database available at this time.
- Recorded safe staging options and preauthorization gates.

## Findings
- Direct client dependency audit: PARTIAL PASS.
- RPC/server actions, Edge Functions, triggers, views, storage policies, and complete indirect dependency inventory: NOT COMPLETE.
- Grant matrix: HOLD pending dependency completion and role-based RLS regression tests.
- Isolated Supabase staging: NOT READY; project/branch not provisioned.
- Main/Production: unchanged; no SQL writes, grant/policy/Auth changes, migrations, deployment, merge, or publish.

## Next
M31.4.15: continue indirect dependency inventory (RPC/functions, server-side Supabase calls, triggers, views, Storage), map call sites to actual role requirements, and prepare role-based test matrix for anon, owner, non-owner, Editor, Admin, SuperAdmin. Keep Production gate HOLD.
