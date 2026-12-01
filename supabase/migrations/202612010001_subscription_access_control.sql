-- Subscription Access Control: restrict published learning content to active subscribers.
-- This migration is staged in GitHub and is NOT applied to the live database yet.
-- Admin/editor read policies remain in place for CMS operation.

CREATE OR REPLACE FUNCTION private.has_active_subscription()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT
    auth.uid() IS NOT NULL
    AND EXISTS (
      SELECT 1
      FROM public.user_subscriptions s
      WHERE s.user_id = auth.uid()
        AND s.status = 'active'
        AND s.starts_at <= now()
        AND (s.ends_at IS NULL OR s.ends_at > now())
    );
$$;

REVOKE ALL ON FUNCTION private.has_active_subscription() FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION private.has_active_subscription() TO authenticated;

-- Remove public published-content policies and replace them with subscriber policies.
DROP POLICY IF EXISTS "published vocabulary readable" ON public.vocabulary;
CREATE POLICY "subscriber vocabulary readable" ON public.vocabulary
  FOR SELECT TO authenticated
  USING (is_published = true AND private.has_active_subscription());

DROP POLICY IF EXISTS "published lessons readable" ON public.lessons;
CREATE POLICY "subscriber lessons readable" ON public.lessons
  FOR SELECT TO authenticated
  USING (is_published = true AND private.has_active_subscription());

DROP POLICY IF EXISTS "published units readable" ON public.units;
CREATE POLICY "subscriber units readable" ON public.units
  FOR SELECT TO authenticated
  USING (is_published = true AND private.has_active_subscription());

DROP POLICY IF EXISTS "published levels readable" ON public.hsk_levels;
CREATE POLICY "subscriber levels readable" ON public.hsk_levels
  FOR SELECT TO authenticated
  USING (is_published = true AND private.has_active_subscription());

DROP POLICY IF EXISTS "published grammar readable" ON public.grammar_points;
CREATE POLICY "subscriber grammar readable" ON public.grammar_points
  FOR SELECT TO authenticated
  USING (is_published = true AND private.has_active_subscription());

DROP POLICY IF EXISTS "published activities readable" ON public.lesson_activities;
CREATE POLICY "subscriber activities readable" ON public.lesson_activities
  FOR SELECT TO authenticated
  USING (is_published = true AND private.has_active_subscription());

DROP POLICY IF EXISTS "published curricula readable" ON public.curriculum_versions;
CREATE POLICY "subscriber curricula readable" ON public.curriculum_versions
  FOR SELECT TO authenticated
  USING (status = 'published' AND private.has_active_subscription());

DROP POLICY IF EXISTS "catalog readable" ON public.hanzi_character_catalog;
CREATE POLICY "subscriber catalog readable" ON public.hanzi_character_catalog
  FOR SELECT TO authenticated
  USING (private.has_active_subscription());

DROP POLICY IF EXISTS "radicals readable" ON public.hanzi_radicals;
CREATE POLICY "subscriber radicals readable" ON public.hanzi_radicals
  FOR SELECT TO authenticated
  USING (private.has_active_subscription());

DROP POLICY IF EXISTS "character map readable" ON public.hanzi_vocabulary_character_map;
CREATE POLICY "subscriber character map readable" ON public.hanzi_vocabulary_character_map
  FOR SELECT TO authenticated
  USING (
    private.has_active_subscription()
    AND EXISTS (
      SELECT 1 FROM public.vocabulary v
      WHERE v.id = hanzi_vocabulary_character_map.vocabulary_id
        AND v.is_published = true
    )
  );
