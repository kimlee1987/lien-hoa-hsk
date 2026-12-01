-- M31.4.6 role behavior tests, against the TEST-ONLY policy mirror.
INSERT INTO public.user_roles(user_id,role) VALUES
 ('10000000-0000-0000-0000-000000000001','editor'),
 ('10000000-0000-0000-0000-000000000002','admin'),
 ('10000000-0000-0000-0000-000000000003','superadmin');

SET ROLE authenticated;
-- Editor can insert Draft, but cannot publish on insert or update.
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000001',false);
INSERT INTO public.vocabulary(id,is_published) VALUES ('20000000-0000-0000-0000-000000000001',false);
DO $$ BEGIN
  BEGIN
    INSERT INTO public.vocabulary(id,is_published) VALUES ('20000000-0000-0000-0000-000000000002',true);
    RAISE EXCEPTION 'FAIL: editor inserted published row';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
DO $$ BEGIN
  BEGIN
    UPDATE public.vocabulary SET is_published=true WHERE id='20000000-0000-0000-0000-000000000001';
    RAISE EXCEPTION 'FAIL: editor published draft';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
DO $$ BEGIN
  DELETE FROM public.vocabulary WHERE id='20000000-0000-0000-0000-000000000001';
  IF FOUND THEN RAISE EXCEPTION 'FAIL: editor deleted CMS row'; END IF;
END $$;
-- Editor can insert Draft curriculum version, not non-Draft.
INSERT INTO public.curriculum_versions(id,status) VALUES ('30000000-0000-0000-0000-000000000001','draft');
DO $$ BEGIN
  BEGIN
    INSERT INTO public.curriculum_versions(id,status) VALUES ('30000000-0000-0000-0000-000000000002','published');
    RAISE EXCEPTION 'FAIL: editor inserted published curriculum';
  EXCEPTION WHEN insufficient_privilege THEN NULL; END;
END $$;
-- Editor allowed to add Hanzi catalog but not delete.
INSERT INTO public.hanzi_character_catalog(id) VALUES ('40000000-0000-0000-0000-000000000001');
DO $$ BEGIN
  DELETE FROM public.hanzi_character_catalog WHERE id='40000000-0000-0000-0000-000000000001';
  IF FOUND THEN RAISE EXCEPTION 'FAIL: editor deleted Hanzi row'; END IF;
END $$;
-- Admin can publish and delete CMS content.
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000002',false);
INSERT INTO public.vocabulary(id,is_published) VALUES ('20000000-0000-0000-0000-000000000003',true);
DELETE FROM public.vocabulary WHERE id='20000000-0000-0000-0000-000000000003';
-- SuperAdmin can delete Hanzi catalog rows.
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000003',false);
DELETE FROM public.hanzi_character_catalog WHERE id='40000000-0000-0000-0000-000000000001';
RESET ROLE;
