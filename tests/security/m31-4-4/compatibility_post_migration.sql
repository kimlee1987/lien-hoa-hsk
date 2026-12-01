-- M31.4.7 post-migration compatibility assertions, disposable CI only.
DO $$
DECLARE missing text; unexpected_editor_delete text; anon_policy_count int;
BEGIN
 SELECT string_agg(table_name||':'||policy_name,', ') INTO missing FROM (VALUES
 ('vocabulary','cms vocabulary insert'),('vocabulary','cms vocabulary update'),('vocabulary','cms vocabulary read'),('vocabulary','cms vocabulary delete admin'),
 ('grammar_points','cms grammar insert'),('grammar_points','cms grammar update'),('grammar_points','cms grammar read'),('grammar_points','cms grammar delete admin'),
 ('hsk_levels','cms levels insert'),('hsk_levels','cms levels update'),('hsk_levels','cms levels read'),('hsk_levels','cms levels delete admin'),
 ('units','cms units insert'),('units','cms units update'),('units','cms units read'),('units','cms units delete admin'),
 ('lessons','cms lessons insert'),('lessons','cms lessons update'),('lessons','cms lessons read'),('lessons','cms lessons delete admin'),
 ('lesson_activities','cms activities insert'),('lesson_activities','cms activities update'),('lesson_activities','cms activities read'),('lesson_activities','cms activities delete admin'),
 ('curriculum_versions','cms content insert'),('curriculum_versions','cms content update'),('curriculum_versions','cms content read'),('curriculum_versions','cms content delete admin'),
 ('hanzi_character_catalog','catalog delete admin'),('hanzi_radicals','radicals delete admin'),('hanzi_vocabulary_character_map','character map delete admin'),
 ('hanzi_character_catalog','catalog insert editors'),('hanzi_character_catalog','catalog update editors'),
 ('hanzi_radicals','radicals insert editors'),('hanzi_radicals','radicals update editors'),
 ('hanzi_vocabulary_character_map','character map insert editors'),('hanzi_vocabulary_character_map','character map update editors')
 ) v(table_name,policy_name)
 WHERE NOT EXISTS(SELECT 1 FROM pg_policies p WHERE p.schemaname='public' AND p.tablename=v.table_name AND p.policyname=v.policy_name);
 IF missing IS NOT NULL THEN RAISE EXCEPTION 'Exact migration policies missing: %',missing; END IF;
 SELECT string_agg(tablename||':'||policyname,', ') INTO unexpected_editor_delete FROM pg_policies
 WHERE schemaname='public' AND tablename IN('hanzi_character_catalog','hanzi_radicals','hanzi_vocabulary_character_map')
 AND cmd='DELETE' AND policyname LIKE '%delete editors%';
 IF unexpected_editor_delete IS NOT NULL THEN RAISE EXCEPTION 'Permissive Editor DELETE policy remains: %',unexpected_editor_delete; END IF;
 SELECT count(*) INTO anon_policy_count FROM pg_policies WHERE schemaname='public' AND roles @> ARRAY['anon']::name[]
 AND tablename IN('vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities','curriculum_versions')
 AND policyname LIKE 'published % readable';
 IF anon_policy_count<>7 THEN RAISE EXCEPTION 'Expected 7 public published-content SELECT policies to remain; got %',anon_policy_count; END IF;
 RAISE NOTICE 'M31.4.7 post-migration policy compatibility PASS';
END $$;
