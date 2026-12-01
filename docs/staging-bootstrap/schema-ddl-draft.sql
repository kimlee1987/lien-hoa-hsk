-- DRAFT ONLY: schema DDL reconstructed from Production catalogs, 2026-12-01.
-- Not a runnable baseline yet: RLS policies, grants, private schema functions, triggers,
-- auth/storage dependencies, extension requirements, and policy/function security review
-- are not included. Do not apply to any database.
-- This file contains schema only; no row data.

begin;

create table public.curriculum_versions (
  id uuid default gen_random_uuid() not null,
  code text not null,
  name text not null,
  status text default 'draft'::text not null,
  description text,
  created_at timestamp with time zone default now() not null
);

create table public.exam_attempts (
  id uuid default gen_random_uuid() not null,
  user_id uuid not null,
  hsk_level integer not null,
  exam_type text default 'practice'::text not null,
  score numeric(6,2),
  total_questions integer,
  correct_answers integer,
  answers jsonb default '[]'::jsonb not null,
  started_at timestamp with time zone default now() not null,
  finished_at timestamp with time zone
);

create table public.grammar_points (
  id uuid default gen_random_uuid() not null,
  hsk_level integer not null,
  title text not null,
  explanation_vi text not null,
  pattern text,
  examples jsonb default '[]'::jsonb not null,
  lesson_id uuid,
  is_published boolean default false not null
);

create table public.hanzi_character_catalog (
  "character" text not null,
  pinyin text,
  meaning_vi text,
  stroke_count smallint,
  radical text,
  structure text,
  components jsonb default '[]'::jsonb not null,
  data_source text,
  data_license text,
  data_version text,
  reviewed boolean default false not null,
  updated_at timestamp with time zone default now() not null
);

create table public.hanzi_radicals (
  radical text not null,
  radical_name_vi text not null,
  meaning_vi text not null,
  stroke_count smallint,
  source_label text default 'Liên Hoa HSK curated'::text not null,
  source_license text default 'Liên Hoa HSK original content'::text not null,
  created_at timestamp with time zone default now() not null
);

create table public.hanzi_vocabulary_character_map (
  vocabulary_id uuid not null,
  "character" text not null,
  character_position smallint not null
);

create table public.hanzi_writing_sessions (
  id uuid default gen_random_uuid() not null,
  user_id uuid not null,
  "character" text not null,
  vocabulary_id uuid,
  hsk_level integer,
  practice_mode text default 'free'::text not null,
  mistakes integer default 0 not null,
  elapsed_seconds integer default 0 not null,
  completed boolean default true not null,
  created_at timestamp with time zone default now() not null
);

create table public.hsk_levels (
  id uuid default gen_random_uuid() not null,
  curriculum_version_id uuid not null,
  level integer not null,
  title text not null,
  description text,
  sort_order integer default 0 not null,
  is_published boolean default false not null
);

create table public.lesson_activities (
  id uuid default gen_random_uuid() not null,
  lesson_id uuid not null,
  activity_type text not null,
  title text not null,
  instructions_vi text,
  content jsonb default '{}'::jsonb not null,
  sort_order integer default 0 not null,
  is_published boolean default false not null
);

create table public.lesson_progress (
  id uuid default gen_random_uuid() not null,
  user_id uuid not null,
  lesson_id uuid not null,
  status text default 'started'::text not null,
  score numeric(5,2),
  completed_at timestamp with time zone,
  updated_at timestamp with time zone default now() not null
);

create table public.lessons (
  id uuid default gen_random_uuid() not null,
  unit_id uuid not null,
  title text not null,
  lesson_type text default 'integrated'::text not null,
  description text,
  content jsonb default '{}'::jsonb not null,
  duration_minutes integer default 10 not null,
  sort_order integer default 0 not null,
  is_published boolean default false not null,
  created_at timestamp with time zone default now() not null
);

create table public.subscription_events (
  id uuid default gen_random_uuid() not null,
  subscription_id uuid,
  user_id uuid not null,
  actor_id uuid,
  event_type text not null,
  details jsonb default '{}'::jsonb not null,
  created_at timestamp with time zone default now() not null
);

create table public.units (
  id uuid default gen_random_uuid() not null,
  hsk_level_id uuid not null,
  title text not null,
  description text,
  sort_order integer default 0 not null,
  is_published boolean default false not null
);

create table public.user_profiles (
  user_id uuid not null,
  display_name text,
  avatar_url text,
  target_hsk integer,
  daily_goal_minutes integer default 15 not null,
  created_at timestamp with time zone default now() not null,
  updated_at timestamp with time zone default now() not null
);

