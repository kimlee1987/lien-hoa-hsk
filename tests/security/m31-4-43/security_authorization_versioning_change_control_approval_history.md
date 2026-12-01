# M31.4.43 — Security Authorization Package Versioning, Change Control & Approval History

**Status:** PARTIAL PASS — version/change-control policy and append-only decision ledger template established; approvals remain pending.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Documentation-only. No tests, live environment checks, writes, migrations, Auth/account changes, provisioning, secrets, deployments, merges, publishing, or Production access.

## 1. Objective
Define version control and approval-history handling for security authorization packages so that any scope, environment, testcase, operator, time-window, permission, evidence, cleanup, or reviewer change invalidates stale approval and requires re-review.

## 2. Version model
Use semantic document versions:
- **MAJOR:** materially changes authorization boundary, risk model, test scope, or tier permissions; prior approvals are invalidated.
- **MINOR:** adds/removes test cases, evidence requirements, environment conditions, operators/reviewers, or cleanup steps; approval must be refreshed for affected scope.
- **PATCH:** editorial correction that does not alter scope, risk, permissions, execution criteria, or decision meaning. Reviewer should confirm classification.

Each authorization package records:
- package ID and version;
- branch, commit SHA and file/blob identifiers;
- environment project/ref (reconfirmed immediately before any approved action);
- scope/testcase IDs and tier;
- approved window/time zone;
- named operator and independent reviewer roles;
- evidence handling and retention;
- cleanup/rollback and stop conditions;
- owner decision and expiry/revalidation trigger.

## 3. Approval lifecycle
`DRAFT → REVIEW → APPROVED (scoped and time-bounded) → EXPIRED / REVOKED / SUPERSEDED`
- Draft/review is documentation state only.
- Approval is valid only for exact version, environment, scope, operator, reviewer, time window and tier.
- Any material change creates a new revision and returns to REVIEW.
- No approval is implied by silence, previous approvals, or user’s general autonomous-work preference.
- Expiry: approval expires at the end of its approved window; any re-use requires revalidation and renewed approval.
- Revocation: owner/security reviewer may revoke; record revocation time/reason, and stop pending activities.
- Superseded revisions are preserved for traceability but must not be used as current authorization.

## 4. Change classification and approval refresh
| Change | Classification | Approval effect |
|---|---|---|
| Formatting/editorial-only | PATCH candidate | Reviewer verifies no semantic change |
| Test ID add/remove/change | MINOR or MAJOR based on scope | Refresh scope approval |
| Project/ref/environment change | MAJOR | Entire authorization invalid; reconfirm target |
| Operator or reviewer change | MINOR | Refresh role assignment/approval |
| Window/timezone change | MINOR | Refresh time approval |
| Permission/tier/write capability change | MAJOR | New explicit approval |
| Fixture/data type change | MINOR/MAJOR | Reconfirm synthetic-only and privacy |
| Evidence store/access/retention change | MINOR | Refresh evidence handling approval |
| Cleanup/rollback change | MINOR/MAJOR | Refresh plan and authority |
| Risk boundary/Production exclusion change | MAJOR | Re-review; Production remains excluded by project guardrail |

## 5. Append-only approval history template
Do not overwrite prior decisions. Create a new row/record for every decision, revision, review, approval, expiry, revocation, or supersession.

| Record ID | Timestamp UTC | Package ID/version | Commit/file SHA | Event | Scope/tier | Decision | Owner | Reviewer | Window | Reason/conditions | Supersedes |
|---|---|---|---|---|---|---|---|---|---|---|
| AUTH-HIST-001 | Pending | Pending | Pending | Initial owner review | Tier A only | NO-GO / DEFER | Pending | Pending | None | Execution prerequisites unmet | None |

No sensitive personal identifiers, credentials, tokens, secrets, or raw account data in the public repository ledger.

## 6. Revalidation triggers
Revalidate before action and when:
- authorization window starts or expires;
- project/ref differs from recorded exact target;
- branch/commit/package revision changes;
- testcase scope, tier, permission, operator, reviewer, fixtures, evidence controls, cleanup, or rollback changes;
- unexpected finding, incident, or stop condition occurs;
- synthetic-only assurance is no longer clear.

## 7. Stale-approval prevention
Before any execution tier (currently blocked):
1. Resolve latest package version and branch/commit.
2. Compare authorization record to exact version and hash.
3. Confirm decision is APPROVED, unexpired, not revoked/superseded.
4. Confirm environment ref and scope exactly match.
5. Confirm operator/reviewer/window/permissions/evidence/cleanup conditions.
6. Confirm no pending material change.
7. If any mismatch: BLOCKED; no action.

## 8. Current decision snapshot
| Field | Current |
|---|---|
| Package | M31.4 security authorization |
| Version | 1.0.0 (documentation baseline proposal) |
| Environment | Staging ref must be reconfirmed; no live check authorized |
| Scope | Documentation/read-only repository review only |
| Tier | A only |
| Owner approval | Pending |
| Reviewer | Pending |
| Valid execution window | None |
| Approval | NO-GO / DEFER |
| Production | Explicitly excluded |

The proposed 1.0.0 label is package versioning metadata, not an authorization or release.

## 9. Current milestone result
**PARTIAL PASS — VERSIONING/CHANGE CONTROL/APPROVAL HISTORY DESIGN DOCUMENTED; NO APPROVAL GRANTED; EXECUTION BLOCKED.**

Security Gate remains **NO-GO / SECURITY HOLD**. No live security validation occurred.
