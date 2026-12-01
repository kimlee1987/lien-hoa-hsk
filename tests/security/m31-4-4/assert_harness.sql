-- M31.4.7 schema compatibility preflight against repository-shaped disposable database.
DO $$
DECLARE scoped_tables integer; rls_enabled integer; missing_cols text; missing_baseline text;
BEGIN
 SELECT count(*) INTO scoped_tables FROM pg_tables WHERE schemaname='public' AND tablename IN
 ('vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities','curriculum_versions','hanzi_character_catalog','hanzi_radicals','hanzi_vocabulary_character_map');
 SELECT count(*) INTO rls_enabled FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace
 WHERE n.nspname='public' AND c.relname IN
 ('vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities','curriculum_versions','hanzi_character_catalog','hanzi_radicals','hanzi_vocabulary_character_map') AND c.relrowsecurity;
 IF scoped_tables<>10 OR rls_enabled<>10 THEN RAISE EXCEPTION 'Harness table/RLS preflight failed: tables %, RLS %',scoped_tables,rls_enabled; END IF;
 -- Exact SQL references these CMS columns; Hanzi key shapes are intentionally realistic.
 IF NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='vocabulary' AND column_name='is_published')
 OR NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='curriculum_versions' AND column_name='status')
 OR NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='hanzi_character_catalog' AND column_name='character')
 OR NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='hanzi_radicals' AND column_name='radical')
 OR NOT EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema='public' AND table_name='hanzi_vocabulary_character_map' AND column_name='vocabulary_id')
 THEN RAISE EXCEPTION 'Compatibility preflight failed: expected column contract missing'; END IF;
 IF to_regprocedure('private.is_superadmin()') IS NULL OR to_regprocedure('auth.uid()') IS NULL THEN
 RAISE EXCEPTION 'Compatibility preflight failed: required auth helper absent'; END IF;
 SELECT string_agg(t||':'||p,', ') INTO missing_baseline FROM (VALUES
 ('hanzi_radicals','radicals readable'),('hanzi_character_catalog','catalog readable'),('hanzi_vocabulary_character_map','character map readable'),
 ('hanzi_radicals','radicals delete editors'),('hanzi_character_catalog','catalog delete editors'),('hanzi_vocabulary_character_map','character map delete editors'),
 ('vocabulary','published vocabulary readable'),('curriculum_versions','published curricula readable')) x(t,p)
 WHERE NOT EXISTS(SELECT 1 FROM pg_policies q WHERE q.schemaname='public' AND q.tablename=t AND q.policyname=p);
 IF missing_baseline IS NOT NULL THEN RAISE EXCEPTION 'Compatibility preflight baseline policies missing: %',missing_baseline; END IF;
 RAISE NOTICE 'M31.4.7 schema and baseline policy compatibility preflight PASS';
END $$;