create table public.user_roles (
  user_id uuid not null,
  role text not null,
  created_at timestamp with time zone default now() not null
);

create table public.user_subscriptions (
  id uuid default gen_random_uuid() not null,
  user_id uuid not null,
  plan_code text default 'free'::text not null,
  status text default 'active'::text not null,
  starts_at timestamp with time zone default now() not null,
  ends_at timestamp with time zone,
  provider text,
  provider_reference text,
  created_at timestamp with time zone default now() not null,
  activated_by uuid,
  activation_note text
);

create table public.vocabulary (
  id uuid default gen_random_uuid() not null,
  curriculum_version_id uuid,
  hsk_level integer not null,
  hanzi text not null,
  pinyin text not null,
  meaning_vi text not null,
  meaning_en text,
  word_type text,
  example_zh text,
  example_pinyin text,
  example_vi text,
  audio_url text,
  is_published boolean default false not null,
  created_at timestamp with time zone default now() not null,
  hanviet text,
  source_tag text,
  source_stt integer,
  source_note_id bigint,
  source_deck text,
  audio_filename text,
  review_status text default 'draft'::text not null,
  source_verified boolean default false not null,
  review_notes text,
  quality_flags text[] default ARRAY[]::text[] not null,
  reviewed_at timestamp with time zone,
  reviewed_by uuid
);

create table public.vocabulary_review_state (
  user_id uuid not null,
  vocabulary_id uuid not null,
  due_at timestamp with time zone default now() not null,
  interval_days integer default 0 not null,
  ease_factor numeric(3,2) default 2.50 not null,
  review_count integer default 0 not null,
  last_reviewed_at timestamp with time zone
);

