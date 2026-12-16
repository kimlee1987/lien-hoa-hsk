# M31.4.105 — SuperAdmin Role-Grant Governance & Cross-Policy Composition Review

**Status:** PARTIAL PASS — branch-pinned static source review only. No runtime/database state was queried.
**Repository:** `kimlee1987/lien-hoa-hsk`
**Branch:** `test/m31-4-4-rls-isolated`
**Baseline commit:** `450644907f0c0e13e42ef5bb9b757039f9d50c54`
**Prior milestone:** M31.4.104
**Scope:** Recursive Git tree (374 entries, `truncated=false`), selected role-management UI, guard/layout, helper SQL and CMS policy migrations. Documentation-only.

## 1. Branch and evidence verification

The security branch ref resolved to baseline commit `450644907f0c0e13e42ef5bb9b757039f9d50c54`. Its parent is M31.4.103's commit `c817185dc0ddd583a79cbce3267cf1fc10293152`? **Correction:** M31.4.104's commit parent is `c817185dc0ddd583a79cbce3267cf1fc10293152`; M31.4.104 itself is the baseline used here.

The recursive tree returned 374 entries with `truncated=false`.

Branch-pinned source artifacts reviewed:

| Path | Blob SHA |
|---|---|
| `app/superadmin/users/page.tsx` | `4cf5689a186bc3712dd73b48894077f05dbde1cf` |
| `components/SuperAdminGuard.tsx` | `0bd68f4fcc64a713f91eff144db257fc76f566ba` |
| `app/superadmin/layout.tsx` | `e40e35db687bdcd88db6797ee082dbf89dd4708a` |
| `app/admin/users/page.tsx` | `f9fbe2e965b4bdaf1f8058aaee1f4702458bc843` |
| `docs/superadmin-role-rls.sql` | `c80c358768e7b5a0ee913cfb817f627620b0d9a9` |
| `supabase/migrations/20261201_rls_select_policy_consolidation.sql` | `c44443d505ed02730c0039105cf2735a3306edce` |
| `supabase/migrations/20261201_editor_draft_admin_publish.sql` | `c06c6c87cbb4830a0e1ac8f79f18cb4eec101548` |

This is a scoped source review, not an assertion that every role-related source or deployed policy has been exhaustively verified.

## 2. Role-management UI observations

The SuperAdmin users page uses the browser Supabase client and directly reads `user_roles`.

The `add()` path:
- accepts a user UUID and one of `admin`, `editor`, `teacher`, `superadmin`;
- for `superadmin`, presents a browser `window.confirm`;
- constructs two rows for that choice: `superadmin` and `admin`;
- submits both through `user_roles.upsert(..., { onConflict: "user_id,role", ignoreDuplicates: true })`.

The confirmation dialog is a user-interface confirmation, not an independent authorization boundary or a second-person approval.

The `remove()` path blocks removal of a SuperAdmin in the UI, blocks self-removal, and blocks removal of the paired Admin role when the same user also has SuperAdmin. Other role removals are issued through a direct browser-client DELETE.

The UI's restrictions improve operator guidance but cannot substitute for database-side authorization. A modified client can bypass presentation checks; the effective database policy set must independently enforce the approved role lifecycle.

## 3. Cross-check against the located SQL artifact

The reviewed `docs/superadmin-role-rls.sql` artifact:
- allows the role CHECK constraint values `admin`, `editor`, `teacher`, `superadmin`;
- defines `private.is_superadmin()` as SECURITY DEFINER, STABLE, with empty search_path;
- defines an INSERT policy whose WITH CHECK tests whether the caller is SuperAdmin, but does not constrain the inserted row's `role` value;
- defines a DELETE policy excluding rows with role `superadmin` and excluding the caller's own row;
- grants SELECT, INSERT and DELETE to authenticated, with no UPDATE grant shown in this artifact.

