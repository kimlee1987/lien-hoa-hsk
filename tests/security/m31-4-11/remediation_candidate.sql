-- M31.4.11 remediation candidate: targeted Hanzi DELETE policy + privilege minimization + function hardening.
-- TEST ONLY. Review against live catalogs before use. Never apply to Supabase Main/Production in this milestone.
BEGIN;

-- Editors may maintain Hanzi records but cannot delete. Admin/SuperAdmin may delete.
DROP POLICY IF EXISTS "radicals delete editors" ON public.hanzi_radicals;
CREATE POLICY "radicals delete editors" ON public.hanzi_radicals
FOR DELETE TO authenticated
USING (
  private.is_superadmin()
  OR EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = (SELECT auth.uid()) AND ur.role = 'admin'
  )
);

DROP POLICY IF EXISTS "catalog delete editors" ON public.hanzi_character_catalog;
CREATE POLICY "catalog delete editors" ON public.hanzi_character_catalog
FOR DELETE TO authenticated
USING (
  private.is_superadmin()
  OR EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = (SELECT auth.uid()) AND ur.role = 'admin'
  )
);

DROP POLICY IF EXISTS "character map delete editors" ON public.hanzi_vocabulary_character_map;
CREATE POLICY "character map delete editors" ON public.hanzi_vocabulary_character_map
FOR DELETE TO authenticated
USING (
  private.is_superadmin()
  OR EXISTS (
    SELECT 1 FROM public.user_roles ur
    WHERE ur.user_id = (SELECT auth.uid()) AND ur.role = 'admin'
  )
);

-- Reduce non-row-level privileges on the three Hanzi tables.
-- Existing SELECT/INSERT/UPDATE/DELETE table privileges are preserved; RLS remains authoritative for row actions.
REVOKE TRUNCATE, TRIGGER, REFERENCES
ON public.hanzi_radicals, public.hanzi_character_catalog, public.hanzi_vocabulary_character_map
FROM anon, authenticated;

-- Candidate hardening: pin function search_path. Body and trigger binding must be reviewed in live catalogs before application.
ALTER FUNCTION public.guard_vocabulary_publish() SET search_path = '';

COMMIT;
