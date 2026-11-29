# Legacy vocabulary dataset integration (safe import plan)

## Scope and source
The legacy archive contains a private JSON dataset with top-level collections `hskd`, `vi`, `chd`, and `emo`. The observed `hskd` collection has 11,470 entries; source data is not committed to this repository and must not be published as raw data.

## Non-negotiable gates
- Confirm dataset license/ownership and redistribution rights before importing into production or publishing learner-facing content.
- Keep raw archive outside Git and outside public deployment artifacts.
- Never log source rows or personally identifying data. Use aggregate validation reports only.
- Do not infer HSK 1–9 level mapping from numeric source fields until a mapping is documented and checked.
- Import first into a private staging table; production publication requires editorial review.
- Preserve source files and database records; importer must be idempotent and non-destructive.
- No paid services, upgrades, or secrets in source control.

## Proposed normalized record
- `source_id`: stable identifier derived from source position/key (not a learner identifier)
- `simplified`: Chinese headword
- `pinyin`: pronunciation
- `source_level`: original level value, retained as metadata pending validation
- `part_of_speech`: source POS label
- `definition_en`: source English gloss, rights review required
- `definition_vi`: Vietnamese definition, if present and validated
- `traditional`: traditional form, if present
- `example` / `example_translation`: optional reviewed example fields
- `content_status`: draft, reviewed, published, rejected
- `source_version`: dataset version/checksum recorded outside the public repository

## Validation pipeline
1. Parse without writing or printing source entries.
2. Check encoding, required fields, type consistency, and empty values.
3. Report counts by source level and part of speech, duplicate headwords, and malformed rows (aggregate counts only).
4. Preserve source-level metadata; do not automatically relabel to HSK 1–9.
5. Generate a private staging import file and checksum.
6. Import with upsert keyed by stable source ID; dry-run is default.
7. Verify counts and duplicates after staging import.
8. Editorially review mapping, definitions, licensing, and sample coverage.
9. Publish only reviewed records using an explicit release flag.

## Implementation sequence
- [ ] Create a local-only, dry-run parser/validator (raw data excluded from Git).
- [ ] Add a staging schema after reviewing existing database schema and RLS policies.
- [ ] Build idempotent importer with batch limits and rollback strategy.
- [ ] Add vocabulary search UI against reviewed/public records.
- [ ] Add release workflow and dataset provenance documentation.

## Current status
Plan only. No dataset was uploaded, imported, or published by this document. Rights, level mapping, and Supabase schema/policy review remain blockers for production import.
