-- DRAFT ONLY: Production function/trigger definitions, catalog-exported 2026-12-01.
-- Review SECURITY DEFINER, search_path, grants, and trigger behavior before applying.
-- Not yet tested on Staging.

create schema if not exists private;

-- Staging privacy-minimized audit: intentionally does not log provider_reference or full row JSON.
CREATE OR REPLACE FUNCTION private.audit_subscription_change()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
  insert into public.subscription_events(subscription_id,user_id,actor_id,event_type,details)
  values (
    new.id,
    new.user_id,
    auth.uid(),
    case when tg_op='INSERT' then 'created' else 'updated' end,
    jsonb_build_object(
      'old', case when tg_op='INSERT' then null else jsonb_build_object(
        'plan_code', old.plan_code, 'status', old.status,
        'starts_at', old.starts_at, 'ends_at', old.ends_at
      ) end,
      'new', jsonb_build_object(
        'plan_code', new.plan_code, 'status', new.status,
        'starts_at', new.starts_at, 'ends_at', new.ends_at
      )
    )
  );
  return new;
end;
$function$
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
$function$


CREATE OR REPLACE FUNCTION private.is_superadmin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from public.user_roles
    where user_id=(select auth.uid()) and role='superadmin'
  );
$function$


CREATE OR REPLACE FUNCTION public.guard_vocabulary_publish()
 RETURNS trigger
 LANGUAGE plpgsql
AS $function$
BEGIN
  IF NEW.is_published = true AND (OLD.is_published IS DISTINCT FROM true) THEN
    IF NEW.review_status <> 'approved' THEN
      RAISE EXCEPTION 'Cannot publish: review_status must be approved';
    END IF;
    IF NEW.source_verified IS NOT true THEN
      RAISE EXCEPTION 'Cannot publish: source must be verified';
    END IF;
    IF btrim(COALESCE(NEW.hanzi,'')) = '' OR btrim(COALESCE(NEW.pinyin,'')) = '' OR btrim(COALESCE(NEW.meaning_vi,'')) = '' THEN
      RAISE EXCEPTION 'Cannot publish: Hanzi, Pinyin and Vietnamese meaning are required';
    END IF;
  END IF;
  RETURN NEW;
END;
$function$


CREATE TRIGGER subscription_change_audit AFTER INSERT OR UPDATE ON user_subscriptions FOR EACH ROW EXECUTE FUNCTION private.audit_subscription_change();

CREATE TRIGGER vocabulary_publish_guard BEFORE UPDATE OF is_published ON vocabulary FOR EACH ROW EXECUTE FUNCTION guard_vocabulary_publish();

-- Do not apply until reviewed and combined with schema, policy, grants and dependencies.
