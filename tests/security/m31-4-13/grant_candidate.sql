-- M31.4.13 least privilege grant candidate. TEST ONLY. No live application.
BEGIN;
REVOKE ALL PRIVILEGES ON TABLE public.curriculum_versions,
  public.exam_attempts,
  public.grammar_points,
  public.hanzi_character_catalog,
  public.hanzi_radicals,
  public.hanzi_vocabulary_character_map,
  public.hanzi_writing_sessions,
  public.hsk_levels,
  public.lesson_activities,
  public.lesson_progress,
  public.lessons,
  public.subscription_events,
  public.units,
  public.user_profiles,
  public.user_roles,
  public.user_subscriptions,
  public.vocabulary,
  public.vocabulary_review_state FROM anon, authenticated;
GRANT SELECT ON TABLE public.curriculum_versions, public.grammar_points, public.hsk_levels, public.lesson_activities, public.lessons, public.units, public.vocabulary TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.curriculum_versions, public.grammar_points, public.hsk_levels, public.lesson_activities, public.lessons, public.units, public.vocabulary TO authenticated;
GRANT SELECT ON TABLE public.hanzi_character_catalog, public.hanzi_radicals, public.hanzi_vocabulary_character_map TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE public.hanzi_character_catalog, public.hanzi_radicals, public.hanzi_vocabulary_character_map TO authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.exam_attempts TO authenticated;
GRANT SELECT, INSERT ON TABLE public.hanzi_writing_sessions TO authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.lesson_progress TO authenticated;
GRANT SELECT ON TABLE public.subscription_events TO authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.user_profiles TO authenticated;
GRANT SELECT, INSERT, DELETE ON TABLE public.user_roles TO authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.user_subscriptions TO authenticated;
GRANT SELECT, INSERT, UPDATE ON TABLE public.vocabulary_review_state TO authenticated;
COMMIT;
