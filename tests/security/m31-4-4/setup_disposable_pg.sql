-- M31.4.4 disposable PostgreSQL harness setup
-- ONLY for a disposable database. Do not point at production.
BEGIN;
CREATE ROLE authenticated LOGIN PASSWORD 'harness_role_password';
CREATE ROLE anon NOLOGIN;
CREATE SCHEMA auth;
CREATE SCHEMA private;
GRANT USAGE ON SCHEMA auth, private TO authenticated;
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
GRANT EXECUTE ON FUNCTION auth.uid() TO authenticated;
GRANT EXECUTE ON FUNCTION private.is_superadmin() TO authenticated;
GRANT SELECT ON public.user_roles TO authenticated;
CREATE TABLE public.vocabulary(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.grammar_points(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.hsk_levels(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.units(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.lessons(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.lesson_activities(id uuid primary key default gen_random_uuid(), is_published boolean default false);
CREATE TABLE public.curriculum_versions(id uuid primary key default gen_random_uuid(), status text default 'draft');
CREATE TABLE public.hanzi_character_catalog(id uuid primary key default gen_random_uuid());
CREATE TABLE public.hanzi_radicals(id uuid primary key default gen_random_uuid());
CREATE TABLE public.hanzi_vocabulary_character_map(id uuid primary key default gen_random_uuid());
DO $$ DECLARE t text; BEGIN
 FOREACH t IN ARRAY ARRAY['vocabulary','grammar_points','hsk_levels','units','lessons','lesson_activities','curriculum_versions','hanzi_character_catalog','hanzi_radicals','hanzi_vocabulary_character_map'] LOOP
  EXECUTE format('ALTER TABLE public.%I ENABLE ROW LEVEL SECURITY',t);
  EXECUTE format('GRANT SELECT, INSERT, UPDATE, DELETE ON public.%I TO authenticated',t);
 END LOOP;
END $$;
COMMIT;
