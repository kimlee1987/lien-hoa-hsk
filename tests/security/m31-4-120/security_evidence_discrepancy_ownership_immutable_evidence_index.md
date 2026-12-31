# M31.4.120 — Security Evidence Discrepancy Ownership & Immutable Evidence Index

**Status:** Documentation-only governance package committed. No live environment evidence collected.
**Repository:** kimlee1987/lien-hoa-hsk
**Branch:** test/m31-4-4-rls-isolated
**Pre-commit branch HEAD:** 35d3ce90e57e0e878d942f546fd4156ceaff4a72
**Pre-commit tree SHA:** 320b031c573f80150f5e5ca10b09aee4a6a88247
**Prior milestone:** M31.4.119

## 1. Fresh branch and ancestry verification

GitHub branch endpoint resolved `test/m31-4-4-rls-isolated` to commit `35d3ce90e57e0e878d942f546fd4156ceaff4a72`. Its commit tree is `320b031c573f80150f5e5ca10b09aee4a6a88247`; commit verification is unsigned/unverified and branch protection reports `protected=false`.

A fresh recursive read of that exact tree returned `truncated=false`, 404 entries: 244 blobs and 160 tree entries. These counts apply to tree `320b031c573f80150f5e5ca10b09aee4a6a88247`, not the earlier M31.4.119 pinned tree `2090949b487d2e73506877ccbd8ce984e3d6006f`. The count difference across distinct tree SHAs is expected as documentation commits add files. It does not resolve the historical same-tree count discrepancy recorded as D-119-01.

The GitHub compare endpoint reports branch status `diverged`, 233 commits ahead and 13 behind `main`; merge base is `fe9e5fa75a829c66050ff5f22c8d33920f7d7b21`; main HEAD observed as `1aa7709d2fd42adadff6d2e50ce2f3254825dbad`. No merge, rebase, reset, force-push, or branch rewrite was performed.

M31.4.119 was fetched from this branch and its blob SHA matched `92cf038d43c4b2a3e0a4bbd8ce00d66ea2c08948`.

## 2. Ownership model — roles only, no assumed assignment

No named person is assigned and no owner acceptance is implied. The repository owner must explicitly nominate the accountable people/roles in the relevant controlled record.

| Role | Accountability | Must not self-approve |
|---|---|---|
| Repository evidence custodian | Preserve Git refs, commit/tree/blob identifiers, retrieval timestamps and raw response records | Runtime security conclusions |
| Application security reviewer | Review source-level authorization, privilege boundaries and finding closure evidence | Their own remediation where independent review is required |
| Database/platform owner | Provide authoritative schema/migration provenance through an approved process | Evidence collection outside approved scope |
| Change operator | Execute only an approved change within the exact approved scope/window | Approval of own change |
| Independent reviewer | Verify change/evidence, compare expected and observed results, record exceptions | Unobserved claims |
| Security gate authority | Decide HOLD/GO using accepted evidence and residual-risk record | Waive mandatory controls without documented authority |
| Privacy/data steward | Confirm data minimization and synthetic-only handling where applicable | Expand access beyond approval |

A role becomes accountable only after owner nomination, acceptance, and recorded scope. Until then, use `UNASSIGNED`.

## 3. Immutable evidence index

Every evidence item must be append-only in the record. Corrections create a new version linked to the superseded item; never overwrite the historical observation.

Required fields:
- Evidence ID and version.
- Finding/discrepancy ID.
- Evidence class: SOURCE, OWNER_ATTESTATION, RUNTIME, REVIEW, or DECISION.
- Repository, branch/ref, commit SHA, tree SHA, exact path, blob SHA where applicable.
- SHA-256 digest of exported evidence where independently calculated; never label a Git blob SHA as SHA-256.
- Retrieval/creation time in UTC and collector role.
- Origin system and environment label, without exposing credentials or personal data.
- Scope, method, tool/API endpoint, and limitations.
- Approval reference and validity window for any controlled live evidence.
- Reviewer role, review time, disposition, and linked decision.
- Retention class, access class, and integrity-check history.

Evidence state vocabulary remains: SOURCE-VERIFIED, OWNER-ATTESTED, RUNTIME-OBSERVED, RECONCILED, UNKNOWN, NOT TESTED, BLOCKED, CONFLICT, and NOT APPLICABLE. No state may be promoted to PASS merely because an artifact or template exists.

## 4. Discrepancy ownership and closure matrix