-- Constraints are applied after all tables exist to avoid forward-reference ordering issues.
alter table public.curriculum_versions add constraint curriculum_versions_code_key UNIQUE (code);
alter table public.curriculum_versions add constraint curriculum_versions_pkey PRIMARY KEY (id);
alter table public.curriculum_versions add constraint curriculum_versions_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'published'::text, 'archived'::text])));;
alter table public.exam_attempts add constraint exam_attempts_hsk_level_check CHECK (((hsk_level >= 1) AND (hsk_level <= 9)));
alter table public.exam_attempts add constraint exam_attempts_pkey PRIMARY KEY (id);
alter table public.exam_attempts add constraint exam_attempts_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;;
alter table public.grammar_points add constraint grammar_points_hsk_level_check CHECK (((hsk_level >= 1) AND (hsk_level <= 9)));
alter table public.grammar_points add constraint grammar_points_lesson_id_fkey FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE SET NULL;
alter table public.grammar_points add constraint grammar_points_pkey PRIMARY KEY (id);;
alter table public.hanzi_character_catalog add constraint hanzi_character_catalog_character_check CHECK ((char_length("character") = 1));
alter table public.hanzi_character_catalog add constraint hanzi_character_catalog_pkey PRIMARY KEY ("character");
alter table public.hanzi_character_catalog add constraint hanzi_character_catalog_radical_fkey FOREIGN KEY (radical) REFERENCES hanzi_radicals(radical);
alter table public.hanzi_character_catalog add constraint hanzi_character_catalog_stroke_count_check CHECK (((stroke_count IS NULL) OR ((stroke_count >= 1) AND (stroke_count <= 64))));
alter table public.hanzi_character_catalog add constraint hanzi_character_catalog_structure_check CHECK (((structure IS NULL) OR (structure = ANY (ARRAY['left_right'::text, 'top_bottom'::text, 'enclosure'::text, 'single'::text, 'left_middle_right'::text, 'top_middle_bottom'::text, 'other'::text]))));;
alter table public.hanzi_radicals add constraint hanzi_radicals_pkey PRIMARY KEY (radical);
alter table public.hanzi_radicals add constraint hanzi_radicals_stroke_count_check CHECK (((stroke_count IS NULL) OR ((stroke_count >= 1) AND (stroke_count <= 17))));;
alter table public.hanzi_vocabulary_character_map add constraint hanzi_vocabulary_character_map_character_fkey FOREIGN KEY ("character") REFERENCES hanzi_character_catalog("character") ON DELETE CASCADE;
alter table public.hanzi_vocabulary_character_map add constraint hanzi_vocabulary_character_map_character_position_check CHECK ((character_position >= 0));
alter table public.hanzi_vocabulary_character_map add constraint hanzi_vocabulary_character_map_pkey PRIMARY KEY (vocabulary_id, character_position);
alter table public.hanzi_vocabulary_character_map add constraint hanzi_vocabulary_character_map_vocabulary_id_fkey FOREIGN KEY (vocabulary_id) REFERENCES vocabulary(id) ON DELETE CASCADE;;
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_character_check CHECK ((char_length("character") = 1));
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_elapsed_seconds_check CHECK ((elapsed_seconds >= 0));
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_hsk_level_check CHECK (((hsk_level IS NULL) OR ((hsk_level >= 1) AND (hsk_level <= 9))));
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_mistakes_check CHECK ((mistakes >= 0));
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_pkey PRIMARY KEY (id);
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_practice_mode_check CHECK ((practice_mode = ANY (ARRAY['free'::text, 'copy'::text, 'memory'::text, 'quiz'::text])));
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.hanzi_writing_sessions add constraint hanzi_writing_sessions_vocabulary_id_fkey FOREIGN KEY (vocabulary_id) REFERENCES vocabulary(id) ON DELETE SET NULL;;
alter table public.hsk_levels add constraint hsk_levels_curriculum_version_id_fkey FOREIGN KEY (curriculum_version_id) REFERENCES curriculum_versions(id) ON DELETE CASCADE;
alter table public.hsk_levels add constraint hsk_levels_curriculum_version_id_level_key UNIQUE (curriculum_version_id, level);
alter table public.hsk_levels add constraint hsk_levels_level_check CHECK (((level >= 1) AND (level <= 9)));
alter table public.hsk_levels add constraint hsk_levels_pkey PRIMARY KEY (id);;
alter table public.lesson_activities add constraint lesson_activities_activity_type_check CHECK ((activity_type = ANY (ARRAY['flashcards'::text, 'quiz'::text, 'listening'::text, 'speaking'::text, 'reading'::text, 'writing'::text, 'matching'::text, 'fill_blank'::text])));
alter table public.lesson_activities add constraint lesson_activities_lesson_id_fkey FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE;
alter table public.lesson_activities add constraint lesson_activities_pkey PRIMARY KEY (id);;
alter table public.lesson_progress add constraint lesson_progress_lesson_id_fkey FOREIGN KEY (lesson_id) REFERENCES lessons(id) ON DELETE CASCADE;
alter table public.lesson_progress add constraint lesson_progress_pkey PRIMARY KEY (id);
alter table public.lesson_progress add constraint lesson_progress_status_check CHECK ((status = ANY (ARRAY['started'::text, 'completed'::text])));
alter table public.lesson_progress add constraint lesson_progress_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.lesson_progress add constraint lesson_progress_user_id_lesson_id_key UNIQUE (user_id, lesson_id);;
alter table public.lessons add constraint lessons_lesson_type_check CHECK ((lesson_type = ANY (ARRAY['vocabulary'::text, 'grammar'::text, 'listening'::text, 'speaking'::text, 'reading'::text, 'writing'::text, 'integrated'::text])));
alter table public.lessons add constraint lessons_pkey PRIMARY KEY (id);
alter table public.lessons add constraint lessons_unit_id_fkey FOREIGN KEY (unit_id) REFERENCES units(id) ON DELETE CASCADE;;
alter table public.subscription_events add constraint subscription_events_actor_id_fkey FOREIGN KEY (actor_id) REFERENCES auth.users(id) ON DELETE SET NULL;
alter table public.subscription_events add constraint subscription_events_event_type_check CHECK ((event_type = ANY (ARRAY['created'::text, 'updated'::text])));
alter table public.subscription_events add constraint subscription_events_pkey PRIMARY KEY (id);
alter table public.subscription_events add constraint subscription_events_subscription_id_fkey FOREIGN KEY (subscription_id) REFERENCES user_subscriptions(id) ON DELETE SET NULL;
alter table public.subscription_events add constraint subscription_events_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;;
alter table public.units add constraint units_hsk_level_id_fkey FOREIGN KEY (hsk_level_id) REFERENCES hsk_levels(id) ON DELETE CASCADE;
alter table public.units add constraint units_pkey PRIMARY KEY (id);;
alter table public.user_profiles add constraint user_profiles_pkey PRIMARY KEY (user_id);
alter table public.user_profiles add constraint user_profiles_target_hsk_check CHECK (((target_hsk >= 1) AND (target_hsk <= 9)));
alter table public.user_profiles add constraint user_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;;
alter table public.user_roles add constraint user_roles_pkey PRIMARY KEY (user_id, role);
alter table public.user_roles add constraint user_roles_role_check CHECK ((role = ANY (ARRAY['admin'::text, 'editor'::text, 'teacher'::text, 'superadmin'::text])));
alter table public.user_roles add constraint user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;;
alter table public.user_subscriptions add constraint user_subscriptions_activated_by_fkey FOREIGN KEY (activated_by) REFERENCES auth.users(id) ON DELETE SET NULL;
alter table public.user_subscriptions add constraint user_subscriptions_pkey PRIMARY KEY (id);
alter table public.user_subscriptions add constraint user_subscriptions_plan_code_check CHECK ((plan_code = ANY (ARRAY['free'::text, '3m'::text, '6m'::text, '9m'::text, '12m'::text])));
alter table public.user_subscriptions add constraint user_subscriptions_status_check CHECK ((status = ANY (ARRAY['active'::text, 'expired'::text, 'cancelled'::text, 'pending'::text, 'suspended'::text])));
alter table public.user_subscriptions add constraint user_subscriptions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;;
alter table public.vocabulary add constraint vocabulary_curriculum_version_id_fkey FOREIGN KEY (curriculum_version_id) REFERENCES curriculum_versions(id) ON DELETE CASCADE;
alter table public.vocabulary add constraint vocabulary_hsk_level_check CHECK (((hsk_level >= 1) AND (hsk_level <= 9)));
alter table public.vocabulary add constraint vocabulary_pkey PRIMARY KEY (id);
alter table public.vocabulary add constraint vocabulary_review_status_check CHECK ((review_status = ANY (ARRAY['draft'::text, 'needs_review'::text, 'approved'::text, 'rejected'::text])));;
alter table public.vocabulary_review_state add constraint vocabulary_review_state_pkey PRIMARY KEY (user_id, vocabulary_id);
alter table public.vocabulary_review_state add constraint vocabulary_review_state_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.vocabulary_review_state add constraint vocabulary_review_state_vocabulary_id_fkey FOREIGN KEY (vocabulary_id) REFERENCES vocabulary(id) ON DELETE CASCADE;;

