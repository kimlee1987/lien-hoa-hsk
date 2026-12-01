-- M31.4.2 Security patch review draft
-- Review-only artifact: do NOT apply. No DB changes are performed by this file.
-- Targets exact currently observed CMS/Hanzi policy names; idempotent DROP/CREATE pattern.
-- Admin and SuperAdmin unrestricted on CMS write; Editor restricted to Draft on insert/update.
-- SuperAdmin helper verified previously: private.is_superadmin().

BEGIN;

-- vocabulary: INSERT Draft-only for Editor
DROP POLICY IF EXISTS "cms vocabulary insert" ON public.vocabulary;
CREATE POLICY "cms vocabulary insert" ON public.vocabulary FOR INSERT TO authenticated
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- vocabulary: UPDATE Draft-only for Editor, both old row and resulting row
DROP POLICY IF EXISTS "cms vocabulary update" ON public.vocabulary;
CREATE POLICY "cms vocabulary update" ON public.vocabulary FOR UPDATE TO authenticated
USING (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
)
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- CMS SELECT: allow Admin, Editor, SuperAdmin to read Drafts
DROP POLICY IF EXISTS "cms vocabulary read" ON public.vocabulary;
CREATE POLICY "cms vocabulary read" ON public.vocabulary FOR SELECT TO authenticated
USING (is_published=true OR (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin')) OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'));

-- grammar_points: INSERT Draft-only for Editor
DROP POLICY IF EXISTS "cms grammar insert" ON public.grammar_points;
CREATE POLICY "cms grammar insert" ON public.grammar_points FOR INSERT TO authenticated
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- grammar_points: UPDATE Draft-only for Editor, both old row and resulting row
DROP POLICY IF EXISTS "cms grammar update" ON public.grammar_points;
CREATE POLICY "cms grammar update" ON public.grammar_points FOR UPDATE TO authenticated
USING (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
)
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- CMS SELECT: allow Admin, Editor, SuperAdmin to read Drafts
DROP POLICY IF EXISTS "cms grammar read" ON public.grammar_points;
CREATE POLICY "cms grammar read" ON public.grammar_points FOR SELECT TO authenticated
USING (is_published=true OR (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin')) OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'));

-- hsk_levels: INSERT Draft-only for Editor
DROP POLICY IF EXISTS "cms levels insert" ON public.hsk_levels;
CREATE POLICY "cms levels insert" ON public.hsk_levels FOR INSERT TO authenticated
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- hsk_levels: UPDATE Draft-only for Editor, both old row and resulting row
DROP POLICY IF EXISTS "cms levels update" ON public.hsk_levels;
CREATE POLICY "cms levels update" ON public.hsk_levels FOR UPDATE TO authenticated
USING (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
)
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- CMS SELECT: allow Admin, Editor, SuperAdmin to read Drafts
DROP POLICY IF EXISTS "cms levels read" ON public.hsk_levels;
CREATE POLICY "cms levels read" ON public.hsk_levels FOR SELECT TO authenticated
USING (is_published=true OR (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin')) OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'));

-- units: INSERT Draft-only for Editor
DROP POLICY IF EXISTS "cms units insert" ON public.units;
CREATE POLICY "cms units insert" ON public.units FOR INSERT TO authenticated
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- units: UPDATE Draft-only for Editor, both old row and resulting row
DROP POLICY IF EXISTS "cms units update" ON public.units;
CREATE POLICY "cms units update" ON public.units FOR UPDATE TO authenticated
USING (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
)
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- CMS SELECT: allow Admin, Editor, SuperAdmin to read Drafts
DROP POLICY IF EXISTS "cms units read" ON public.units;
CREATE POLICY "cms units read" ON public.units FOR SELECT TO authenticated
USING (is_published=true OR (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin')) OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'));

-- lessons: INSERT Draft-only for Editor
DROP POLICY IF EXISTS "cms lessons insert" ON public.lessons;
CREATE POLICY "cms lessons insert" ON public.lessons FOR INSERT TO authenticated
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- lessons: UPDATE Draft-only for Editor, both old row and resulting row
DROP POLICY IF EXISTS "cms lessons update" ON public.lessons;
CREATE POLICY "cms lessons update" ON public.lessons FOR UPDATE TO authenticated
USING (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
)
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- CMS SELECT: allow Admin, Editor, SuperAdmin to read Drafts
DROP POLICY IF EXISTS "cms lessons read" ON public.lessons;
CREATE POLICY "cms lessons read" ON public.lessons FOR SELECT TO authenticated
USING (is_published=true OR (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin')) OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'));

-- lesson_activities: INSERT Draft-only for Editor
DROP POLICY IF EXISTS "cms activities insert" ON public.lesson_activities;
CREATE POLICY "cms activities insert" ON public.lesson_activities FOR INSERT TO authenticated
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- lesson_activities: UPDATE Draft-only for Editor, both old row and resulting row
DROP POLICY IF EXISTS "cms activities update" ON public.lesson_activities;
CREATE POLICY "cms activities update" ON public.lesson_activities FOR UPDATE TO authenticated
USING (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
)
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (is_published=false AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);

