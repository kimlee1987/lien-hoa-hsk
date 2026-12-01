# M31.4.32 — Source Artifact Collection & Staging Preparation

**Status: SOURCE CANDIDATE COLLECTION PARTIAL / STAGING DESIGN READY / PROJECT CREATION PENDING USER ORGANIZATION AND COST APPROVAL**  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline HEAD:** `9084b67c33d11e888e48026b68453d822eb1e765`  
**Scope:** Repository source collection and environment preparation only. No Supabase project or branch created; no SQL executed.

## A. Migration source collection
### Unresolved live migration identifiers
1. `20261129140815_initial_lien_hoa_hsk_schema`
2. `20261201021834_vocabulary_review_workflow`
3. `20261201034246_subscription_activation_20261201`

### Candidate artifacts discovered
- Repository artifact `20261201_subscription_activation_system.sql` exists on main and reviewed feature branches; raw content retrieval succeeded from main.
- Filename similarity between this artifact and live ID `20261201034246_subscription_activation_20261201` is not enough to establish mapping or exact original applied SQL.
- `202612010001_subscription_access_control.sql` was observed on feature/subscription-access-control branch inventory; it is a candidate and not proof of live deployment.
- Exact source SQL for the initial schema and vocabulary review workflow remains not established.

### Provenance requirements
For each migration, collect original deployment artifact (SQL bytes), originating commit/branch, migration runner/deployment record, trusted archive/export, and SHA-256 hash. A repository copy or schema reconstruction alone is insufficient. Record mapping to live migration history only after independent evidence supports it. Never reconstruct missing SQL by reverse-engineering current schema.

## B. Staging design (separate project recommended)
**Project label:** `lien-hoa-hsk-security-staging`  
**Purpose:** Supabase Auth/JWT/PostgREST/RLS/trigger/application security regression.  
**Data:** Synthetic fixtures only; do not clone Production data.  
**Isolation:** Separate project reference, API URL, database credentials, secrets, Auth users, and environment variables. Keep staging keys out of client bundles/logs.  
**Initial state:** Empty/new project; apply only reviewed migration artifacts whose provenance is established. If provenance is incomplete, do not replay candidate migrations as if they were historical originals; establish a separately documented test baseline and label it synthetic.

## C. Organization selection and account context
Two connected Supabase accounts/organizations were discovered:
- **Primary** organization `minhhai1987`, organization ID `lmnwmsgkppdoxauyietv`.
- **nih hai** organization `lienhoahsk`, organization ID `tuihljjgbohlzmbamfrb`.

The user must choose the organization/account before creation. Project creation can incur charges; cost must be quoted and explicitly accepted before any nonzero-cost project creation. No project was created and no cost incurred by this milestone.

## D. Staging test entry checklist
- [ ] User selects organization/account.
- [ ] Project/branch cost estimate is obtained and accepted (if nonzero).
- [ ] New project created and identity verified; environment marked STAGING.
- [ ] Synthetic test accounts/roles created (anon, learner A/B, editor, admin, superadmin).
- [ ] Staging keys and secrets safely configured.
- [ ] Baseline catalog, grants, RLS, policies, triggers, functions captured.
- [ ] Migration artifacts provenance status documented before application.
- [ ] Candidate SQL independently reviewed.
- [ ] M31.4.22 integration matrix run and evidence stored.
- [ ] Rollback rehearsal completed.
- [ ] Independent review recorded.

## E. Safety statement
No Supabase project/branch was created, no billing action occurred, no SQL or migration was executed, and no Live/Production setting was changed. This document is preparation, not authorization to apply SQL or deploy.
