# Vocabulary CMS — Verification Checklist

## Build checks (run from the local repository root)
```powershell
npm.cmd install
npx.cmd tsc --noEmit
npm.cmd run build
```

## Admin runtime checks
- [ ] Admin account opens `/admin/vocabulary-import`; non-admin/editor is denied by AdminGuard and RLS.
- [ ] Draft list loads; HSK filter updates the result count.
- [ ] Search finds Hanzi, Hán Việt, Pinyin, Vietnamese meaning and source in the loaded page.
- [ ] Quality filter: missing-field, duplicate, source-unverified and basic-clean buckets behave as expected.
- [ ] Edit a draft; save; reload; values persist; record returns to draft.
- [ ] A duplicate Hanzi + Pinyin pair is flagged by the approval check.
- [ ] Attempt approval with missing Hanzi, Pinyin, meaning or source attestation is rejected.
- [ ] Approved record is still unpublished.
- [ ] Publish button is disabled for non-approved or source-unverified records.
- [ ] Publishing a valid approved record succeeds only for authorized admin.
- [ ] DB trigger rejects an unauthorized/invalid publish transition even if the UI is bypassed.
- [ ] Rejected record remains unpublished.
- [ ] Imported source identifiers and deck metadata remain intact after editing.

## Important safeguards
- Use a dedicated test draft; do not alter or publish production curriculum records during verification.
- Verify external source accuracy and licensing separately; the checkbox is a reviewer attestation, not automated source validation.
- Do not merge this feature branch into main or mark CMS complete until build and runtime checks are recorded.