-- CMS SELECT: allow Admin, Editor, SuperAdmin to read Drafts
DROP POLICY IF EXISTS "cms activities read" ON public.lesson_activities;
CREATE POLICY "cms activities read" ON public.lesson_activities FOR SELECT TO authenticated
USING (is_published=true OR (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin')) OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'));


-- CMS DELETE: Admin/SuperAdmin only (one observed DELETE policy per table).
DROP POLICY IF EXISTS "cms vocabulary delete admin" ON public.vocabulary;
CREATE POLICY "cms vocabulary delete admin" ON public.vocabulary FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

DROP POLICY IF EXISTS "cms grammar delete admin" ON public.grammar_points;
CREATE POLICY "cms grammar delete admin" ON public.grammar_points FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

DROP POLICY IF EXISTS "cms levels delete admin" ON public.hsk_levels;
CREATE POLICY "cms levels delete admin" ON public.hsk_levels FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

DROP POLICY IF EXISTS "cms units delete admin" ON public.units;
CREATE POLICY "cms units delete admin" ON public.units FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

DROP POLICY IF EXISTS "cms lessons delete admin" ON public.lessons;
CREATE POLICY "cms lessons delete admin" ON public.lessons FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

DROP POLICY IF EXISTS "cms activities delete admin" ON public.lesson_activities;
CREATE POLICY "cms activities delete admin" ON public.lesson_activities FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

DROP POLICY IF EXISTS "cms content delete admin" ON public.curriculum_versions;
CREATE POLICY "cms content delete admin" ON public.curriculum_versions FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

-- curriculum_versions: Editor INSERT/UPDATE restricted to status Draft
DROP POLICY IF EXISTS "cms content insert" ON public.curriculum_versions;
CREATE POLICY "cms content insert" ON public.curriculum_versions FOR INSERT TO authenticated
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (status='draft' AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);
DROP POLICY IF EXISTS "cms content update" ON public.curriculum_versions;
CREATE POLICY "cms content update" ON public.curriculum_versions FOR UPDATE TO authenticated
USING (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (status='draft' AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
)
WITH CHECK (
  (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'))
  OR (status='draft' AND EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='editor'))
);
DROP POLICY IF EXISTS "cms content read" ON public.curriculum_versions;
CREATE POLICY "cms content read" ON public.curriculum_versions FOR SELECT TO authenticated
USING (status='published' OR private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));

-- Hanzi reference DELETE: Admin/SuperAdmin only; remove permissive Editor policies
DROP POLICY IF EXISTS "catalog delete editors" ON public.hanzi_character_catalog;
DROP POLICY IF EXISTS "catalog delete admin" ON public.hanzi_character_catalog;
CREATE POLICY "catalog delete admin" ON public.hanzi_character_catalog FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));
DROP POLICY IF EXISTS "radicals delete editors" ON public.hanzi_radicals;
DROP POLICY IF EXISTS "radicals delete admin" ON public.hanzi_radicals;
CREATE POLICY "radicals delete admin" ON public.hanzi_radicals FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));
DROP POLICY IF EXISTS "character map delete editors" ON public.hanzi_vocabulary_character_map;
DROP POLICY IF EXISTS "character map delete admin" ON public.hanzi_vocabulary_character_map;
CREATE POLICY "character map delete admin" ON public.hanzi_vocabulary_character_map FOR DELETE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role='admin'));

-- Hanzi reference INSERT/UPDATE: preserve Editor access, add SuperAdmin explicitly.
DROP POLICY IF EXISTS "catalog insert editors" ON public.hanzi_character_catalog;
CREATE POLICY "catalog insert editors" ON public.hanzi_character_catalog FOR INSERT TO authenticated
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));
DROP POLICY IF EXISTS "catalog update editors" ON public.hanzi_character_catalog;
CREATE POLICY "catalog update editors" ON public.hanzi_character_catalog FOR UPDATE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')))
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));
DROP POLICY IF EXISTS "radicals insert editors" ON public.hanzi_radicals;
CREATE POLICY "radicals insert editors" ON public.hanzi_radicals FOR INSERT TO authenticated
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));
DROP POLICY IF EXISTS "radicals update editors" ON public.hanzi_radicals;
CREATE POLICY "radicals update editors" ON public.hanzi_radicals FOR UPDATE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')))
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));
DROP POLICY IF EXISTS "character map insert editors" ON public.hanzi_vocabulary_character_map;
CREATE POLICY "character map insert editors" ON public.hanzi_vocabulary_character_map FOR INSERT TO authenticated
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));
DROP POLICY IF EXISTS "character map update editors" ON public.hanzi_vocabulary_character_map;
CREATE POLICY "character map update editors" ON public.hanzi_vocabulary_character_map FOR UPDATE TO authenticated
USING (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')))
WITH CHECK (private.is_superadmin() OR EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));

COMMIT;
