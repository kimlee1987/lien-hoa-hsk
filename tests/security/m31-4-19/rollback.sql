-- Rollback candidate only in disposable test environment.
-- Restores reviewed live definitions as observed at M31.4.18 (not a general migration).
CREATE OR REPLACE FUNCTION private.audit_subscription_change()
RETURNS trigger
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path TO 'pg_catalog', 'public'
AS $function$
begin
  insert into public.subscription_events(subscription_id,user_id,actor_id,event_type,details)
  values (
    coalesce(new.id,old.id), coalesce(new.user_id,old.user_id), auth.uid(),
    case when tg_op='INSERT' then 'created' else 'updated' end,
    jsonb_build_object(
      'old', case when tg_op='INSERT' then null else to_jsonb(old) end,
      'new', case when tg_op='DELETE' then null else to_jsonb(new) end
    )
  );
  return coalesce(new,old);
end;
$function$;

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
$function$;

-- Restore observed M31.4.18 EXECUTE ACL for the vocabulary guard.
GRANT EXECUTE ON FUNCTION public.guard_vocabulary_publish() TO PUBLIC, anon, authenticated, service_role;
