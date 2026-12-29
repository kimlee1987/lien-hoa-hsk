# M31.4.118 — Migration Ledger Evidence Requirements & Owner-Attestation Governance Package

**Status:** DOCUMENTATION PACKAGE COMMITTED — evidence requirements defined; no deployment or database state verified.

**Repository:** `kimlee1987/lien-hoa-hsk`  
**Branch:** `test/m31-4-4-rls-isolated`  
**Pre-commit branch head:** `74ede23e5181fc1e26bc453bd4a1786f84baf41c`  
**Prior milestone:** M31.4.117  
**Review mode:** Read-only GitHub source/history review plus documentation-only commit. No live environment access, SQL execution, tests, remediation, or configuration changes.

## 1. Branch and evidence baseline

The GitHub connector confirmed that the repository exists, is public, and that the named security branch exists. A compare from the M31.4.116 commit `cb8a47a788970cad92951eb7e85a0b917b0e995a` to the named branch returned exactly one commit and one added file: M31.4.117 at `74ede23e5181fc1e26bc453bd4a1786f84baf41c`. The M31.4.117 file was fetched from the branch and its blob SHA matched the previously recorded value `4676860b02a340624e646884c8f2a261bdfc63da`.

This is branch/file provenance only. It is not proof of deployment state, database schema, effective RLS, or runtime authorization.

## 2. Required separation of evidence ledgers

Maintain three ledgers that must never be silently merged:

### A. Repository artifact ledger

Required fields:

| Field | Requirement |
|---|---|
| Repository | Full owner/name |
| Branch/ref | Exact branch or immutable commit SHA |
| Commit SHA | Commit containing the artifact |
| Tree SHA | Tree object for the pinned commit |
| Path | Exact repository-relative path |
| Blob SHA | Git blob identifier returned by GitHub |
| Artifact digest | SHA-256 of the exact retrieved bytes, if independently computed |
| Classification | Executable migration, comment-only record, draft, test, rollback, seed, policy artifact, or other |
| Source history | Per-path introducing/relevant commit SHA and message |
| Retrieval | UTC timestamp, retrieval method, reviewer |
| Limitations | Missing history, truncation, unresolved source, or parsing caveat |

A Git blob SHA is not to be labelled a SHA-256 file digest unless independently established as such. A commit message or directory location is not a deployment receipt.

### B. Owner-attested deployment ledger

Required fields for each claimed application:

| Field | Requirement |
|---|---|
| Environment | Explicit project name and environment classification |
| Project identity | Exact project reference, recorded only in an access-controlled owner-approved record |
| Migration identity | Exact migration identifier and filename |
| Artifact identity | Commit SHA, blob SHA, and independently computed SHA-256 digest |
| Applied timestamp | UTC timestamp from an authoritative execution record |
| Operator | Named accountable operator |
| Reviewer | Separate reviewer where required by policy |
| Approval | Change/approval reference and scope |
| Execution result | Exact success/failure/partial result with source record |
| Idempotency/retry | Whether a retry occurred and how it was reconciled |
| Attestation | Owner identity, attestation timestamp, and evidence location |
| Exceptions | Any manual SQL, drift, out-of-band change, or uncertainty |

Owner attestation is evidence of an accountable claim; it is not a substitute for independently authorized database-state evidence when that is required by the acceptance criteria.

### C. Database-state evidence ledger

Only create this ledger after separate, explicit authorization for the exact environment and scope. It must record:

- Approved project reference and environment.
- Confirmation that the target contains synthetic-only data, if applicable.
- Approved read-only query/testcase identifiers and exact data scope.
- Authorization reference, time window, operator, and reviewer.
- Collection tool/version, UTC collection time, query or procedure digest, and output digest.
- Catalog objects and policy/function/grant facts actually observed.
- Redaction and PII-exclusion confirmation.
- Known blind spots and collection errors.
- Reviewer conclusion distinguishing observed facts from interpretation.

No database-state evidence is available from this run. Do not populate this ledger using assumptions, repository comments, or migration filenames.

## 3. Migration reconciliation decision rules

Use the following state vocabulary consistently:

