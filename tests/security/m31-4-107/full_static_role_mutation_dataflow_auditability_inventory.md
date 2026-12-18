# M31.4.107 — Full Static Role-Mutation Dataflow & Auditability Inventory

**Status:** PARTIAL PASS — branch-pinned, repository-only static review. No runtime checks, SQL execution, database access, identity lookup, or tests.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Reviewed branch head:** `cb0dafd628bba968e200dfa35c0e5d38c39a654f`
**Parent of reviewed head:** `cbc082f068bebd73ac2bb223d7bfd24a3bd6277a`
**Tree:** `d42d03674bae6722339595a12490d79b07a7a4d5` — 378 entries, recursive response not truncated.
**Prior milestone:** M31.4.106
**Scope:** Static review of role-management UI, guards, audit/security placeholders, setup guidance, bootstrap template, and recursive path inventory for route/action/SQL artifacts.

## 1. Branch and source provenance

The security branch resolves to `cb0dafd628bba968e200dfa35c0e5d38c39a654f`. The commit is the M31.4.106 documentation commit and has parent `cbc082f068bebd73ac2bb223d7bfd24a3bd6277a`. Its GitHub verification metadata reports unsigned; read-back integrity does not establish author signature authenticity.

The recursive tree contains 378 entries and reports `truncated=false`. This is a complete path inventory for that tree snapshot, not proof that every code path was semantically inspected.

## 2. Role-mutation dataflow

### A. SuperAdmin Users UI

Source: `app/superadmin/users/page.tsx`
Blob SHA: `4cf5689a186bc3712dd73b48894077f05dbde1cf`

Observed static flow:

1. The client page creates a browser Supabase client via `@/lib/supabase/client`.
2. It reads the current user with `auth.getUser()`.
3. It selects role rows from `public.user_roles`.
4. Grant action accepts a user UUID and selected role.
5. Selecting `superadmin` triggers a browser `window.confirm`; the code then submits both `superadmin` and `admin` rows using browser-client `upsert` with conflict target `user_id,role`.
6. Ordinary role removal uses browser-client `delete()` filtered by user ID and role.
7. UI code blocks direct SuperAdmin deletion, self-removal, and removal of the paired Admin row for a SuperAdmin account.

**Boundary:** These are client-side behavior observations only. Browser confirmation and client-side restrictions are not independent approval, server authorization, or database enforcement. Effective permission depends on all applicable deployed grants, RLS policies, functions, and alternate mutation paths.

### B. Admin Users page

Source: `app/admin/users/page.tsx`
Blob SHA: `f9fbe2e965b4bdaf1f8058aaee1f4702458bc843`

The page renders a learning-module guidance view inside `AdminGuard`; it directs role operations to the SuperAdmin portal and does not itself issue a `user_roles` mutation in the fetched source.

### C. Bootstrap/setup artifacts

- `app/admin/setup/page.tsx`, blob `75767e1737c3601f31166c83aae493084b68cd4a`: renders a copyable SQL template that targets a fixed, explicitly enumerated set of account identifiers and proposes granting `superadmin` plus `admin` to verified accounts. The identifiers are intentionally not reproduced in this report. This artifact is privileged operational guidance and must not be executed under the current authorization boundary.
- `supabase/bootstrap-admin-template.sql`, blob `9b29600543f2a228874a241f7fab411c29b13a78`: commented placeholder-only INSERT template; not executable as committed because the statement is commented and contains a replacement placeholder.

Neither artifact proves that the SQL was run or that any account currently has a role.

## 3. Guards and authorization boundary

| Source | Blob SHA | Static behavior | Limitation |
|---|---|---|---|
| `components/SuperAdminGuard.tsx` | `0bd68f4fcc64a713f91eff144db257fc76f566ba` | Browser client checks authenticated user and reads own role rows; renders portal only when `superadmin` appears | Client-side gate; not server authorization |
| `components/AdminGuard.tsx` | `44e9d167961540e0ec7fb857e79d7114aaf88c3d` | Browser client checks for `admin`, `editor`, or `superadmin` | Client-side gate; not server authorization |

The recursive tree path inventory found one conventional Next.js route handler: `app/auth/callback/route.ts`. No file with a conventional `actions.ts`, `action.ts`, or server-action filename pattern was present in the path list. This naming/path check does not exclude inline server actions, RPC calls, indirect helpers, or handlers whose names do not match the pattern.

