# M31.4.33 — Existing Staging Read-only Verification

Date: 2026-12-01  
Project: Lien Hoa HSK Staging  
Project ref: `nacgwurchpnqdjrnmbaj`  
Organization: `lienhoahsk` (`tuihljjgbohlzmbamfrb`)  
Region: `ap-southeast-1` (Singapore)  
Status: **PARTIAL PASS — staging candidate identified; synthetic-only identity/data assurance not established**

## Scope and guardrails
- Read-only metadata and catalog inspection only.
- No project pause, provisioning, SQL DDL/DML, migrations, Auth configuration, secrets inspection, or Production access.
- Auth user rows and identifiers were not inspected; only aggregate count was read.
- Production data was not copied.

## Verified project metadata
- Project name/ref match the existing staging candidate.
- Status: `ACTIVE_HEALTHY`.
- PostgreSQL 17.12.
- Created at 2026-12-01T03:54:39Z.
- Project is in the selected `lienhoahsk` organization.

## Read-only database summary
- Public base tables: 18.
- Public tables with RLS disabled: none detected.
- Public policies: 68.
- Public views: 0.
- Public-schema SECURITY DEFINER functions: 0.
- Public triggers: 3.
- Auth users aggregate count: 2 (**identity and synthetic status not verified**).
- Edge Functions: 0.
- Security issue check: complete; one warning reported — leaked-password protection disabled.

## Migration history observed
1. `20261201061358` — `staging_bootstrap_schema_audit_20261201`
2. `20261201061428` — `staging_guard_vocabulary_search_path_20261201`
3. `20261201120053` — `20261201_rls_editor_draft_lockdown`
4. `20261201120231` — `20261201_rls_select_policy_consolidation`

This database migration history is observed metadata, not proof of artifact provenance or review approval. No migration was executed during this milestone.

## Extension inventory
The installed extension list was read. Extensions observed as installed include `pgcrypto`, `uuid-ossp`, `supabase_vault`, `pg_stat_statements`, and `plpgsql`. The listing also contains numerous available-but-not-installed extensions; their presence in the list is not evidence of installation.

## Decision
**PARTIAL PASS / HOLD.** Project identity, healthy status, Singapore region, migration history, and high-level security posture are consistent with an existing staging environment. However, the aggregate Auth count of 2 means this inspection cannot establish that all accounts/data are synthetic. We deliberately did not inspect user records or PII. Before running regression tests, the project owner must confirm that these are test accounts and that this Staging project is authorized for security testing.

## Not tested
- Auth/JWT and PostgREST API behavior with synthetic learner/editor/admin/superadmin roles.
- RLS row isolation behavior.
- Trigger/function behavior through API.
- App integration and frontend regression.
- Leaked-password protection remediation or behavior.
- Rollback rehearsal.
- Independent reviewer sign-off.
- Original migration SQL provenance/hash equivalence.

## No changes performed
No project was paused or created. No SQL writes or migrations were applied. No secrets were retrieved. Production remains untouched. Security Gate remains **NO-GO** pending identity/data confirmation and regression testing.
