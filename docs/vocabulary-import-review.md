# Liên Hoa HSK — Vocabulary Import Review

## Import status (verified 2026-12-01)
- Anki CSV source contained 10,930 rows.
- Local importer skipped duplicates and successfully inserted 10,780 draft vocabulary records.
- Imported rows remain `is_published=false`; they are not learner-facing.
- Source tags in the deck: HSK 1–7 only. HSK 7 contains 5,597 entries; the source does not separately identify HSK 8 or HSK 9, so those levels must not be inferred from this deck.
- Supabase was queried after import. Current counts from that query: HSK 1 draft 365 + published 150; HSK 2 draft 763; HSK 3 draft 941; HSK 4 draft 969; HSK 5 draft 1,057; HSK 6 draft 1,118; HSK 7 draft 5,597. The database totals 10,810 draft and 150 published rows (10,960 total).

## CMS route
- `/admin/vocabulary-import` is a read-only review page for draft vocabulary.
- It shows an exact draft count, a preview of up to 500 rows, basic completeness checks, search, and HSK filters.
- The preview table renders at most 200 rows at a time.
- No publication action is provided. Content stays draft pending editorial review.
- The CMS sidebar links to this route.

## Data fields
The import fields include simplified Hanzi, Hán-Việt reading (not Traditional Chinese), Pinyin, Vietnamese meaning, source tag/sequence/note ID, and optional audio filename. Audio links are not created by the import. Source licensing and commercial reuse rights remain unverified and must be checked before publication.

## Next review steps
1. Validate database access through the admin role/RLS in the preview page.
2. Review duplicate/meaning quality, Hán-Việt field interpretation, and missing fields.
3. Obtain verified HSK 8–9 curriculum data before assigning those levels.
4. Verify source licensing, especially translations and audio, before public or commercial release.
5. Only publish content after editorial review; this import route intentionally has no bulk-publish control.
