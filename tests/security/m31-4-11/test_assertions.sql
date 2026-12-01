-- Catalog/privilege assertions after candidate SQL. Run as postgres superuser in disposable CI.
DO $$
DECLARE p text; t text; r record; priv text;
BEGIN
  FOREACH t IN ARRAY ARRAY['hanzi_radicals','hanzi_character_catalog','hanzi_vocabulary_character_map'] LOOP
    SELECT pg_get_expr(polqual, polrelid) INTO p
    FROM pg_policy WHERE polname = CASE t
      WHEN 'hanzi_radicals' THEN 'radicals delete editors'
      WHEN 'hanzi_character_catalog' THEN 'catalog delete editors'
      ELSE 'character map delete editors' END;
    IF p IS NULL OR p ILIKE '%editor%' THEN
      RAISE EXCEPTION 'DELETE policy for % not restricted: %',t,p;
    END IF;
    FOREACH priv IN ARRAY ARRAY['TRUNCATE','TRIGGER','REFERENCES'] LOOP
      IF has_table_privilege('anon','public.'||t,priv) OR has_table_privilege('authenticated','public.'||t,priv) THEN
        RAISE EXCEPTION 'Privilege % remains on % for anon/authenticated',priv,t;
      END IF;
    END LOOP;
  END LOOP;
  IF NOT EXISTS (SELECT 1 FROM pg_proc WHERE proname='guard_vocabulary_publish' AND pronamespace='public'::regnamespace AND proconfig @> ARRAY['search_path=""']) THEN
    RAISE EXCEPTION 'guard_vocabulary_publish search_path not pinned empty';
  END IF;
END $$;
