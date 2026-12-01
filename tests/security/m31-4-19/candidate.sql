-- M31.4.19 candidate only. Apply ONLY in a disposable Supabase/Postgres test environment.
-- Do not execute against Main/Production.
CREATE OR REPLACE FUNCTION private.audit_subscription_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $function$
BEGIN
  INSERT INTO public.subscription_events
    (subscription_id, user_id, actor_id, event_type, details)
  VALUES (
    COALESCE(NEW.id, OLD.id),
    COALESCE(NEW.user_id, OLD.user_id),
    auth.uid(),
    CASE WHEN TG_OP = 'INSERT' THEN 'created' ELSE 'updated' END,
    jsonb_build_object(
      'old', CASE WHEN TG_OP = 'INSERT' THEN NULL ELSE jsonb_build_object(
        'plan_code', OLD.plan_code, 'status', OLD.status,
        'starts_at', OLD.starts_at, 'ends_at', OLD.ends_at,
        'provider', OLD.provider
      ) END,
      'new', CASE WHEN TG_OP = 'DELETE' THEN NULL ELSE jsonb_build_object(
        'plan_code', NEW.plan_code, 'status', NEW.status,
        'starts_at', NEW.starts_at, 'ends_at', NEW.ends_at,
        'provider', NEW.provider
      ) END
    )
  );
  RETURN COALESCE(NEW, OLD);
END;
$function$;

-- Trigger function execution is normally implicit at trigger execution.
-- Explicitly remove callable privileges from API roles/public for defense-in-depth.
REVOKE ALL ON FUNCTION private.audit_subscription_change() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION private.audit_subscription_change() TO postgres;

CREATE OR REPLACE FUNCTION public.guard_vocabulary_publish()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = ''
AS $function$
BEGIN
  IF NEW.is_published IS TRUE AND (OLD.is_published IS DISTINCT FROM TRUE) THEN
    IF NEW.review_status IS DISTINCT FROM 'approved' THEN
      RAISE EXCEPTION 'Cannot publish: review_status must be approved';
    END IF;
    IF NEW.source_verified IS NOT TRUE THEN
      RAISE EXCEPTION 'Cannot publish: source must be verified';
    END IF;
    IF pg_catalog.btrim(COALESCE(NEW.hanzi,'')) = ''
       OR pg_catalog.btrim(COALESCE(NEW.pinyin,'')) = ''
       OR pg_catalog.btrim(COALESCE(NEW.meaning_vi,'')) = '' THEN
      RAISE EXCEPTION 'Cannot publish: Hanzi, Pinyin and Vietnamese meaning are required';
    END IF;
  END IF;
  RETURN NEW;
END;
$function$;

REVOKE ALL ON FUNCTION public.guard_vocabulary_publish() FROM PUBLIC, anon, authenticated, service_role;
GRANT EXECUTE ON FUNCTION public.guard_vocabulary_publish() TO postgres;