-- Non-primary, non-unique indexes from Production catalog.
CREATE INDEX idx_exam_user_time ON public.exam_attempts USING btree (user_id, started_at DESC);
CREATE INDEX idx_grammar_points_lesson_id ON public.grammar_points USING btree (lesson_id);
CREATE INDEX hanzi_catalog_radical_idx ON public.hanzi_character_catalog USING btree (radical);
CREATE INDEX hanzi_vocab_map_character_idx ON public.hanzi_vocabulary_character_map USING btree ("character");
CREATE INDEX hanzi_sessions_vocabulary_id_idx ON public.hanzi_writing_sessions USING btree (vocabulary_id);
CREATE INDEX hanzi_writing_sessions_character_idx ON public.hanzi_writing_sessions USING btree ("character");
CREATE INDEX hanzi_writing_sessions_user_created_idx ON public.hanzi_writing_sessions USING btree (user_id, created_at DESC);
CREATE INDEX idx_hsk_levels_curriculum_version_id ON public.hsk_levels USING btree (curriculum_version_id);
CREATE INDEX idx_lesson_activities_lesson_id ON public.lesson_activities USING btree (lesson_id);
CREATE INDEX idx_lesson_progress_lesson_id ON public.lesson_progress USING btree (lesson_id);
CREATE INDEX idx_progress_user ON public.lesson_progress USING btree (user_id);
CREATE INDEX idx_lessons_unit_sort ON public.lessons USING btree (unit_id, sort_order);
CREATE INDEX idx_units_hsk_level_id ON public.units USING btree (hsk_level_id);
CREATE INDEX idx_user_subscriptions_user_id ON public.user_subscriptions USING btree (user_id);
CREATE INDEX user_subscriptions_expiry_idx ON public.user_subscriptions USING btree (ends_at) WHERE (status = ANY (ARRAY['active'::text, 'pending'::text]));
CREATE INDEX user_subscriptions_user_status_idx ON public.user_subscriptions USING btree (user_id, status);
CREATE INDEX idx_vocab_level_hanzi ON public.vocabulary USING btree (hsk_level, hanzi);
CREATE INDEX idx_vocabulary_curriculum_version_id ON public.vocabulary USING btree (curriculum_version_id);
CREATE INDEX idx_review_due ON public.vocabulary_review_state USING btree (user_id, due_at);
CREATE INDEX idx_vocabulary_review_state_vocabulary_id ON public.vocabulary_review_state USING btree (vocabulary_id);

-- Unique partial indexes (not represented as table constraints).
CREATE UNIQUE INDEX user_subscriptions_one_active_per_user_idx ON public.user_subscriptions USING btree (user_id) WHERE (status = 'active'::text);
CREATE UNIQUE INDEX vocabulary_source_note_id_unique ON public.vocabulary USING btree (source_note_id) WHERE (source_note_id IS NOT NULL);

commit;
