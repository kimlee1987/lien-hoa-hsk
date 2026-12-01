-- Subscription activation and renewal for Liên Hoa HSK
-- Plans: free, 3m, 6m, 9m, 12m. Admin activation is Super Admin only.
alter table public.user_subscriptions
  add column if not exists activated_by uuid references auth.users(id) on delete set null,
  add column if not exists activation_note text;

alter table public.user_subscriptions
  drop constraint if exists user_subscriptions_status_check;
alter table public.user_subscriptions
  add constraint user_subscriptions_status_check
  check (status = any (array['active','expired','cancelled','pending','suspended']));

alter table public.user_subscriptions
  drop constraint if exists user_subscriptions_plan_code_check;
alter table public.user_subscriptions
  add constraint user_subscriptions_plan_code_check
  check (plan_code = any (array['free','3m','6m','9m','12m']));

create index if not exists user_subscriptions_user_status_idx
  on public.user_subscriptions(user_id,status);
create index if not exists user_subscriptions_expiry_idx
  on public.user_subscriptions(ends_at)
  where status in ('active','pending');

create unique index if not exists user_subscriptions_one_active_per_user_idx
  on public.user_subscriptions(user_id)
  where status='active';

create table if not exists public.subscription_events (
  id uuid primary key default gen_random_uuid(),
  subscription_id uuid references public.user_subscriptions(id) on delete set null,
  user_id uuid not null references auth.users(id) on delete cascade,
  actor_id uuid references auth.users(id) on delete set null,
  event_type text not null check (event_type in ('created','updated')),
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
alter table public.subscription_events enable row level security;

drop policy if exists "subscription events own read" on public.subscription_events;
create policy "subscription events own read"
  on public.subscription_events for select to authenticated
  using ((select auth.uid()) = user_id);

drop policy if exists "subscription events superadmin read" on public.subscription_events;
create policy "subscription events superadmin read"
  on public.subscription_events for select to authenticated
  using (private.is_superadmin());

drop policy if exists "subscription superadmin read" on public.user_subscriptions;
create policy "subscription superadmin read"
  on public.user_subscriptions for select to authenticated
  using (private.is_superadmin());

drop policy if exists "subscription superadmin insert" on public.user_subscriptions;
create policy "subscription superadmin insert"
  on public.user_subscriptions for insert to authenticated
  with check (private.is_superadmin());

drop policy if exists "subscription superadmin update" on public.user_subscriptions;
create policy "subscription superadmin update"
  on public.user_subscriptions for update to authenticated
  using (private.is_superadmin())
  with check (private.is_superadmin());

create or replace function private.audit_subscription_change()
returns trigger
language plpgsql
security definer
set search_path = pg_catalog, public
as $$
begin
  insert into public.subscription_events(subscription_id,user_id,actor_id,event_type,details)
  values (
    coalesce(new.id,old.id),
    coalesce(new.user_id,old.user_id),
    auth.uid(),
    case when tg_op='INSERT' then 'created' else 'updated' end,
    jsonb_build_object(
      'old', case when tg_op='INSERT' then null else to_jsonb(old) end,
      'new', case when tg_op='DELETE' then null else to_jsonb(new) end
    )
  );
  return coalesce(new,old);
end;
$$;
revoke all on function private.audit_subscription_change() from public;

drop trigger if exists subscription_change_audit on public.user_subscriptions;
create trigger subscription_change_audit
  after insert or update on public.user_subscriptions
  for each row execute function private.audit_subscription_change();

grant select on public.user_subscriptions to authenticated;
grant insert,update on public.user_subscriptions to authenticated;
grant select on public.subscription_events to authenticated;
