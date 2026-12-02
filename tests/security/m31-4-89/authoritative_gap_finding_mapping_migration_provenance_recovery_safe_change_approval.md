# M31.4.89 — Authoritative GAP-to-Finding Mapping, Migration Provenance Recovery & Safe Remediation Change Approval

- Classification: REPOSITORY-ONLY EVIDENCE RECONCILIATION / CHANGE-APPROVAL FRAMEWORK
- Repository: kimlee1987/lien-hoa-hsk
- Branch: test/m31-4-4-rls-isolated
- Baseline HEAD: 5ca0d69fc6189b6ed5adbd3d2fbe068d7cef8c17
- Predecessor: M31.4.88
- Security posture: NO-GO / SECURITY HOLD
- Production: strictly excluded
- Method: GitHub metadata, recursive trees and tracked-file read only

## 1. Executive result

**PARTIAL PASS — authoritative mapping remains unavailable; migration provenance recovery is partial; no technical change is approved by this milestone.**

M31.4.83 defines a Finding/GAP register template but does not populate authoritative Finding records or a crosswalk for GAP-01 through GAP-07. M31.4.46 and M31.4.47 contain separate RSK and F-47 identifiers; no approved cross-reference establishes that they are equivalent to numbered GAPs. Do not invent mappings.

Repository trees were inspected at the security branch, main, feature/subscription-activation-20261201, feature/subscription-access-control-20261201 and staging-schema-audit-20261201. A candidate subscription activation migration path was located on four branch snapshots, but its mapping to the historical applied migration ID remains unverified. Two other historical migration sources were not located in those snapshots.

## 2. Evidence basis

| Artifact | Source | What it establishes |
|---|---|---|
| M31.4.83 | tests/security/m31-4-83/governance_audit_findings_register_evidence_gap_classification_remediation_accountability_framework.md | Register schema and governance; not populated authoritative GAP rows |
| M31.4.46 | tests/security/m31-4-46/security_milestone_index_consolidated_risk_register.md | RSK-01..RSK-12; not equivalent to GAP IDs absent approved crosswalk |
| M31.4.47 | tests/security/m31-4-47/repository_static_review_findings_technical_debt_inventory.md | Static findings F-47-01..F-47-07 |
| M31.4.45 | tests/security/m31-4-45/migration_provenance_source_availability_recheck.md | Previous bounded source-path checks |
| M31.4.50 | tests/security/m31-4-50/migration_provenance_authorization_blocker_closure_review.md | Three migration IDs unresolved; authorization blockers open |
| M31.4.58–59 | tests/security/m31-4-58 and m31-4-59 | Lockfile/toolchain proposal and acceptance criteria; no lockfile created |

Branch tree snapshots inspected:
- test/m31-4-4-rls-isolated — 5ca0d69fc6189b6ed5adbd3d2fbe068d7cef8c17
- main — 1aa7709d2fd42adadff6d2e50ce2f3254825dbad
- feature/subscription-activation-20261201 — 7e391d44e23937725c5ebdcc74b3f69f352a0944
- feature/subscription-access-control-20261201 — 5c03f34554379ba7e7e49fcd72959217dbf3a321
- staging-schema-audit-20261201 — 2e3fb6be3b9cf6d81a781c0878777175a55eda69

Tree presence proves path existence in those exact snapshots only. It does not prove commit ancestry, deployment history, applied SQL or live database state.

## 3. Authoritative GAP-to-Finding mapping

| GAP ID | Authoritative Finding ID | Candidate observations | Mapping decision |
|---|---|---|---|
| GAP-01 | NOT PROVIDED | F-47 / RSK candidates require adjudication | UNMAPPED |
| GAP-02 | NOT PROVIDED | F-47 / RSK candidates require adjudication | UNMAPPED |
| GAP-03 | NOT PROVIDED | F-47 / RSK candidates require adjudication | UNMAPPED |
| GAP-04 | NOT PROVIDED | F-47 / RSK candidates require adjudication | UNMAPPED |
| GAP-05 | NOT PROVIDED | F-47 / RSK candidates require adjudication | UNMAPPED |
| GAP-06 | NOT PROVIDED | F-47 / RSK candidates require adjudication | UNMAPPED |
| GAP-07 | NOT PROVIDED | F-47 / RSK candidates require adjudication | UNMAPPED |

Candidate observations are not inferred mappings; row ordering has no technical meaning. Each GAP must be linked by the authorized audit/findings owner to its source Audit ID, Finding ID, criterion/control ID, factual observation, expected condition, affected asset/environment, evidence IDs, impact, root-cause confidence, remediation action, accountable owner, verifier, closure authority and Gate/Hold impact. Until then, each GAP remains OPEN / BLOCKED and its work order remains MAPPING REQUIRED.

## 4. Migration provenance recovery

| Historical migration ID | Candidate/source found | Result |
|---|---|---|
| 20261129140815_initial_lien_hoa_hsk_schema | No exact matching path in the five inspected branch trees | SOURCE NOT LOCATED / OPEN |
| 20261201021834_vocabulary_review_workflow | No exact matching path in the five inspected branch trees | SOURCE NOT LOCATED / OPEN |
| 20261201034246_subscription_activation_20261201 | Candidate supabase/migrations/20261201_subscription_activation_system.sql exists in main, feature/subscription-activation-20261201, feature/subscription-access-control-20261201 and staging-schema-audit-20261201 snapshots | CANDIDATE LOCATED; APPLIED-ID MAPPING NOT VERIFIED |