## 4. Auditability inventory

- `app/superadmin/audit/page.tsx`, blob `de3e84691c26db57556c6434268aafd9fcaa2c53`, explicitly states that the audit table and event recorder are not connected and that the page does not create sample log data.
- The UI describes intended categories for admin actions, content changes, security events, and system activity, but these are presentation placeholders rather than evidence of an implemented audit backend.
- `app/superadmin/security/page.tsx`, blob `90753993215dc4314b686d2a5ff47998b1192fc3`, presents configured-baseline claims about portal/RLS controls. Those labels are not independent evidence of deployed authorization.
- `app/superadmin/settings/page.tsx`, blob `b70189f03d68efdf2c3d93294374a35d6f59343c`, states that settings APIs are not connected.

No immutable role-change audit record, independent approver field, request/reason binding, correlation ID, or tamper-evident event chain was established by these reviewed UI artifacts.

## 5. Cross-reference with RLS evidence

M31.4.104 located `docs/superadmin-role-rls.sql`; M31.4.105 documented the governance gap; M31.4.106 documented missing authoritative table DDL in its bounded SQL inventory.

The current UI's direct browser mutations therefore remain dependent on a complete policy/grant picture. The reviewed documentation SQL's INSERT predicate did not constrain the target role value in the predicate itself. This remains a source-level concern, not proof of a successful privilege escalation or of deployed policy state.

## 6. Evidence and risk register

| ID | Finding | Evidence status | Risk / required evidence |
|---|---|---|---|
| R107-01 | SuperAdmin grant and ordinary role removal originate in browser UI | Source verified | Obtain complete authoritative server/database enforcement map |
| R107-02 | SuperAdmin grant writes paired `superadmin` and `admin` rows | Source verified | Owner decision on role inheritance and approved grant workflow |
| R107-03 | Confirmation is browser-only | Source verified | Independent approval requirement remains undecided |
| R107-04 | Direct SuperAdmin deletion is blocked by UI | Source verified | Controlled recovery/revocation path and server/database controls unknown |
| R107-05 | Setup page contains targeted privileged SQL guidance | Source verified; not executed | Retire/review operational instructions through separately approved change |
| R107-06 | Audit UI says backend recorder/table are not connected | Source verified | Audit implementation and retention evidence absent |
| R107-07 | No conventional server-action filename found in tree | Bounded path inventory | Inline actions, RPC, indirect code paths not exhaustively excluded |
| R107-08 | Client guards control presentation | Source verified | Server-side authorization and effective RLS remain unverified |

## 7. Decisions and closure criteria

Owner decisions still required before any remediation proposal is approved:

1. Whether SuperAdmin inherits Admin or receives a distinct permission set.
2. Whether SuperAdmin creation requires a second approver.
3. Who may request, approve, execute, and revoke privileged roles.
4. How emergency recovery is controlled and independently reviewed.
5. Required audit fields, retention, integrity protection, and reviewer access.
6. Whether operational setup SQL should be removed, restricted, or retained with controlled ownership.

Evidence required for closure includes authoritative role-table DDL, all applicable policies and grants, function ownership/security attributes, complete mutation call graph, server/database enforcement proof, audit design/implementation evidence, and owner-approved role semantics.

## 8. Security boundary and gate

**NO-GO / SECURITY HOLD.**

No access to Production project `kpqvmfmcbhqdkhukknfk` or Staging project `nacgwurchpnqdjrnmbaj` was performed. No identities or PII were queried. No SQL, migration, database write, Auth/account change, provisioning, secret retrieval, deployment, merge, publishing, active test, or remediation was performed.

Staging synthetic-only assurance remains unconfirmed. Any live read or test remains blocked pending exact project reconfirmation, synthetic-only assurance, testcase scope, time window, operator, reviewer, and explicit scoped authorization. Remediation/configuration changes require separate approval.

## 9. Next milestone

**M31.4.108 — Server/Database Enforcement Completeness & Audit Control Evidence Matrix**

Continue repository-only work: inspect the remaining server/data-access modules and policy artifacts, map each role mutation to its enforcement layer, distinguish actual audit implementation from UI placeholders, and maintain bounded negative findings. Do not execute SQL or inspect live environments.
