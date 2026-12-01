-- M31.4.5 harness bootstrap assertion (run after setup_disposable_pg.sql)
DO $$
DECLARE
  scoped_tables integer;
  rls_enabled integer;
BEGIN
  SELECT count(*) INTO scoped_tables FROM pg_tables WHERE schemaname='public'
    AND tablename IN ('vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities','curriculum_versions','hanzi_character_catalog','hanzi_radicals','hanzi_vocabulary_character_map');
  SELECT count(*) INTO rls_enabled FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
    WHERE n.nspname='public' AND c.relname IN ('vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities','curriculum_versions','hanzi_character_catalog','hanzi_radicals','hanzi_vocabulary_character_map') AND c.relrowsecurity;
  IF scoped_tables <> 10 OR rls_enabled <> 10 THEN
    RAISE EXCEPTION 'Harness bootstrap FAIL: tables %, RLS enabled %', scoped_tables, rls_enabled;
  END IF;
  RAISE NOTICE 'Harness bootstrap PASS';
END $$;