Static composition concern: PostgreSQL permissive RLS policies combine with OR when multiple applicable permissive policies exist. The SELECT consolidation migration also defines a self-or-SuperAdmin policy for `user_roles`. The effective result depends on the complete policy set, command, role, and grants; this source review does not calculate or verify deployed effective privileges.

The UI creates a SuperAdmin row together with an Admin row, but the reviewed INSERT policy does not require that pair or limit the target role to a pre-approved transition. This is a governance gap in the reviewed design, not evidence that an unauthorized live change occurred.

## 4. Guard and server-boundary observations

`components/SuperAdminGuard.tsx` calls `auth.getUser()`, reads the caller's `user_roles` rows through the browser client, and conditionally renders the portal. `app/superadmin/layout.tsx` wraps the portal with this guard.

This is a client-side navigation/rendering gate. It is not proof of server-side authorization for any privileged operation. The role-management page itself performs direct browser-client database operations; database grants and RLS are therefore critical enforcement boundaries.

The reviewed `app/admin/users/page.tsx` is a learning-module placeholder and says role administration belongs in the SuperAdmin portal. This does not establish that all other server routes or actions are protected; that requires a separately scoped exhaustive route/action inventory.

## 5. Governance decision matrix — owner decision required

| Decision | Current evidence | Required owner decision |
|---|---|---|
| Who may nominate a new SuperAdmin? | UI permits an existing SuperAdmin to submit the role | Define authorized requester and eligibility |
| Who approves a SuperAdmin grant? | Browser confirmation only in reviewed UI | Require independent approver / documented break-glass process |
| May a SuperAdmin create another SuperAdmin directly? | Reviewed INSERT predicate does not constrain target role | Explicitly approve or prohibit; do not infer |
| Must SuperAdmin also hold Admin? | UI inserts both rows | Decide whether this is a compatibility invariant or redundant privilege |
| Who may revoke SuperAdmin? | UI refuses; SQL DELETE policy excludes SuperAdmin rows | Define controlled revocation and recovery owner |
| May a SuperAdmin edit role assignments? | No UPDATE policy/grant shown in reviewed helper artifact | Decide whether UPDATE is prohibited or separately governed |
| What is the authoritative role-change audit record? | No authoritative audit evidence established by reviewed files | Define immutable audit evidence, actor, approver, reason, timestamp and target |

No policy choice is made by this document.

## 6. Required evidence before any remediation or acceptance

1. Owner-approved role/action matrix and SuperAdmin lifecycle decision.
2. Complete branch-pinned inventory of every policy on `user_roles`, including command, role target, permissive/restrictive mode, USING and WITH CHECK.
3. Table DDL, constraints, indexes, ownership, RLS and FORCE RLS source provenance.
4. Function definition, owner, dependencies, SECURITY mode, search_path and EXECUTE privilege provenance.
5. Server route/action inventory for privileged role mutations.
6. Approved migration source and evidence tying it to a specific environment without querying Production under this workstream.
7. Separate scoped authorization before any Staging verification or test execution; synthetic-only assurance must first be confirmed.

## 7. Security boundaries and gate

- Production project ref `kpqvmfmcbhqdkhukknfk` was not accessed or queried.
- Staging project ref `nacgwurchpnqdjrnmbaj` was not accessed or queried; synthetic-only assurance remains unconfirmed.
- No identity/PII was inspected.
- No SQL was executed; no migration, database write, Auth/account change, provisioning, secrets retrieval, deployment, merge, active security test, or remediation/configuration change occurred.

**Security gate: NO-GO / SECURITY HOLD.** Static source review is not proof of effective RLS, runtime authorization, or security acceptance.

## 8. Next milestone

**M31.4.106 — Role Schema / Constraint / Index Provenance & Privileged Mutation Route Inventory**

Continue repository-only review of the source that creates `user_roles`, its constraints/indexes and all relevant API routes/server actions. Record exact paths and blob SHAs; distinguish missing source from unreviewed source. Do not execute SQL or access live environments.
