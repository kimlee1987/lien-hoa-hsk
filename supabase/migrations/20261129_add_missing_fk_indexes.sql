create index if not exists idx_grammar_points_lesson_id on public.grammar_points(lesson_id);
create index if not exists idx_lesson_activities_lesson_id on public.lesson_activities(lesson_id);
create index if not exists idx_lesson_progress_lesson_id on public.lesson_progress(lesson_id);
create index if not exists idx_units_hsk_level_id on public.units(hsk_level_id);
create index if not exists idx_user_subscriptions_user_id on public.user_subscriptions(user_id);
create index if not exists idx_vocabulary_curriculum_version_id on public.vocabulary(curriculum_version_id);
create index if not exists idx_vocabulary_review_state_vocabulary_id on public.vocabulary_review_state(vocabulary_id);
create index if not exists idx_hsk_levels_curriculum_version_id on public.hsk_levels(curriculum_version_id);