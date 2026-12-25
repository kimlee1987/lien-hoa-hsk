# HSK framework versioning and curriculum governance

**Status:** Architecture proposal; documentation only  
**Reviewed:** 2026-12-25  
**Owner:** Liên Hoa HSK product team

## Decision

Treat the examination framework/version as an explicit dimension of curriculum content. Do not infer that an existing HSK 1–9 label, vocabulary level, grammar point, lesson, or exam asset belongs to HSK 3.0 merely because its level number looks compatible.

Keep legacy/HSK 2.0 material addressable and auditable. Add HSK 3.0 material as a separate versioned curriculum track after its source, mapping, licensing, and editorial review have been verified. A cross-version mapping is an explicit reviewed relationship, not an automatic conversion.

## Verified public facts (reviewed 2026-12-25)

The Chinese Test Service Website states that the new HSK uses a **three stages, nine levels** framework. Its overview describes five skill areas: listening, speaking, reading, writing, and translation at advanced levels. The new test syllabus is organized around tasks, topics, vocabulary, grammar, and Chinese characters.

The official CTI announcement says HSK 3.0 was launched globally on **2026-12-13**. The official correspondence notice maps HSK 3.0 Levels 1 and 2 to the same numbered HSK 2.0 levels; Levels 3–6 pair the corresponding HSK level with the corresponding speaking test; and Levels 7–9 retain the HSK 7–9 designation. This correspondence is exam naming information, not proof that legacy learning content is equivalent to the new syllabus.

Official references:
- Chinese Test Service Website, HSK overview and syllabus links: https://www.chinesetest.cn/hsk
- CTI announcement, HSK 3.0 global launch on 2026-12-13: https://old.chinesetest.cn/gonewcontent.do?flag=kdnew&id=51336883
- CTI HSK 3.0 / HSK 2.0 examination-name correspondence notice: https://www.chinesetest.cn/userfiles/agreements-new/2026/11/CTI2610534-11036970.PDF

These references establish the framework facts above; they do not grant redistribution rights for syllabus or sample-test content. Do not copy official protected content into the application without a documented license/permission basis.

## Proposed content identity

Every curriculum asset should be attributable to a framework version. The following is a logical model proposal, not an approved database migration:

| Attribute | Purpose |
|---|---|
| `framework_code` | Stable family identifier, e.g. `HSK` |
| `framework_version` | Version identifier, e.g. `2.0` or `3.0` |
| `level_code` | Level within that framework; do not assume cross-version equivalence |
| `content_type` | Vocabulary, grammar, character, task, topic, lesson, skill activity, exam |
| `source_reference` | Official/source document identifier or URL |
| `source_revision` | Source edition, publication date, or checksum where available |
| `rights_status` | Unknown, review-required, licensed, permission-granted, restricted |
| `mapping_status` | Unmapped, proposed, reviewed, rejected |
| `editorial_status` | Draft, review, approved, published, rejected |

Prefer a normalized framework/version entity referenced by content records over scattered free-text labels. Preserve original source level values separately from any reviewed normalized level.

## Skill and syllabus coverage

Model the official syllabus dimensions separately so a future course can link content without flattening the framework into a single vocabulary count:

- Tasks / communicative objectives
- Topics
- Vocabulary
- Grammar
- Chinese characters
- Listening, speaking, reading, and writing activities
- Translation activities only where the applicable advanced-level requirements call for them

Do not claim a course or level is HSK 3.0-compliant until all applicable syllabus dimensions and skill outcomes have been mapped and reviewed against the official current syllabus.

## Migration and publication policy

1. Inventory existing content and record its known provenance/version. Unknown version remains `unknown`; do not silently label it HSK 2.0 or 3.0.
2. Keep current legacy records unchanged during the inventory.
3. Create a private mapping proposal with source references and reviewer notes. Do not overwrite the original level fields.
4. Validate each mapping against the official syllabus and content rights.
5. Keep imported or remapped records unpublished until editorial review is complete.
6. Publish only through the existing controlled Draft → Review → Approved → Published workflow, one reviewed release at a time.
7. Keep cross-version equivalence explicit and reversible. A rejected mapping must not alter the source record.
8. Do not run database migrations, imports, writes, or publication as part of this proposal.

## Existing legacy dataset blocker

The repository's `docs/legacy-dataset-audit.md` records that the numeric level markers in the archived vocabulary source have not been mapped to an exact HSK framework/version. Preserve that finding. Do not assign HSK 1–9 from those numeric markers without source documentation and independent validation. The existing import plan also requires provenance/licensing review and unpublished staging before any release.

## Acceptance criteria for implementation

- [ ] Curriculum selector can distinguish framework and version.
- [ ] Learner progress and exam records retain the framework/version used at enrollment/attempt time.
- [ ] Admin imports require source reference, version, rights status, and level-mapping status.
- [ ] Unknown provenance remains visible and cannot be published as verified HSK 3.0 content.
- [ ] Cross-version mapping has reviewer, rationale, source evidence, and status.
- [ ] Search, lesson navigation, and progress reports filter by framework/version.
- [ ] Regression tests prove no implicit 2.0 ↔ 3.0 mapping.
- [ ] Schema/RLS design receives a separate review before any migration or live database work.

## Explicit non-goals

This document does not certify existing content against HSK 3.0, reproduce the official syllabus, resolve archive licensing, authorize a database change, or authorize Staging/Production access.
