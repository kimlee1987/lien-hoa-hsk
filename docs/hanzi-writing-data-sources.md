# Hanzi writing data provenance and licenses

## Runtime library

- **Hanzi Writer 3.7.3** (MIT): library code for rendering character outlines, animation, and interactive stroke-order quiz.
- License copy: `licenses/HANZI-WRITER-MIT.txt`.
- Upstream: https://github.com/chanind/hanzi-writer

## Stroke dataset

- **hanzi-writer-data 2.0.1**, character stroke outlines/order derived from Make Me a Hanzi and Arphic font source data.
- License: **Arphic Public License (ARPHICPL)**. This license is distinct from the MIT license of the Hanzi Writer library.
- License copy: `licenses/ARPHICPL.TXT`.
- Upstream data: https://github.com/chanind/hanzi-writer-data
- We load per-character JSON from jsDelivr at runtime: `https://cdn.jsdelivr.net/npm/hanzi-writer-data@2.0.1/<character>.json`. The character is part of the URL request. No user account, writing ink, or practice history is sent to that CDN.
- Data availability is not guaranteed for every Unicode Han character; a missing character shows an error and is not presented as supported.

## Liên Hoa curated educational metadata

- Vietnamese radical names, mnemonics, structure labels and selected example decompositions are authored/curated for this application.
- These are educational aids; decompositions and mnemonics are not authoritative etymological claims.
- The initial radical list is a small starter list, not a complete 214-radical catalogue.
- Character catalog entries have a `reviewed` flag; unreviewed entries must not be described as verified.

## HSK linkage and learner progress

- Vocabulary linkage uses published rows in `public.vocabulary`; characters are extracted from the Hanzi field for practice selection.
- Learner sessions are stored in `public.hanzi_writing_sessions` under authenticated ownership policies. Anonymous use remains local-only.
- Catalog and radical tables are public-read; only admin/editor roles can write catalog data.

## Review before expansion

Before adding bulk character/radical datasets, review source-specific licenses and attribution obligations, preserve source/version/license metadata, validate mappings, and avoid claiming complete or certified stroke-order coverage.
