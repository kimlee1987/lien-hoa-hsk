-- M31.4.6 TEST-ONLY policy mirror, NOT the reviewed production migration.
-- Explicitly a subset to test RLS logic in the disposable harness.
-- Uses simplified representative policies on vocabulary, curriculum_versions, and Hanzi tables.
BEGIN;
DROP POLICY IF EXISTS "cms vocabulary insert" ON public.vocabulary;
CREATE POLICY "cms vocabulary insert" ON public.vocabulary FOR INSERT TO authenticated
WITH CHECK (
 private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin')
 OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='editor'))
);
DROP POLICY IF EXISTS "cms vocabulary update" ON public.vocabulary;
CREATE POLICY "cms vocabulary update" ON public.vocabulary FOR UPDATE TO authenticated
USING (
 private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin')
 OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='editor'))
)
WITH CHECK (
 private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin')
 OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='editor'))
);
DROP POLICY IF EXISTS "cms vocabulary delete admin" ON public.vocabulary;
CREATE POLICY "cms vocabulary delete admin" ON public.vocabulary FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin'));
DROP POLICY IF EXISTS "cms content insert" ON public.curriculum_versions;
CREATE POLICY "cms content insert" ON public.curriculum_versions FOR INSERT TO authenticated
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin')
 OR (status='draft' AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='editor')));
DROP POLICY IF EXISTS "cms content update" ON public.curriculum_versions;
CREATE POLICY "cms content update" ON public.curriculum_versions FOR UPDATE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin')
 OR (status='draft' AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='editor')))
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin')
 OR (status='draft' AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='editor')));
DROP POLICY IF EXISTS "catalog insert editors" ON public.hanzi_character_catalog;
CREATE POLICY "catalog insert editors" ON public.hanzi_character_catalog FOR INSERT TO authenticated
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role IN ('admin','editor')));
DROP POLICY IF EXISTS "catalog delete admin" ON public.hanzi_character_catalog;
CREATE POLICY "catalog delete admin" ON public.hanzi_character_catalog FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=auth.uid() AND ur.role='admin'));
COMMIT;