- **SOURCE-VERIFIED:** exact artifact content and Git identity retrieved from a pinned repository ref.
- **OWNER-ATTESTED:** owner supplied a traceable deployment statement with required metadata.
- **RUNTIME-OBSERVED:** an explicitly authorized, scope-limited live observation produced evidence.
- **RECONCILED:** artifact, owner attestation, and required runtime evidence agree.
- **CONFLICT:** evidence disagrees; preserve both records and open a discrepancy.
- **UNKNOWN:** evidence is absent or insufficient.
- **NOT TESTED / BLOCKED:** no authorized test or live check was performed.
- **NOT APPLICABLE:** reason documented and approved by the evidence owner.

Never convert UNKNOWN, NOT TESTED, BLOCKED, or CONFLICT into PASS. A migration's presence under `supabase/migrations/`, a “Track applied” commit title, or a SQL header claim is not enough to mark it applied.

## 4. Minimum owner-attestation checklist

An attestation is incomplete if any required item is missing:

- [ ] Exact project/environment named.
- [ ] Exact migration identifier and filename supplied.
- [ ] Artifact commit SHA and blob SHA supplied.
- [ ] SHA-256 digest of the exact artifact bytes supplied.
- [ ] Applied timestamp in UTC supplied.
- [ ] Operator and reviewer identified.
- [ ] Approval/change reference supplied.
- [ ] Execution outcome and authoritative evidence location supplied.
- [ ] Manual/out-of-band changes and retries disclosed.
- [ ] Owner explicitly states whether the record is complete or contains uncertainty.

Do not request, retrieve, or store secrets, credentials, access tokens, or personal data in this ledger.

## 5. Current repository findings carried forward

The bounded source review in M31.4.116–117 recorded 40 SQL blobs in its pinned snapshot: 13 under `supabase/migrations/`, 24 under `tests/security/`, one draft under `docs/migrations/drafts/`, one SuperAdmin policy/function artifact, and one commented bootstrap template.

The reviewed migration directory included five executable seed/DML files, four schema/index DDL files, three policy DDL files, and one comment-only historical record. These categories describe source content, not deployment state.

The source review did not locate authoritative `CREATE TABLE public.user_roles` DDL in the reviewed SQL artifacts. The two review/Staging-oriented RLS artifacts were not executed. No migration ledger, database catalog, or live environment was queried.

## 6. Governance and branch-integrity recommendations

These are recommendations only; no repository settings were changed.

- Protect the security branch with a review-based workflow appropriate to the team's operating model.
- Consider requiring pull requests, at least one independent approval, resolution of review conversations, and required status checks.
- Consider requiring verified signed commits and preventing force pushes/deletion on branches where those controls are appropriate.
- Define narrowly scoped bypass actors and periodically review bypass use.
- Ensure required status-check names are stable and unique.
- Record policy owner, effective date, review cadence, and exception process.
- Do not apply branch protection or ruleset changes without a separately approved configuration-change request.

GitHub's current public documentation states that branch protection can require pull-request reviews, status checks, conversation resolution, signed commits, linear history, and restrictions on force pushes/deletion. Repository administrators or roles with repository-rule editing permission can manage rules. Rulesets can layer multiple policies and expose active rulesets to users with read access.

References (retrieved 2026-12-29):
- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/about-protected-branches
- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-protected-branches/managing-a-branch-protection-rule
- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/about-rulesets
- https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets

## 7. Security boundary and outstanding blockers

- Production project ref `kpqvmfmcbhqdkhukknfk`: EXCLUDED; not accessed.
- Staging project ref `nacgwurchpnqdjrnmbaj`: not accessed; synthetic-only assurance remains unconfirmed.
- No SQL, migrations, tests, database reads/writes, Auth/account changes, provisioning, secrets retrieval, deployments, merges, publishing, or remediation.
- No identities or PII inspected.
- No read-only live environment checks performed.
- No branch protection or ruleset configuration changed.

Outstanding evidence gaps: owner-attested migration deployment records, authoritative role-table DDL provenance, function ownership/effective grants, effective RLS, runtime authorization, and audit-backend evidence.

**Security gate: NO-GO / SECURITY HOLD.** Documentation completion does not establish runtime security.

## 8. Next milestone

**M31.4.119 — Migration Evidence Reconciliation Matrix & Discrepancy Register**

Build a documentation-only matrix mapping every SQL artifact to the three ledgers, assign explicit UNKNOWN/NOT TESTED states where evidence is absent, and record source-history conflicts without querying or changing any environment.
