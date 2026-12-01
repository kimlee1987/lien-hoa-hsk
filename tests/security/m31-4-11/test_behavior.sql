-- Behavior checks executed in disposable PostgreSQL CI only.
\set ON_ERROR_STOP on
-- Seed representative Hanzi rows and vocabulary-map row.
INSERT INTO public.hanzi_radicals(radical,radical_name_vi,meaning_vi) VALUES ('CI-R','test','test'),('CI-ADMIN','test admin','test admin');
INSERT INTO public.hanzi_character_catalog(character,pinyin,meaning_vi,radical) VALUES ('测','cè','test','CI-R'),('验','yàn','test','CI-R');
INSERT INTO public.hanzi_vocabulary_character_map(vocabulary_id,character,character_position)
VALUES ('90000000-0000-0000-0000-000000000001','测',0),('90000000-0000-0000-0000-000000000001','验',1);

-- Editor must be denied deletes on all 3 targets (RLS-filtered 0 rows).
SET ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000001',false);
DELETE FROM public.hanzi_radicals WHERE radical IN ('CI-R','CI-ADMIN');
DELETE FROM public.hanzi_character_catalog WHERE character='测';
DELETE FROM public.hanzi_vocabulary_character_map WHERE character='测';
RESET ROLE;
DO $$ BEGIN
 IF NOT EXISTS(SELECT 1 FROM public.hanzi_radicals WHERE radical='CI-R') OR NOT EXISTS(SELECT 1 FROM public.hanzi_radicals WHERE radical='CI-ADMIN') THEN RAISE EXCEPTION 'Editor deleted radical'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.hanzi_character_catalog WHERE character='测') THEN RAISE EXCEPTION 'Editor deleted catalog entry'; END IF;
 IF NOT EXISTS(SELECT 1 FROM public.hanzi_vocabulary_character_map WHERE character='测') THEN RAISE EXCEPTION 'Editor deleted map entry'; END IF;
END $$;

-- Admin DELETE allowed for radical and directly on the mapping table.
SET ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000002',false);
DELETE FROM public.hanzi_radicals WHERE radical='CI-ADMIN';
DELETE FROM public.hanzi_vocabulary_character_map WHERE character='验';
RESET ROLE;
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM public.hanzi_radicals WHERE radical='CI-ADMIN') THEN RAISE EXCEPTION 'Admin radical delete denied'; END IF;
 IF EXISTS(SELECT 1 FROM public.hanzi_vocabulary_character_map WHERE character='验') THEN RAISE EXCEPTION 'Admin map delete denied'; END IF;
END $$;

-- SuperAdmin DELETE allowed for catalog. Character-map row for that character is removed by the FK cascade.
SET ROLE authenticated;
SELECT set_config('request.jwt.claim.sub','10000000-0000-0000-0000-000000000003',false);
DELETE FROM public.hanzi_character_catalog WHERE character='测';
RESET ROLE;
DO $$ BEGIN
 IF EXISTS(SELECT 1 FROM public.hanzi_character_catalog WHERE character='测') THEN RAISE EXCEPTION 'SuperAdmin catalog delete denied'; END IF;
 IF EXISTS(SELECT 1 FROM public.hanzi_vocabulary_character_map WHERE character='测') THEN RAISE EXCEPTION 'SuperAdmin map cascade/delete denied'; END IF;
END $$;

-- Anonymous Published-only SELECT baseline remains; assert exact visibility.
SET ROLE anon;
DO $$ DECLARE published_count integer; draft_count integer; BEGIN
 SELECT count(*) INTO published_count FROM public.vocabulary WHERE is_published=true;
 SELECT count(*) INTO draft_count FROM public.vocabulary WHERE is_published=false;
 IF published_count <> 1 OR draft_count <> 0 THEN RAISE EXCEPTION 'Anon visibility expected published=1,draft=0 but got %, %',published_count,draft_count; END IF;
END $$;
RESET ROLE;
