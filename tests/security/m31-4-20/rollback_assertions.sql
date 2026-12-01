DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM pg_trigger WHERE tgname='vocabulary_publish_guard' AND pg_get_triggerdef(oid) ILIKE '%UPDATE OF is_published%') THEN RAISE EXCEPTION 'rollback did not restore update-only trigger'; END IF;
 IF has_function_privilege('anon','public.guard_vocabulary_publish()','EXECUTE') IS FALSE THEN RAISE EXCEPTION 'rollback ACL not restored'; END IF;
END $$;
