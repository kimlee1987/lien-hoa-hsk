# M31.4.15 — Indirect Dependency Inventory (Static)

**Scope reviewed:** test branch source tree at commit `d592075bfba62caf326b213354f028bf2c30c55e`, application routes, Supabase server/client helpers, migration SQL, draft SQL, role/RLS artifacts, and M31.4.13 candidate SQL.

## Findings
### API routes / server actions / Supabase server client
- Tree contains only `app/auth/callback/route.ts` as an API route; no app/api routes were found in the reviewed tree.
- Server helper `lib/supabase/server.ts` constructs SSR client using public URL and anon key, cookie session; no service-role credential is present.
- Auth callback exchanges code for session and uses a redirect guard: next must start with single slash and not double slash.
- No server action files were found in the reviewed tree.
- No Edge Function source directory was found in this repository snapshot.

### RPC / SQL functions
- No direct frontend `.rpc()` call was observed in reviewed app pages/components.
- SQL role helper `private.is_superadmin()` exists in the SuperAdmin RLS artifact; it is SECURITY DEFINER with empty search_path, and EXECUTE is granted to authenticated in that artifact.
- No other application RPC function definitions were identified in the SQL files reviewed. This is not proof that the live Supabase database has no functions; live catalog inventory remains outstanding.

### Triggers / views / Storage
- No trigger definitions or CREATE VIEW statements identified in the migration SQL reviewed.
- No Storage client calls or Storage policy artifacts identified in this repository snapshot.
- Seed migrations perform INSERT/SELECT into public curriculum and Hanzi tables; these are deployment/seed paths, not browser runtime calls.
- Draft HSK 1.17.3 SQL proposes quiz_attempts and related policies, but is explicitly draft and not a current grant dependency.

## Risk / unresolved
- Static tree review does not prove absence of live-only RPCs, triggers, views, policies, Storage buckets, Edge Functions, or external integrations.
- Need read-only live catalog export for routines, triggers, views, grants, policies, and Storage buckets/policies before grant candidate can be finalized.
- M31.4.13 candidate authenticated CRUD on public CMS tables and Hanzi reference tables is broader than observed direct client call sites for some tables. No changes applied; the candidate remains review-only.

## Status
- Repository indirect dependency scan: **PARTIAL PASS** (snapshot scan complete, live dependencies not reconciled).
- Live dependency inventory: **OPEN**.
- Production/Main: **UNCHANGED**.
