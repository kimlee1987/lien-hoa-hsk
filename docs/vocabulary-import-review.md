# Liên Hoa HSK — Vocabulary CMS / Import Review

## Import snapshot (verified 2026-12-01)
- Anki source deck had 10,930 rows; importer inserted 10,780 draft records.
- Source tags cover HSK 1–7 only. It does not reliably separate HSK 8–9.
- Import rows remain unpublished; source metadata is retained.
- Snapshot after import: 10,810 draft / 150 published (10,960 total), including earlier draft entries.

## Route
- Admin route: `/admin/vocabulary-import`.
- 100 rows/page; HSK filter; text search on current page; quality filter (missing fields, duplicate, unverified source, basic-clean).
- Quality flags for missing Hanzi, Pinyin, Vietnamese meaning, Hán Việt, unverified source and duplicates within the loaded page. Duplicate approval check uses Hanzi plus case-insensitive Pinyin across the table.
- Edit Hanzi, Hán Việt, Pinyin, meaning, level; add notes and source-verification attestation.
- Editing resets workflow to draft. Import/source IDs remain.

## Editorial workflow
- Draft → Needs review → Approved → Published, or Rejected.
- Approval checks required fields, source attestation, and exact duplicate Hanzi+Pinyin query across the table.
- Publish is per record. No bulk publish.
- DB trigger blocks publish transition unless review_status=approved, source_verified=true, and Hanzi/Pinyin/meaning are present.
- Source checkbox is an editorial attestation, not external validation of accuracy or rights. Verify source content and licensing before public/commercial use.

## Supabase columns
`review_status`, `source_verified`, `review_notes`, `quality_flags`, `reviewed_at`, `reviewed_by`; allowed states: draft, needs_review, approved, rejected. Trigger: `vocabulary_publish_guard`.

## Verification still pending
- Local TypeScript/build.
- Admin/RLS integration test: edit-save, duplicate detection, approval/rejection, publish.
- Source licensing and HSK alignment; don't infer HSK 8–9 from this deck.
