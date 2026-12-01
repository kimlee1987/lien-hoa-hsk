-- M31.4.13 rollback restores observed broad table grants to anon/authenticated (test candidate only).
BEGIN;
GRANT SELECT, INSERT, UPDATE, DELETE, REFERENCES, TRIGGER, TRUNCATE ON TABLE public.curriculum_versions,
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
  public.vocabulary_review_state TO anon, authenticated;
COMMIT;
