-- M31.4.11 rollback candidate (reviewed snapshot restore; TEST ONLY).
BEGIN;
DROP POLICY IF EXISTS "radicals delete editors" ON public.hanzi_radicals;
CREATE POLICY "radicals delete editors" ON public.hanzi_radicals FOR DELETE TO authenticated
USING (EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));

DROP POLICY IF EXISTS "catalog delete editors" ON public.hanzi_character_catalog;
CREATE POLICY "catalog delete editors" ON public.hanzi_character_catalog FOR DELETE TO authenticated
USING (EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));

DROP POLICY IF EXISTS "character map delete editors" ON public.hanzi_vocabulary_character_map;
CREATE POLICY "character map delete editors" ON public.hanzi_vocabulary_character_map FOR DELETE TO authenticated
USING (EXISTS (SELECT 1 FROM public.user_roles ur WHERE ur.user_id=(SELECT auth.uid()) AND ur.role IN ('admin','editor')));

GRANT TRUNCATE, TRIGGER, REFERENCES
ON public.hanzi_radicals, public.hanzi_character_catalog, public.hanzi_vocabulary_character_map
TO anon, authenticated;
ALTER FUNCTION public.guard_vocabulary_publish() RESET search_path;
COMMIT;
