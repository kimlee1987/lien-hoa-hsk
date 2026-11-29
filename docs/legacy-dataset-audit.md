# Legacy dataset audit and safe import plan

Inspected archive: `lien-hoa-hsk-server(1).zip` (local archive, source metadata/license not included in its README).

## Contents observed
- `hskd`: 11,470 array records. Fields appear to be hanzi, pinyin, two numeric level markers, part of speech, English meaning.
- `vi`: 11,406 hanzi-keyed Vietnamese translation records.
- `chd`: 3,034 hanzi-keyed records, 11 fields each. Field 8 contains per-stroke point strings for all observed records; field 11 contains SVG-like stroke paths. Total stroke paths observed: 28,799.
- `emo`: 752 hanzi-keyed emoji values.
- `chd` intersection with `hskd`: 1,571; with `vi`: 1,571.

## Level marker counts
Field index 2: 0=501, 1=506, 2=750, 3=953, 4=972, 5=1,059, 6=1,123, 7=5,606.
Field index 3: 0=6,479, 1=150, 2=147, 3=298, 4=598, 5=1,298, 6=2,500.
The meanings of these markers and their exact HSK-version mapping are not confirmed from the archive; do not assign HSK 1-9 from them without source documentation/validation.

## Supabase target
Current `public.vocabulary` fields support hanzi, pinyin, Vietnamese/English meanings, word type, HSK level and publication flag. Existing rows should never be overwritten blindly. Use a staging table/import preview, stable dedupe keys, conflict handling, and default `is_published=false`. Keep source license/attribution review as a prerequisite to public publishing.

## Hanzi writing data
The `chd` records provide component/radical-like fields, stroke point sequences, and vector paths. It is promising for stroke animation and tracing UI. Validate field semantics, ordering, and rendering compatibility per sample before release. License/attribution is unresolved.

## Next safe steps
1. Validate provenance/license and source-specific HSK mapping.
2. Normalize a preview into a staging format; check duplicates and Vietnamese coverage.
3. Import to a staging table or unpublished records in batches with counts and reversible IDs.
4. Verify counts, nulls, duplicates, and HSK distribution.
5. Add writing-data schema and UI using validated stroke sequences, with source attribution where required.