The candidate path does not prove it is the original applied migration, that it ran under the historical ID, or that it matches live database history. Do not rename it, rewrite history, or claim it is deployed.

Required for each migration: original SQL bytes from an authoritative source/trusted archive; exact source ref/path or custody record; migration runner/deployment record linking bytes to ID; SHA-256 computed over original SQL bytes (Git blob SHA is separate); independent provenance review; semantic drift assessment only after identity is established. Never reconstruct SQL from a live schema, infer from filenames, fabricate checksums, or replay candidate SQL.

## 5. Safe remediation change proposals — NOT APPROVED

| Change ID | Related observation | Proposal | Acceptance evidence | State |
|---|---|---|---|---|
| CR-01 | F-47-01: .env.example points at Production project ref kpqvmfmcbhqdkhukknfk | Replace generic example with non-routable placeholder or approved non-production template; add fail-closed guard | No Production URL in generic example; isolated test proves guard; documented setup | PROPOSED / NOT APPROVED |
| CR-02 | F-47-02 / RSK-08: CI uses npm install; no lockfile observed in reviewed tree | Pin exact toolchain from controlled evidence; generate lockfile in clean isolated checkout; review diff; validate npm ci; then separate CI switch | M31.4.58–59 scope, supply-chain, frozen-install and CI criteria | PROPOSED / NOT APPROVED |
| CR-03 | F-47-03: no explicit typecheck/test scripts in reviewed package scripts | Add explicit gates only after meaningful tests and command behavior are confirmed | Independent typecheck/test results and reviewed CI diff | PROPOSED / NOT APPROVED |
| CR-04 | F-47-04: historical branch protection observation | Reconfirm current ruleset read-only; propose required review/checks | Current metadata and owner decision | RECONFIRM REQUIRED |
| CR-05 | F-47-05: Auth callback redirect heuristic | Define focused redirect normalization tests; no exploit confirmed | Tests for relative, root, protocol-relative, encoded and malformed paths | PROPOSED / NOT APPROVED |
| CR-06 | M31.4.50 CMS UI publication observations; backend/RLS unknown | Review server-side authorization and RLS separately; UI gating alone is insufficient | Reviewed backend enforcement and approved synthetic-only denial tests | UNKNOWN / NOT APPROVED |
| CR-07 | RSK-01 migration provenance | Recover original artifacts and deployment mappings; no schema recreation or replay | Complete provenance chain and independent review | BLOCKED / SOURCE RECOVERY REQUIRED |

F-47-01 describes a configuration-safety concern, not proof of secret disclosure or actual Production connection. F-47-05 did not confirm exploitability. CMS backend/RLS enforcement remains unknown.

## 6. Change approval record template

For each CR record: immutable CR ID; linked Finding/GAP/RSK IDs; exact files/components/environment and exclusions; baseline commit; proposed diff; intended behavior; objective acceptance criteria; impact/dependencies; test/evidence/rollback plans; implementer, accountable owner, reviewer and approving authority; exact permission scope and validity window; decision APPROVED / REJECTED / DEFERRED / BLOCKED; approver and delegation reference; UTC timestamp; implementation commit and independent verification (only after execution); residual issues and separate closure/Gate decision. No approval is pre-populated. General authorization to continue is not scoped change approval.

## 7. Decision register

| Decision | Disposition |
|---|---|
| GAP-to-Finding mapping | NOT ESTABLISHED |
| Initial schema migration provenance | OPEN / SOURCE NOT LOCATED |
| Vocabulary workflow migration provenance | OPEN / SOURCE NOT LOCATED |
| Subscription activation candidate mapping | CANDIDATE LOCATED / NOT VERIFIED |
| CR-01 through CR-07 | PROPOSED / NOT APPROVED |
| Staging security execution | BLOCKED / NOT AUTHORIZED |
| Production access | EXCLUDED |
| Finding closure / risk acceptance | NONE |
| Gate clearance / Security Hold release | NONE |
| First-Lock authorization | NONE |

## 8. Carried-forward security posture

- GAP-01 through GAP-07: OPEN / BLOCKED.
- G0: BLOCKED.
- G1: BLOCKED.
- G2: NOT RUN.
- G3: NOT RUN.
- First-Lock: NOT AUTHORIZED.
- Overall: NO-GO / SECURITY HOLD.

## 9. Scope exclusions

Repository metadata/tree and tracked-file review only. No source, .env.example, package.json, CI, migration, lockfile or branch-setting changes; no Supabase, Staging or Production access; no database query, Auth/PII inspection or secret retrieval; no SQL, migration, test, lint, typecheck, build, CI, deployment or security probe; no remediation execution, risk acceptance, finding closure, Gate clearance, Hold release, merge, publishing or First-Lock authorization.

## 10. Completion checklist

- [x] Baseline identified and five branch trees inspected.
- [x] F-47 and RSK identifiers not falsely equated with GAP IDs.
- [x] Third migration candidate path located in four branch snapshots.
- [x] First two historical migration sources remain explicitly unresolved.
- [x] Provenance requirements and safe candidate handling documented.
- [x] Seven change proposals and scoped approval template documented.
- [x] NO-GO / SECURITY HOLD preserved.
- [ ] Authoritative GAP mapping approved — NOT PERFORMED.
- [ ] Migration provenance fully recovered and independently verified — NOT PERFORMED.
- [ ] Any change request approved or implemented — NOT PERFORMED.
- [ ] Finding closure, Gate clearance, Hold release or First-Lock — NOT AUTHORIZED.