-- Assertions intended for disposable database after candidate execution.
DO $$
DECLARE v_def text; v_config text[]; v_acl text[];
BEGIN
 SELECT pg_get_functiondef(p.oid),p.proconfig,p.proacl
 INTO v_def,v_config,v_acl
 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
 WHERE n.nspname='private' AND p.proname='audit_subscription_change';
 IF v_def IS NULL OR NOT ('search_path=' IN v_config) THEN
   RAISE EXCEPTION 'audit function must have empty search_path';
 END IF;
 IF v_def LIKE '%to_jsonb(old)%' OR v_def LIKE '%to_jsonb(new)%' THEN
   RAISE EXCEPTION 'audit payload must not serialize complete rows';
 END IF;
 SELECT pg_get_functiondef(p.oid),p.proconfig
 INTO v_def,v_config
 FROM pg_proc p JOIN pg_namespace n ON n.oid=p.pronamespace
 WHERE n.nspname='public' AND p.proname='guard_vocabulary_publish';
 IF v_def IS NULL OR NOT ('search_path=' IN v_config) THEN
   RAISE EXCEPTION 'publish guard must have empty search_path';
 END IF;
 IF v_def NOT LIKE '%IS DISTINCT FROM%approved%' THEN
   RAISE EXCEPTION 'publish guard must reject NULL/non-approved review status';
 END IF;
END $$;
