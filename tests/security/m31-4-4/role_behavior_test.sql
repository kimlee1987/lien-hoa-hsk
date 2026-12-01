-- M31.4.7 role behavior tests against exact reviewed migration and repository-shaped Hanzi schema.
-- The CI setup pre-seeds role rows and this file is executed as authenticated LOGIN.
-- Editor draft insert + draft edit permitted; publishing insert/update denied.
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000001',false);
INSERT INTO public.vocabulary(id,is_published) VALUES ('20000000-0000-0000-0000-000000000001',false);
UPDATE public.vocabulary SET is_published=false WHERE id='20000000-0000-0000-0000-000000000001';
DO $$ DECLARE denied boolean:=false; BEGIN
 BEGIN INSERT INTO public.vocabulary(id,is_published) VALUES ('20000000-0000-0000-0000-000000000002',true);
 EXCEPTION WHEN insufficient_privilege THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'FAIL: editor inserted published vocabulary'; END IF;
END $$;
DO $$ DECLARE denied boolean:=false; BEGIN
 BEGIN UPDATE public.vocabulary SET is_published=true WHERE id='20000000-0000-0000-0000-000000000001';
 EXCEPTION WHEN insufficient_privilege THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'FAIL: editor published vocabulary draft'; END IF;
END $$;
DO $$ BEGIN
 DELETE FROM public.vocabulary WHERE id='20000000-0000-0000-0000-000000000001';
 IF FOUND THEN RAISE EXCEPTION 'FAIL: editor deleted CMS vocabulary'; END IF;
END $$;
-- Curriculum Editor insert Draft, but cannot insert Published or promote Draft.
INSERT INTO public.curriculum_versions(id,status) VALUES ('30000000-0000-0000-0000-000000000001','draft');
DO $$ DECLARE denied boolean:=false; BEGIN
 BEGIN INSERT INTO public.curriculum_versions(id,status) VALUES ('30000000-0000-0000-0000-000000000002','published');
 EXCEPTION WHEN insufficient_privilege THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'FAIL: editor inserted published curriculum'; END IF;
END $$;
DO $$ DECLARE denied boolean:=false; BEGIN
 BEGIN UPDATE public.curriculum_versions SET status='published' WHERE id='30000000-0000-0000-0000-000000000001';
 EXCEPTION WHEN insufficient_privilege THEN denied:=true; END;
 IF NOT denied THEN RAISE EXCEPTION 'FAIL: editor promoted draft curriculum'; END IF;
END $$;
-- Editor Hanzi insert/update remains allowed; DELETE is denied for catalog, radicals and map.
INSERT INTO public.hanzi_radicals(radical,radical_name_vi,meaning_vi) VALUES ('木','Mộc','Cây');
UPDATE public.hanzi_radicals SET meaning_vi='Cây, gỗ' WHERE radical='木';
INSERT INTO public.hanzi_character_catalog(character,pinyin,meaning_vi,radical) VALUES ('林','lin','Rừng','木');
UPDATE public.hanzi_character_catalog SET meaning_vi='Rừng cây' WHERE character='林';
INSERT INTO public.hanzi_vocabulary_character_map(vocabulary_id,character,character_position)
VALUES ('20000000-0000-0000-0000-000000000001','林',0);
INSERT INTO public.vocabulary(id,is_published) VALUES ('20000000-0000-0000-0000-000000000004',false);
INSERT INTO public.hanzi_vocabulary_character_map(vocabulary_id,character,character_position)
VALUES ('20000000-0000-0000-0000-000000000004','林',0);
DO $$ BEGIN
 DELETE FROM public.hanzi_character_catalog WHERE character='林';
 IF FOUND THEN RAISE EXCEPTION 'FAIL: editor deleted Hanzi catalog row'; END IF;
 DELETE FROM public.hanzi_radicals WHERE radical='木';
 IF FOUND THEN RAISE EXCEPTION 'FAIL: editor deleted radical row'; END IF;
 DELETE FROM public.hanzi_vocabulary_character_map WHERE vocabulary_id='20000000-0000-0000-0000-000000000001';
 IF FOUND THEN RAISE EXCEPTION 'FAIL: editor deleted character mapping'; END IF;
END $$;
-- Admin may publish/delete CMS and delete Hanzi reference rows.
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000002',false);
INSERT INTO public.vocabulary(id,is_published) VALUES ('20000000-0000-0000-0000-000000000003',false);
UPDATE public.vocabulary SET is_published=true WHERE id='20000000-0000-0000-0000-000000000003';
DELETE FROM public.vocabulary WHERE id='20000000-0000-0000-0000-000000000003';
DELETE FROM public.hanzi_vocabulary_character_map WHERE vocabulary_id='20000000-0000-0000-0000-000000000001';
DELETE FROM public.hanzi_character_catalog WHERE character='林';
DELETE FROM public.hanzi_radicals WHERE radical='木';
-- SuperAdmin may delete remaining Hanzi mapping rows.
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000003',false);
DELETE FROM public.hanzi_vocabulary_character_map WHERE vocabulary_id='20000000-0000-0000-0000-000000000004';
