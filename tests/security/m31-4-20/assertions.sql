DO $$ DECLARE c text; cfg text[]; acl text[]; BEGIN
 SELECT pg_get_functiondef(p.oid),p.proconfig,p.proacl INTO c,cfg,acl FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='private' AND p.proname='audit_subscription_change';
 IF cfg IS NULL OR NOT ('search_path=""'=ANY(cfg)) THEN RAISE EXCEPTION 'audit search_path is not empty'; END IF;
 IF c ILIKE '%to_jsonb(old)%' OR c ILIKE '%to_jsonb(new)%' THEN RAISE EXCEPTION 'full row serialization detected'; END IF;
 IF has_function_privilege('anon','private.audit_subscription_change()','EXECUTE') OR has_function_privilege('authenticated','private.audit_subscription_change()','EXECUTE') THEN RAISE EXCEPTION 'API role can execute audit function directly'; END IF;
 SELECT pg_get_functiondef(p.oid),p.proconfig INTO c,cfg FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace WHERE n.nspname='public' AND p.proname='guard_vocabulary_publish';
 IF cfg IS NULL OR NOT ('search_path=""'=ANY(cfg)) THEN RAISE EXCEPTION 'publish guard search_path not empty'; END IF;
 IF NOT EXISTS(SELECT 1 FROM pg_trigger WHERE tgname='vocabulary_publish_guard' AND pg_get_triggerdef(oid) ILIKE '%INSERT OR UPDATE%') THEN RAISE EXCEPTION 'publish guard trigger not INSERT+UPDATE'; END IF;
 IF has_function_privilege('anon','public.guard_vocabulary_publish()','EXECUTE') OR has_function_privilege('authenticated','public.guard_vocabulary_publish()','EXECUTE') THEN RAISE EXCEPTION 'API role can execute guard directly'; END IF;
END $$;