| ID | Accountable role (pending nomination) | Required evidence | Closure / acceptance rule | Dependency | Current state |
|---|---|---|---|---|---|
| D-119-01 | Repository evidence custodian + independent reviewer | Raw recursive-tree responses, exact tree SHA, retrieval timestamps, counting method and parser/version | Re-fetch the same immutable tree SHA; preserve raw responses; explain or reproduce the count difference using a consistent count definition. If responses conflict, retain CONFLICT and document cause | None | CONFLICT |
| D-119-02 | Database/platform owner + independent reviewer | Authoritative historical DDL or traceable external schema-origin record for `public.user_roles` | Source origin, version, constraints, owner and provenance are evidenced without accessing unauthorized live data; otherwise remain UNKNOWN | DDL source recovery | UNKNOWN |
| D-119-03 | Database/platform owner + change operator + independent reviewer | Per-migration owner attestation with exact environment, migration identifier, commit/blob digest, UTC execution time, operator, reviewer and approval reference | Attestation is complete, internally consistent and independently reviewed; no inference from comments/commit messages | D-119-04 | UNKNOWN |
| D-119-04 | Database/platform owner + repository evidence custodian | Per-environment migration ledger and approved reconciliation evidence | Each migration is mapped to a specific environment and evidence item; missing entries remain UNKNOWN | D-119-03; authorization gate | UNKNOWN |
| D-119-05 | Database/platform owner + application security reviewer | Authorized read-only catalog evidence for function ownership, grants, RLS/FORCE RLS and relevant policies | Exact project/environment and collection scope are approved; evidence is minimized, reviewed and reconciled with source. No test or mutation implied | D-119-06; explicit separate authorization | BLOCKED / NOT TESTED |
| D-119-06 | Security gate authority + privacy/data steward + independent reviewer | Explicit approval record naming exact staging project, synthetic-only assurance, testcases, scope, time window, operator and reviewer | All required approvals are explicit and current before any live check or test. No identities/PII inspection | Owner approval | BLOCKED |
| D-119-07 | Repository owner / repository administrator + independent reviewer | Approved branch ruleset/protection decision and later read-only evidence of effective settings; verified signing policy | Separate approval for configuration change; after authorized change, confirm enforcement and record exceptions. This document does not change settings | Separate config approval | SOURCE-VERIFIED; CONTROL CHANGE NOT APPROVED |
| D-119-08 | Repository owner + independent reviewer | Written divergence review, identified commits/files and an owner decision on disposition | Record a decision to retain, archive, or propose a later integration. Any merge/rebase requires separate explicit approval; this milestone performs none | Owner decision | SOURCE-VERIFIED; DISPOSITION OPEN |

## 5. Dependency and gate model

```text
D-119-01 ──> evidence-count integrity
D-119-02 ──> authoritative role schema provenance
D-119-03 ──> D-119-04 migration-to-environment mapping
D-119-06 ──> D-119-05 authorized runtime/catalog evidence
D-119-07 ──> branch governance decision (separate config approval)
D-119-08 ──> branch divergence disposition (no integration here)
```

D-119-05 and D-119-06 remain blocked. D-119-07 and D-119-08 are governance decisions, not permission to modify repository settings or branch history.

## 6. Evidence integrity and retention controls

1. Pin every source observation to immutable commit/tree/blob identifiers.
2. Store raw API responses and a normalized summary separately; retain the retrieval timestamp and endpoint.
3. Calculate an independent SHA-256 digest for exported evidence where supported; record the algorithm and exact byte representation.
4. Restrict access by role and minimum necessary scope; do not store secrets, tokens, user identities, or unnecessary personal data.
5. Preserve superseded evidence and link corrections rather than rewriting prior observations.
6. Record reviewer independence and conflicts of interest.
7. Define retention/deletion periods through the organization's approved policy; do not invent a retention duration here.
8. Treat unavailable, stale, incomplete, or contradictory evidence as UNKNOWN/CONFLICT, never PASS.

## 7. Current evidence status

| Area | Status |
|---|---|
| Branch HEAD and tree identity | SOURCE-VERIFIED |
| M31.4.119 file identity | SOURCE-VERIFIED |
| Recursive tree completeness at current pinned tree | SOURCE-VERIFIED (`truncated=false`) |
| Same-tree historical count discrepancy | CONFLICT |
| 40 SQL artifact manifest at M31.4.119 pinned tree | SOURCE-VERIFIED as repository inventory only |
| `public.user_roles` authoritative DDL | UNKNOWN |
| Migration deployment attestations | UNKNOWN |
| Effective database grants/RLS/function ownership | NOT TESTED / BLOCKED |
| Staging authorization and synthetic-only assurance | BLOCKED |
| Branch protection/signature enforcement | SOURCE-VERIFIED as currently reported disabled/unverified; no config change authorized |
| Branch divergence disposition | OPEN |

## 8. Hard boundaries

Production project ref `kpqvmfmcbhqdkhukknfk` is excluded and was not accessed. Staging project ref `nacgwurchpnqdjrnmbaj` was not accessed or reconfirmed for testing. No identities/PII were inspected. No database reads/writes, SQL execution, migrations, Auth/account changes, provisioning, secrets retrieval, active tests, synthetic writes, deployments, merges, publishing, branch protection changes, or remediation occurred.

Any future live read-only check or test requires explicit scoped owner approval that identifies the exact project, synthetic-only assurance, testcase/scope, window, operator, reviewer and permission. Remediation and configuration changes require separate approval.

## 9. Security gate

**NO-GO / SECURITY HOLD.** This package assigns governance roles and closure criteria only. It does not close any discrepancy, establish effective runtime controls, or constitute a security pass.

## 10. Next milestone

**M31.4.121 — Evidence Index Schema Validation Rules & Change-Control Decision Workflow**

Continue documentation-only work: define machine-checkable required fields, immutable version transitions, reviewer independence checks, stale-evidence handling and a decision workflow. Do not add executable validation code or change repository configuration without separate authorization.
