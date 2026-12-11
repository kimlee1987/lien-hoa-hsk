# M31.4.100 — user_roles Policy/Grant & private.is_superadmin() Source Traceability

**Status:** PARTIAL PASS — repository-only source review. No deployed-state equivalence, effective grant state, or authorization outcome is claimed.

**Repository:** kimlee1987/lien-hoa-hsk  
**Branch:** test/m31-4-4-rls-isolated  
**Prior milestone:** M31.4.99  
**Scope:** Read-only review of the migration directory and the four role/CMS-related SQL artifacts listed below. No database, Supabase project, identity, or PII access.

## 1. Evidence reviewed

| Artifact | Blob SHA | Source observation |
|---|---|---|
| `supabase/migrations/20261129_cms_role_based_content_policies.sql` | `ee2e4798a361e013c2f61ef4581a59d91bdde163` | 230-byte documentation stub says role-based CMS policies were applied directly to the Supabase project; it explicitly directs reviewers to compare live `pg_policies` before reapplying elsewhere. It does not contain the original policy SQL. |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` | Contains CMS INSERT/UPDATE policies for Admin/Editor and publication-state checks. |
| `supabase/migrations/20261201_rls_editor_draft_lockdown.sql` | `15459e640114c81c9dcf6137d9299662e94ecc2c` | Review-only SQL hardening artifact; UPDATE policies distinguish Admin and Editor and constrain Editor rows to Draft. Header says not to apply to Production and Staging application requires explicit approval. |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` | Consolidates SELECT policies. `user_roles` SELECT allows self-read or `private.is_superadmin()`; no INSERT/UPDATE/DELETE policy is defined for `user_roles` in this artifact. |

## 2. Findings

### 2.1 user_roles policy coverage

The reviewed SELECT consolidation defines:

```sql
create policy "user roles read self or superadmin" on public.user_roles
for select to authenticated
using (user_id=(select auth.uid()) or private.is_superadmin());
```

This is evidence of one repository-defined SELECT policy only. It does not establish the complete policy set for the table. The reviewed artifact does not define INSERT, UPDATE, or DELETE policies for `user_roles`.

The initial CMS policy artifact is only a stub describing a direct project change. Its original SQL, policy predicates, grants, and provenance are not present in that file. Consequently, the repository cannot presently provide a complete source-level reconstruction of all role-management permissions.

### 2.2 private.is_superadmin()

The SELECT policy references `private.is_superadmin()`, but the reviewed migration set does not include its function definition.

The following properties therefore remain **UNKNOWN / UNVERIFIED**:

- Function body and exact role-resolution logic.
- Whether it is declared `SECURITY DEFINER` or `SECURITY INVOKER`.
- Function owner and ownership privileges.
- Explicit `search_path` configuration and schema qualification of referenced objects.
- EXECUTE grants/revocations for `PUBLIC`, `anon`, and `authenticated`.
- Whether callers can influence role resolution through writable objects or caller-controlled context.

No assumption is made that the helper is safe or unsafe. These are missing evidence items, not demonstrated vulnerabilities.

### 2.3 CMS publication policy distinction

The reviewed Admin/Editor artifacts use role predicates in row policies. The lockdown artifact constrains Editor UPDATE access to rows that remain Draft, while Admin retains the broader update path.

The reviewed excerpts do not establish a separate SuperAdmin predicate for CMS write operations. It is therefore not valid to infer that SuperAdmin inherits Admin's CMS permissions, nor that it is denied them in the deployed system. The intended role hierarchy must be reconciled against authoritative policy source and effective grants.

## 3. Traceability gaps

| ID | Evidence gap | Current state | Required closure evidence |
|---|---|---|---|
| UROLE-01 | Original `user_roles` table definition and constraints | Not located in the 13-file migration directory listing reviewed | Authoritative migration/source file and blob SHA |
| UROLE-02 | Complete INSERT/UPDATE/DELETE policies | Not present in reviewed consolidation artifact; full set unknown | Complete policy definitions and policy inventory from approved synthetic-only Staging review |
| UROLE-03 | Table/schema privileges | Not established by row-policy source alone | Versioned GRANT/REVOKE source plus effective privilege evidence |
| SUPER-01 | `private.is_superadmin()` definition | Not located in reviewed migration artifacts | Function DDL, owner, language, volatility, security mode |
| SUPER-02 | Function execution boundary | Unknown | Explicit search_path, object qualification, EXECUTE grants/revocations, ownership evidence |
| CMS-01 | Admin/Editor/SuperAdmin role matrix | Partially represented in CMS SQL | Approved role-action matrix reconciled with all table policies and grants |
| PROV-01 | Directly applied policy change provenance | Documentation stub only | Original reviewed SQL, author/time/source reference and migration/deployment mapping |

## 4. Role-action matrix — evidence status

| Action | Editor | Admin | SuperAdmin |
|---|---|---|---|
| Read own `user_roles` row | SELECT predicate permits self-read | Same predicate | Same predicate |
| Read all `user_roles` rows | Requires `private.is_superadmin()` | Not established by this predicate alone | Requires helper to return true |
| Insert/update/delete `user_roles` | Unknown | Unknown | Unknown |
| Edit Draft CMS content | Allowed by reviewed policy predicates, subject to other policies/grants | Allowed by reviewed policy predicates, subject to other policies/grants | Not explicitly established in reviewed CMS write predicates |
| Publish CMS content | Editor is constrained by reviewed Draft checks | Admin publication path appears in reviewed artifact | Not explicitly established in reviewed CMS write predicates |

This matrix describes only the cited repository artifacts. PostgreSQL permissive/restrictive policy composition, table privileges, ownership/bypass attributes, other policies, and deployed schema state can change effective outcomes. No effective permission is asserted.

## 5. Required evidence package before any security acceptance

1. Identify the authoritative source for the `user_roles` table, all policies, and grants.
2. Obtain the complete source definition of `private.is_superadmin()` and review owner, security mode, search path, object qualification, and EXECUTE privileges.
3. Reconcile intended Editor/Admin/SuperAdmin actions in a signed-off role-action matrix.
4. Map source migrations to deployment provenance without assuming that a repository file was applied.
5. Only after the owner separately reconfirms the exact Staging project, synthetic-only status, test cases, time window, operator/reviewer, and explicit permission may read-only live evidence collection or tests be considered. Do not inspect identities or PII.
6. Treat remediation/configuration changes as a separate approval item. No SQL changes are proposed for automatic application by this milestone.

## 6. Security boundary and gate

- Production project ref `kpqvmfmcbhqdkhukknfk`: **EXCLUDED — DO NOT ACCESS**.
- Staging project ref `nacgwurchpnqdjrnmbaj`: not accessed; synthetic-only assurance and scoped authorization remain unconfirmed.
- No database writes, migrations, Auth/account changes, provisioning, secrets retrieval, deployment, merge, publishing, or active security tests were performed.
- No identities or PII were inspected.
- No test, build, lint, or type-check result is claimed.

**Security gate: NO-GO / SECURITY HOLD.** This milestone is a source traceability review only. Missing, blocked, or untested evidence is not a pass.

## 7. Next milestone

**M31.4.101 — Role/Privilege Evidence Provenance & CMS Permission Matrix Consolidation**

Continue repository-only review to locate the authoritative role schema/helper definition and reconcile CMS policy predicates across all available SQL artifacts. If source is absent, preserve the explicit UNKNOWN state and produce a decision package; do not infer deployed behavior or modify configuration.
