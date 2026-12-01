# M31.4.71 — First-Lock Authorization Evidence Package Index & Audit Trail

**Status:** DOCUMENT-ONLY EVIDENCE CONTROL TEMPLATE  
**Current decision:** BLOCKED / NO-GO / SECURITY HOLD  
**Branch:** `test/m31-4-4-rls-isolated`  
**Baseline reference:** M31.4.70 commit `14681708e01f006424908fc499fbca90c4d4e3ac`  

## 1. Purpose

Define a structured evidence index and audit trail for a future authorization packet. This template supports traceability, review, sanitized evidence handling, and handoff. It does not grant permission or imply that evidence has been collected or validated.

## 2. Evidence package identity

| Field | Value to complete |
|---|---|
| Package ID | `EP-FLOCK-____` |
| Package version |  |
| Request ID/version |  |
| Repository / branch |  |
| Baseline full commit SHA |  |
| Authorization ID/version |  |
| Decision Ledger ID |  |
| Package owner / role |  |
| Created timestamp (UTC) |  |
| Last reviewed timestamp (UTC) |  |
| Package status | DRAFT / INCOMPLETE / BLOCKED / READY FOR REVIEW / ACCEPTED / REJECTED |
| Scope / exclusions reference |  |

## 3. Evidence Package Index

| Evidence ID | Requirement / Gate | Evidence title | Source type | Immutable reference (file/commit/version) | Timestamp UTC | Owner role | Sanitization | Integrity reference | Reviewer | Status | Notes / disposition |
|---|---|---|---|---|---|---|---|---|---|
| EP-EV-___ |  |  |  |  |  |  | NOT CHECKED |  | PENDING |  |

Status values: PENDING, COLLECTED, SANITIZED, VERIFIED, BLOCKED, REJECTED, N/A (rationale required). Do not use VERIFIED without evidence review. Use immutable commit/file/version references where possible; do not rely solely on mutable URLs or filenames.

## 4. Traceability chain

| Link | Required reference | Validation |
|---|---|---|
| Request → Scope | Request ID/version and scope statement | Exact repository, branch, baseline, allowlist, exclusions |
| Scope → Authorization | Authorization record and decision | Authority, validity, conditions, scope match |
| Authorization → Review | Checklist/matrix version | Review status and evidence references |
| Review → Decision | Decision Ledger entry | Rationale, reviewer, outcome, timestamp |
| Decision → Conditions | Conditions Register | Owner, status, closure evidence, disposition |
| Conditions → Handoff | Handoff record | Outstanding issues, accepted scope, recipients/roles |
| Handoff → Audit | Audit trail events | Immutable refs, chronology, reviewer sign-off |

Every link must have a reference and status. Broken, missing, ambiguous, or contradictory links block readiness.

## 5. Audit Trail (append-only)

| Event ID | Timestamp UTC | Actor / role | Event type | Object ID/version | Before reference | After reference | Rationale | Evidence ref | Reviewer / status |
|---|---|---|---|---|---|---|---|---|
| AT-___ |  |  | CREATE / SUBMIT / REVIEW / DECIDE / AMEND / CONDITION-CLOSE / SUSPEND / REVOKE / EXPIRE / HANDOFF |  |  |  |  |  |

Append new events rather than silently editing prior records. Corrections create a new event identifying the corrected entry, reason, and replacement reference. Keep actor identifiers limited to approved role/name references; avoid unnecessary personal data.

## 6. Integrity and provenance references

For each evidence artifact, record the source, immutable version or commit, collection timestamp, collector role, and a digest/reference if available through an approved process. Digest generation is not performed in this milestone. A digest is a supporting integrity reference, not proof that the source or content is trustworthy by itself. Never include secret-bearing paths, tokens, credentials, or sensitive URLs.

## 7. Sanitization and evidence handling

- Remove credentials, tokens, private keys, secret values, and unnecessary personal data before evidence is stored or shared.
- Prefer redaction or approved synthetic examples; retain only what is needed to substantiate the requirement.
- Record sanitization status, method/reference, reviewer, and timestamp.
- If a secret or sensitive data is found, stop sharing the artifact, report via approved channel, and follow the authorized incident process; do not copy it into this packet.
- Evidence storage, retention, access, and deletion must follow the approved policy and authorization.

## 8. Evidence freshness and status

| Status | Meaning |
|---|---|
| PENDING | Not collected |
| COLLECTED | Artifact obtained; not yet reviewed |
| SANITIZED | Sanitization recorded; not yet verified |
| VERIFIED | Reviewer confirms source, traceability, relevance, freshness, and consistency |
| BLOCKED | Cannot be collected/verified in current scope |
| REJECTED | Evidence is invalid, contradictory, or unacceptable |
| N/A | Conditional requirement with documented rationale and reviewer approval |

Freshness is requirement-specific. Record a policy-defined expiry or revalidation trigger; if none is defined, mark freshness criteria as unresolved rather than inventing a period. Baseline, scope, approval, or environment changes require reassessment.

## 9. Auditor handoff checklist

- [ ] Package ID/version and scope are complete.
- [ ] All mandatory evidence IDs are indexed.
- [ ] Conditional evidence is present or has reviewed N/A rationale.
- [ ] Traceability chain has no broken references.
- [ ] Evidence sources and immutable references are recorded.
- [ ] Sanitization is documented and verified.
- [ ] Integrity/provenance references are recorded where applicable.
- [ ] Evidence freshness is verified or explicitly blocked.
- [ ] Decision Ledger and Conditions Register are reconciled.
- [ ] Open gaps, mismatches, and exclusions are listed.
- [ ] Independent reviewer is assigned and handoff is recorded.

## 10. Package readiness decisions

- **INCOMPLETE:** index or required evidence missing.
- **BLOCKED:** scope/authorization, freshness, data boundary, or validation cannot be confirmed.
- **READY FOR REVIEW:** all mandatory items indexed, sanitized, traceable, current, and no unresolved blocking mismatch; this is not approval.
- **ACCEPTED:** independent reviewer accepts packet completeness for the defined review purpose only.
- **REJECTED:** evidence packet fails requirements; rationale and corrective actions recorded.

Package acceptance does not authorize execution and does not imply technical gates G1–G3 passed.

## 11. Current package status (template only)

- Package ID: NOT CREATED
- Actual evidence collected: NONE RECORDED
- Sanitization checks: NOT PERFORMED
- Integrity/digest checks: NOT PERFORMED
- Traceability links: TEMPLATE ONLY
- Audit events: TEMPLATE ONLY
- Authorization: NOT SUBMITTED / NOT APPROVED
- G0: BLOCKED
- G1–G3: BLOCKED / NOT RUN
- Decision: NO-GO / SECURITY HOLD

## 12. Scope boundaries

This milestone is documentation only. No evidence collection, digest generation, lockfile creation, dependency installation, package scripts, CI execution or changes, lint/build/test, database or Supabase access, secrets retrieval, deployment, merge, or publishing. Staging and Production remain excluded. Any future activity requires explicit separate authorization.

## 13. Review fields

- Package owner: __________________ Date (UTC): __________
- Evidence reviewer: _______________ Date (UTC): __________
- Independent auditor/reviewer: _____ Date (UTC): __________
- Handoff decision: ______________________________
- Open gaps / conditions: ________________________
