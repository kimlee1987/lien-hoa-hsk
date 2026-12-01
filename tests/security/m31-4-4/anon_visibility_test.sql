-- M31.4.7 anon visibility check executed as anon login after exact migration.
DO $$
DECLARE published_vocab int; draft_vocab int; published_curr int; draft_curr int;
BEGIN
 SELECT count(*) INTO published_vocab FROM public.vocabulary WHERE is_published=true;
 SELECT count(*) INTO draft_vocab FROM public.vocabulary WHERE is_published=false;
 SELECT count(*) INTO published_curr FROM public.curriculum_versions WHERE status='published';
 SELECT count(*) INTO draft_curr FROM public.curriculum_versions WHERE status='draft';
 IF published_vocab<>1 OR draft_vocab<>0 OR published_curr<>1 OR draft_curr<>0 THEN
  RAISE EXCEPTION 'Anon SELECT boundary failed: vocabulary pub/draft %,%; curricula pub/draft %,%',
  published_vocab,draft_vocab,published_curr,draft_curr;
 END IF;
 RAISE NOTICE 'M31.4.7 anon published-only SELECT PASS';
END $$;
