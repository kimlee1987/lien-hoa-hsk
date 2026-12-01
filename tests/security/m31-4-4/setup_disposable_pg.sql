-- M31.4.7 disposable compatibility harness; isolated CI only, never Production.
BEGIN;
CREATE ROLE authenticated LOGIN PASSWORD 'harness_role_password';
CREATE ROLE anon LOGIN PASSWORD 'anon_harness_password';
CREATE SCHEMA auth;
CREATE SCHEMA private;
GRANT USAGE ON SCHEMA auth, private TO authenticated, anon;
CREATE OR REPLACE FUNCTION auth.uid() RETURNS uuid LANGUAGE sql STABLE AS $$
  SELECT NULLIF(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
CREATE TABLE public.user_roles(user_id uuid NOT NULL, role text);
INSERT INTO public.user_roles(user_id,role) VALUES
 ('10000000-0000-0000-0000-000000000001','editor'),
 ('10000000-0000-0000-0000-000000000002','admin'),
 ('10000000-0000-0000-0000-000000000003','superadmin');
CREATE OR REPLACE FUNCTION private.is_superadmin() RETURNS boolean LANGUAGE sql STABLE SECURITY DEFINER SET search_path='' AS $$
  SELECT EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='superadmin')
$$;
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated, anon;
GRANT EXECUTE ON FUNCTION private.is_superadmin() TO authenticated;
GRANT SELECT ON public.user_roles TO authenticated;
CREATE TABLE public.vocabulary(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.grammar_points(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.hsk_levels(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.units(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.lessons(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.lesson_activities(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.curriculum_versions(id uuid primary key default gen_random_uuid(), status text default 'draft');
-- Hanzi schema mirrors the actual migration shape (character/radical text keys, map FK).
CREATE TABLE public.hanzi_radicals(
 radical text primary key, radical_name_vi text not null, meaning_vi text not null,
 stroke_count smallint, source_label text not null default 'Liên Hoa HSK curated',
 source_license text not null default 'Liên Hoa HSK original content', created_at timestamptz not null default now()
);
CREATE TABLE public.hanzi_character_catalog(
 character text primary key check(char_length(character)=1), pinyin text, meaning_vi text,
 stroke_count smallint, radical text references public.hanzi_radicals(radical),
 structure text, components jsonb not null default '[]'::jsonb, data_source text, data_license text,
 data_version text, reviewed boolean not null default false, updated_at timestamptz not null default now()
);
CREATE TABLE public.hanzi_vocabulary_character_map(
 vocabulary_id uuid not null references public.vocabulary(id) on delete cascade,
 character text not null references public.hanzi_character_catalog(character) on delete cascade,
 character_position smallint not null check(character_position>=0),
 primary key(vocabulary_id,character_position)
);
DO $$ DECLARE t text; BEGIN
 FOREACH t IN ARRAY ARRAY['vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities','curriculum_versions','hanzi_character_catalog','hanzi_radicals','hanzi_vocabulary_character_map'] LOOP
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated',t);
 END LOOP;
END $$;
-- Baseline Hanzi policies from the repository migrations, including permissive Editor DELETE.
CREATE POLICY "radicals readable" ON public.hanzi_radicals FOR SELECT TO anon,authenticated USING(true);
CREATE POLICY "catalog readable" ON public.hanzi_character_catalog FOR SELECT TO anon,authenticated USING(true);
CREATE POLICY "character map readable" ON public.hanzi_vocabulary_character_map FOR SELECT TO anon,authenticated USING(
 EXISTS(SELECT 1 FROM public.vocabulary v WHERE v.id=vocabulary_id AND v.is_published=true)
);
CREATE POLICY "radicals insert editors" ON public.hanzi_radicals FOR INSERT TO authenticated WITH CHECK(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "radicals update editors" ON public.hanzi_radicals FOR UPDATE TO authenticated USING(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
) WITH CHECK(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "radicals delete editors" ON public.hanzi_radicals FOR DELETE TO authenticated USING(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "catalog insert editors" ON public.hanzi_character_catalog FOR INSERT TO authenticated WITH CHECK(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "catalog update editors" ON public.hanzi_character_catalog FOR UPDATE TO authenticated USING(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
) WITH CHECK(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "catalog delete editors" ON public.hanzi_character_catalog FOR DELETE TO authenticated USING(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "character map insert editors" ON public.hanzi_vocabulary_character_map FOR INSERT TO authenticated WITH CHECK(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "character map update editors" ON public.hanzi_vocabulary_character_map FOR UPDATE TO authenticated USING(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
) WITH CHECK(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
CREATE POLICY "character map delete editors" ON public.hanzi_vocabulary_character_map FOR DELETE TO authenticated USING(
 EXISTS(SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN('admin','editor'))
);
-- Published content public-read baseline, mirroring consolidated repository policy migration.
CREATE POLICY "published vocabulary readable" ON public.vocabulary FOR SELECT TO anon,authenticated USING(is_published=true);
CREATE POLICY "published grammar readable" ON public.grammar_points FOR SELECT TO anon USING(is_published=true);
CREATE POLICY "published levels readable" ON public.hsk_levels FOR SELECT TO anon USING(is_published=true);
CREATE POLICY "published units readable" ON public.units FOR SELECT TO anon USING(is_published=true);
CREATE POLICY "published lessons readable" ON public.lessons FOR SELECT TO anon USING(is_published=true);
CREATE POLICY "published activities readable" ON public.lesson_activities FOR SELECT TO anon USING(is_published=true);
CREATE POLICY "published curricula readable" ON public.curriculum_versions FOR SELECT TO anon USING(status='published');
GRANT SELECT ON public.vocabulary,public.grammar_points,public.hsk_levels,public.units,public.lessons,public.lesson_activities,public.curriculum_versions TO anon,authenticated;
INSERT INTO public.vocabulary(id,is_published) VALUES
 ('90000000-0000-0000-0000-000000000001',true),
 ('90000000-0000-0000-0000-000000000002',false);
INSERT INTO public.curriculum_versions(id,status) VALUES
 ('90000000-0000-0000-0000-000000000003','published'),
 ('90000000-0000-0000-0000-000000000004','draft');
GRANT SELECT ON public.hanzi_radicals,public.hanzi_character_catalog,public.hanzi_vocabulary_character_map TO anon,authenticated;
GRANT INSERT,UPDATE,DELETE ON public.hanzi_radicals,public.hanzi_character_catalog,public.hanzi_vocabulary_character_map TO authenticated;

-- M31.4.13 disposable grant-matrix tables and minimal RLS role policy fixtures.
CREATE TABLE public.exam_attempts(id uuid primary key default gen_random_uuid(), user_id uuid not null);
CREATE TABLE public.hanzi_writing_sessions(id uuid primary key default gen_random_uuid(), user_id uuid not null);
CREATE TABLE public.lesson_progress(id uuid primary key default gen_random_uuid(), user_id uuid not null);
CREATE TABLE public.subscription_events(id uuid primary key default gen_random_uuid(), user_id uuid not null);
CREATE TABLE public.user_profiles(user_id uuid primary key);
-- user_roles exists above for role fixtures; add RLS for matrix scope.
CREATE TABLE public.user_subscriptions(id uuid primary key default gen_random_uuid(), user_id uuid not null);
CREATE TABLE public.vocabulary_review_state(id uuid primary key default gen_random_uuid(), user_id uuid not null);
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.exam_attempts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.hanzi_writing_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.lesson_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.subscription_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_subscriptions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.vocabulary_review_state ENABLE ROW LEVEL SECURITY;
CREATE POLICY "ci exam own select" ON public.exam_attempts FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci exam own insert" ON public.exam_attempts FOR INSERT TO authenticated WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci exam own update" ON public.exam_attempts FOR UPDATE TO authenticated USING(user_id=(SELECT auth.uid())) WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci writing own select" ON public.hanzi_writing_sessions FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci writing own insert" ON public.hanzi_writing_sessions FOR INSERT TO authenticated WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci progress own select" ON public.lesson_progress FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci progress own insert" ON public.lesson_progress FOR INSERT TO authenticated WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci progress own update" ON public.lesson_progress FOR UPDATE TO authenticated USING(user_id=(SELECT auth.uid())) WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci events own select" ON public.subscription_events FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci profile own select" ON public.user_profiles FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci profile own insert" ON public.user_profiles FOR INSERT TO authenticated WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci profile own update" ON public.user_profiles FOR UPDATE TO authenticated USING(user_id=(SELECT auth.uid())) WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci roles own select" ON public.user_roles FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci roles superadmin insert" ON public.user_roles FOR INSERT TO authenticated WITH CHECK(private.is_superadmin());
CREATE POLICY "ci roles superadmin delete" ON public.user_roles FOR DELETE TO authenticated USING(private.is_superadmin());
CREATE POLICY "ci subscriptions own select" ON public.user_subscriptions FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci subscriptions superadmin insert" ON public.user_subscriptions FOR INSERT TO authenticated WITH CHECK(private.is_superadmin());
CREATE POLICY "ci subscriptions superadmin update" ON public.user_subscriptions FOR UPDATE TO authenticated USING(private.is_superadmin()) WITH CHECK(private.is_superadmin());
CREATE POLICY "ci review own select" ON public.vocabulary_review_state FOR SELECT TO authenticated USING(user_id=(SELECT auth.uid()));
CREATE POLICY "ci review own insert" ON public.vocabulary_review_state FOR INSERT TO authenticated WITH CHECK(user_id=(SELECT auth.uid()));
CREATE POLICY "ci review own update" ON public.vocabulary_review_state FOR UPDATE TO authenticated USING(user_id=(SELECT auth.uid())) WITH CHECK(user_id=(SELECT auth.uid()));
GRANT SELECT,INSERT,UPDATE,DELETE ON public.exam_attempts,public.hanzi_writing_sessions,public.lesson_progress,public.subscription_events,public.user_profiles,public.user_roles,public.user_subscriptions,public.vocabulary_review_state TO authenticated;
GRANT SELECT,INSERT,UPDATE,DELETE ON public.exam_attempts,public.hanzi_writing_sessions,public.lesson_progress,public.subscription_events,public.user_profiles,public.user_roles,public.user_subscriptions,public.vocabulary_review_state TO anon;

COMMIT;
