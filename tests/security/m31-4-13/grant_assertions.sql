-- Grant matrix assertions. Run as postgres in disposable CI.
DO $$
DECLARE t text; role_name text; priv text; expected_privs text[]; actual text[];
BEGIN
 -- table curriculum_versions
 -- table exam_attempts
 -- table grammar_points
 -- table hanzi_character_catalog
 -- table hanzi_radicals
 -- table hanzi_vocabulary_character_map
 -- table hanzi_writing_sessions
 -- table hsk_levels
 -- table lesson_activities
 -- table lesson_progress
 -- table lessons
 -- table subscription_events
 -- table units
 -- table user_profiles
 -- table user_roles
 -- table user_subscriptions
 -- table vocabulary
 -- table vocabulary_review_state
 IF has_table_privilege('anon','public.curriculum_versions','TRUNCATE') OR has_table_privilege('anon','public.curriculum_versions','TRIGGER') OR has_table_privilege('anon','public.curriculum_versions','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on curriculum_versions'; END IF;
 IF has_table_privilege('authenticated','public.curriculum_versions','TRUNCATE') OR has_table_privilege('authenticated','public.curriculum_versions','TRIGGER') OR has_table_privilege('authenticated','public.curriculum_versions','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on curriculum_versions'; END IF;
 IF has_table_privilege('anon','public.exam_attempts','TRUNCATE') OR has_table_privilege('anon','public.exam_attempts','TRIGGER') OR has_table_privilege('anon','public.exam_attempts','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on exam_attempts'; END IF;
 IF has_table_privilege('authenticated','public.exam_attempts','TRUNCATE') OR has_table_privilege('authenticated','public.exam_attempts','TRIGGER') OR has_table_privilege('authenticated','public.exam_attempts','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on exam_attempts'; END IF;
 IF has_table_privilege('anon','public.grammar_points','TRUNCATE') OR has_table_privilege('anon','public.grammar_points','TRIGGER') OR has_table_privilege('anon','public.grammar_points','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on grammar_points'; END IF;
 IF has_table_privilege('authenticated','public.grammar_points','TRUNCATE') OR has_table_privilege('authenticated','public.grammar_points','TRIGGER') OR has_table_privilege('authenticated','public.grammar_points','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on grammar_points'; END IF;
 IF has_table_privilege('anon','public.hanzi_character_catalog','TRUNCATE') OR has_table_privilege('anon','public.hanzi_character_catalog','TRIGGER') OR has_table_privilege('anon','public.hanzi_character_catalog','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on hanzi_character_catalog'; END IF;
 IF has_table_privilege('authenticated','public.hanzi_character_catalog','TRUNCATE') OR has_table_privilege('authenticated','public.hanzi_character_catalog','TRIGGER') OR has_table_privilege('authenticated','public.hanzi_character_catalog','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on hanzi_character_catalog'; END IF;
 IF has_table_privilege('anon','public.hanzi_radicals','TRUNCATE') OR has_table_privilege('anon','public.hanzi_radicals','TRIGGER') OR has_table_privilege('anon','public.hanzi_radicals','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on hanzi_radicals'; END IF;
 IF has_table_privilege('authenticated','public.hanzi_radicals','TRUNCATE') OR has_table_privilege('authenticated','public.hanzi_radicals','TRIGGER') OR has_table_privilege('authenticated','public.hanzi_radicals','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on hanzi_radicals'; END IF;
 IF has_table_privilege('anon','public.hanzi_vocabulary_character_map','TRUNCATE') OR has_table_privilege('anon','public.hanzi_vocabulary_character_map','TRIGGER') OR has_table_privilege('anon','public.hanzi_vocabulary_character_map','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on hanzi_vocabulary_character_map'; END IF;
 IF has_table_privilege('authenticated','public.hanzi_vocabulary_character_map','TRUNCATE') OR has_table_privilege('authenticated','public.hanzi_vocabulary_character_map','TRIGGER') OR has_table_privilege('authenticated','public.hanzi_vocabulary_character_map','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on hanzi_vocabulary_character_map'; END IF;
 IF has_table_privilege('anon','public.hanzi_writing_sessions','TRUNCATE') OR has_table_privilege('anon','public.hanzi_writing_sessions','TRIGGER') OR has_table_privilege('anon','public.hanzi_writing_sessions','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on hanzi_writing_sessions'; END IF;
 IF has_table_privilege('authenticated','public.hanzi_writing_sessions','TRUNCATE') OR has_table_privilege('authenticated','public.hanzi_writing_sessions','TRIGGER') OR has_table_privilege('authenticated','public.hanzi_writing_sessions','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on hanzi_writing_sessions'; END IF;
 IF has_table_privilege('anon','public.hsk_levels','TRUNCATE') OR has_table_privilege('anon','public.hsk_levels','TRIGGER') OR has_table_privilege('anon','public.hsk_levels','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on hsk_levels'; END IF;
 IF has_table_privilege('authenticated','public.hsk_levels','TRUNCATE') OR has_table_privilege('authenticated','public.hsk_levels','TRIGGER') OR has_table_privilege('authenticated','public.hsk_levels','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on hsk_levels'; END IF;
 IF has_table_privilege('anon','public.lesson_activities','TRUNCATE') OR has_table_privilege('anon','public.lesson_activities','TRIGGER') OR has_table_privilege('anon','public.lesson_activities','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on lesson_activities'; END IF;
 IF has_table_privilege('authenticated','public.lesson_activities','TRUNCATE') OR has_table_privilege('authenticated','public.lesson_activities','TRIGGER') OR has_table_privilege('authenticated','public.lesson_activities','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on lesson_activities'; END IF;
 IF has_table_privilege('anon','public.lesson_progress','TRUNCATE') OR has_table_privilege('anon','public.lesson_progress','TRIGGER') OR has_table_privilege('anon','public.lesson_progress','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on lesson_progress'; END IF;
 IF has_table_privilege('authenticated','public.lesson_progress','TRUNCATE') OR has_table_privilege('authenticated','public.lesson_progress','TRIGGER') OR has_table_privilege('authenticated','public.lesson_progress','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on lesson_progress'; END IF;
 IF has_table_privilege('anon','public.lessons','TRUNCATE') OR has_table_privilege('anon','public.lessons','TRIGGER') OR has_table_privilege('anon','public.lessons','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on lessons'; END IF;
 IF has_table_privilege('authenticated','public.lessons','TRUNCATE') OR has_table_privilege('authenticated','public.lessons','TRIGGER') OR has_table_privilege('authenticated','public.lessons','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on lessons'; END IF;
 IF has_table_privilege('anon','public.subscription_events','TRUNCATE') OR has_table_privilege('anon','public.subscription_events','TRIGGER') OR has_table_privilege('anon','public.subscription_events','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on subscription_events'; END IF;
 IF has_table_privilege('authenticated','public.subscription_events','TRUNCATE') OR has_table_privilege('authenticated','public.subscription_events','TRIGGER') OR has_table_privilege('authenticated','public.subscription_events','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on subscription_events'; END IF;
 IF has_table_privilege('anon','public.units','TRUNCATE') OR has_table_privilege('anon','public.units','TRIGGER') OR has_table_privilege('anon','public.units','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on units'; END IF;
 IF has_table_privilege('authenticated','public.units','TRUNCATE') OR has_table_privilege('authenticated','public.units','TRIGGER') OR has_table_privilege('authenticated','public.units','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on units'; END IF;
 IF has_table_privilege('anon','public.user_profiles','TRUNCATE') OR has_table_privilege('anon','public.user_profiles','TRIGGER') OR has_table_privilege('anon','public.user_profiles','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on user_profiles'; END IF;
 IF has_table_privilege('authenticated','public.user_profiles','TRUNCATE') OR has_table_privilege('authenticated','public.user_profiles','TRIGGER') OR has_table_privilege('authenticated','public.user_profiles','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on user_profiles'; END IF;
 IF has_table_privilege('anon','public.user_roles','TRUNCATE') OR has_table_privilege('anon','public.user_roles','TRIGGER') OR has_table_privilege('anon','public.user_roles','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on user_roles'; END IF;
 IF has_table_privilege('authenticated','public.user_roles','TRUNCATE') OR has_table_privilege('authenticated','public.user_roles','TRIGGER') OR has_table_privilege('authenticated','public.user_roles','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on user_roles'; END IF;
 IF has_table_privilege('anon','public.user_subscriptions','TRUNCATE') OR has_table_privilege('anon','public.user_subscriptions','TRIGGER') OR has_table_privilege('anon','public.user_subscriptions','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on user_subscriptions'; END IF;
 IF has_table_privilege('authenticated','public.user_subscriptions','TRUNCATE') OR has_table_privilege('authenticated','public.user_subscriptions','TRIGGER') OR has_table_privilege('authenticated','public.user_subscriptions','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on user_subscriptions'; END IF;
 IF has_table_privilege('anon','public.vocabulary','TRUNCATE') OR has_table_privilege('anon','public.vocabulary','TRIGGER') OR has_table_privilege('anon','public.vocabulary','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on vocabulary'; END IF;
 IF has_table_privilege('authenticated','public.vocabulary','TRUNCATE') OR has_table_privilege('authenticated','public.vocabulary','TRIGGER') OR has_table_privilege('authenticated','public.vocabulary','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on vocabulary'; END IF;
 IF has_table_privilege('anon','public.vocabulary_review_state','TRUNCATE') OR has_table_privilege('anon','public.vocabulary_review_state','TRIGGER') OR has_table_privilege('anon','public.vocabulary_review_state','REFERENCES') THEN RAISE EXCEPTION 'Anon excessive privilege on vocabulary_review_state'; END IF;
 IF has_table_privilege('authenticated','public.vocabulary_review_state','TRUNCATE') OR has_table_privilege('authenticated','public.vocabulary_review_state','TRIGGER') OR has_table_privilege('authenticated','public.vocabulary_review_state','REFERENCES') THEN RAISE EXCEPTION 'Authenticated excessive privilege on vocabulary_review_state'; END IF;
END $$;
