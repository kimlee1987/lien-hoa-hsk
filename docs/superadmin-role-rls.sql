-- Super Admin role and user_roles RLS policies.
-- Applied remotely to Supabase project kpqvmfmcbhqdkhukknfk through migrations:
--   superadmin_role_and_rls
--   superadmin_rls_helper
-- Re-run-safe for role CHECK and named policies.

do $$
declare c record;
begin
  for c in
    select conname from pg_constraint
    where conrelid='public.user_roles'::regclass
      and contype='c'
      and pg_get_constraintdef(oid) ilike '%role%'
  loop
    execute format('alter table public.user_roles drop constraint %I', c.conname);
  end loop;
end $$;
alter table public.user_roles
  add constraint user_roles_role_check
  check (role = any (array['admin','editor','teacher','superadmin']::text[]));

create schema if not exists private;
revoke all on schema private from public, anon;
grant usage on schema private to authenticated;
create or replace function private.is_superadmin()
returns boolean language sql stable security definer set search_path=''
as $$
  select exists (select 1 from public.user_roles
    where user_id=(select auth.uid()) and role='superadmin');
$$;
revoke all on function private.is_superadmin() from public, anon;
grant execute on function private.is_superadmin() to authenticated;

drop policy if exists "user roles superadmin read all" on public.user_roles;
create policy "user roles superadmin read all"
on public.user_roles for select to authenticated
using (private.is_superadmin());

drop policy if exists "user roles superadmin insert" on public.user_roles;
create policy "user roles superadmin insert"
on public.user_roles for insert to authenticated
with check (private.is_superadmin());

drop policy if exists "user roles superadmin delete non superadmin" on public.user_roles;
create policy "user roles superadmin delete non superadmin"
on public.user_roles for delete to authenticated
using (private.is_superadmin() and role <> 'superadmin' and user_id <> (select auth.uid()));

grant select, insert, delete on public.user_roles to authenticated;
