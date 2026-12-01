# M31.4.44 — Security Governance Closure & Long-Term Maintenance Roadmap

**Status:** PARTIAL PASS — governance roadmap and maintenance controls created; operational validation remains blocked/unverified.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Repository read-only review plus documentation commit. No live database/environment access, active tests, writes, migrations, Auth/account changes, provisioning, secrets, deployment, merge, publishing, or Production access.

## 1. Repository baseline reviewed
- Repository: `kimlee1987/lien-hoa-hsk`; default branch reported as `main`.
- Security track branch exists: `test/m31-4-4-rls-isolated`.
- Project stack in README/package manifest: Next.js App Router, React, TypeScript, Tailwind CSS, Supabase Auth/Postgres/RLS, Vercel target.
- Package scripts observed: `dev`, `build`, `start`, `lint`. No dedicated test/typecheck script was present in the reviewed package manifest.
- Recent main-branch commit statuses included a successful Vercel status context. This is deployment-provider status evidence only; it does not prove application acceptance, security regression, database migration safety, or the current deployment is healthy.
- Prior M31.4.34–43 documents are referenced in the track and fetched in prior audits. This milestone does not repeat live checks or tests.

## 2. Governance objective and gate
Maintain security assurance over changes, content, roles, RLS, dependencies, evidence and deployment. Governance is continuous and evidence-based. Current gate remains **NO-GO / SECURITY HOLD** for live Staging security execution because owner authorization and synthetic-only assurance remain unconfirmed. Production is excluded.

## 3. Long-term review cadence (proposed; owner approval required)
| Cadence | Review | Evidence/output | Trigger/owner |
|---|---|---|---|
| Per change / PR | Risk classification, RLS/auth/migration/content publishing, secrets, dependencies | PR checklist, reviewers, CI links | Maintainer + reviewer |
| Every release | Release manifest, migration provenance, rollback/forward-fix plan, content approval | Release record, hashes, approval | Release owner |
| Monthly | Security backlog, access/role design, dependency updates, evidence inventory, deployment posture | Monthly review record | Security/maintainer |
| Quarterly | Role matrix, least privilege, RLS coverage, account lifecycle, incident/rollback drills (approved test environment only) | Review record and action list | Security reviewer |
| Semiannual | Threat model, data classification/retention, third-party integration review, recovery plan | Threat-model revision | Project owner/security |
| On incident | Stop, contain, preserve/redact evidence, review scope and authorization | Incident record | Incident owner |
| Before Staging test | Exact project/ref, synthetic-only assurance, approved test scope/window/operator/reviewer, permissions, evidence/cleanup plan | Authorization gate record | Owner + reviewer |

These cadences are recommendations, not established policy or completed activities.

## 4. Continuous controls
### 4.1 Branch/release provenance
- Keep security documentation and remediation candidates isolated on reviewed branches.
- Record repository, branch, commit SHA, artifact/blob SHA, source mapping, reviewer and decision for security changes.
- Never infer deployed migration identity from file name or Git SHA alone.
- Maintain unresolved migration mapping ledger until original SQL, source mapping, artifact hashes and semantic diff are evidenced.

### 4.2 Database/RLS/Auth
- Require review of schema, grants, RLS enabled/forced state, policies, function owner/security mode/search_path, trigger behavior, indexes, and migration reversibility.
- Test permissions by role and expected deny as well as allow; distinguish design from execution.
- Any Auth/JWT/PostgREST behavior must be verified only in a specifically approved synthetic Staging scope.
- Do not inspect identities or PII to establish synthetic-only assurance; use owner attestation and a privacy-safe method.

### 4.3 Content governance
- Curriculum workflow remains Draft → Review → Approved → Published.
- No publishing without content review/approval and rights/source checks.
- Preserve content version, reviewer, status transitions and rollback/retraction reference.
- Sample/demo content must be clearly labeled and never represented as reviewed/published production curriculum.

### 4.4 Dependency and supply chain
- Review dependency updates and lockfile diffs; prefer supported versions and changelog evidence.
- Use automated advisory checks only when available and scoped to repo.
- Verify package scripts and CI configuration before running untrusted commands.
- No secret retrieval; report suspected exposed credentials without reproducing them and use approved rotation workflow.

### 4.5 Deployment/release
- Deployment checks are not acceptance tests. Record deployment ID, commit, target environment, build result and health evidence separately.
- No Production deployment or DNS/payment/irreversible operation under this milestone.
- Staging deployments require environment authorization, cost approval if applicable, and non-destructive rollback plan.

### 4.6 Evidence lifecycle
- Use M31.4.37 evidence IDs and M31.4.38 storage model.
- Store only minimized, redacted evidence in approved restricted storage; public repository should contain templates and sanitized summaries.
- Proposed retention periods from design documents are not approved policy; owner must establish retention and deletion requirements.
- Keep approval history append-only; revision/scope changes invalidate stale authorization.

## 5. Maintenance checklist
### Repository hygiene
- [ ] Branch/commit identified; changes scoped and reviewed.
- [ ] Build/lint/typecheck/test scripts inventoried; outcomes accurately recorded.
- [ ] Lockfile/package changes reviewed; advisories triaged.
- [ ] No secrets or personal data added.
- [ ] CI/deployment status and actual target are distinguished.

### Security architecture
- [ ] Auth/session boundaries and role matrix current.
- [ ] RLS coverage and policy changes reviewed.
- [ ] Privileged functions reviewed for owner, SECURITY DEFINER, search_path, grants.
- [ ] Trigger and audit semantics reviewed.
- [ ] Deny-path cases designed and evidence mapped.
- [ ] Migration provenance, reversibility, rollback/forward-fix documented.

### Learning content
- [ ] Draft/review/approved/published state and permissions verified.
- [ ] Source/licensing and accuracy reviewed.
- [ ] Demo/sample data clearly labeled.
- [ ] Publishing/retraction traceability available.

### Operations
- [ ] Environment identity and boundary confirmed.
- [ ] Staging synthetic-only assurance and authorization gates complete before tests.
- [ ] Evidence storage/access/retention approved.
- [ ] Cleanup, rollback, stop and incident escalation plans reviewed.
- [ ] Deployment verification and acceptance evidence separate.
- [ ] Production remains out of scope unless a distinct explicit change authorization exists.

## 6. Priority backlog
| Priority | Work item | Current state | Next safe action | Gate |
|---|---|---|---|---|
| P0 | Staging authorization and synthetic-only assurance | Pending | Maintain owner decision package; no live checks | Owner authorization |
| P0 | Migration source/provenance closure for unresolved migrations | Unknown/unmapped | Repository-only artifact/source inventory; never reconstruct live SQL | Evidence review |
| P1 | CI quality gates (build, lint, typecheck, tests) | Manifest scripts reviewed; no test/typecheck scripts listed | Design pipeline and scripts; execution requires safe local/dev context | Tool/runtime availability |
| P1 | RLS/Auth/PostgREST regression matrix | Design R-01–R-30 exists | Keep test evidence ledger ready; execution blocked | Staging authorization |
| P1 | Content approval controls | Workflow documented | Static review of CMS paths and governance | Review scope |
| P2 | Dependency/security maintenance | No fresh full audit performed here | Schedule advisory/dependency review | Repo-only |
| P2 | Evidence store and retention policy | Design only | Owner approval for store/access/retention | Provisioning authorization |
| P2 | Deployment observability and rollback | Not independently verified | Document verification criteria; avoid live changes | Environment authorization |

## 7. Current risk register
| Risk | Status | Mitigation/owner action |
|---|---|---|
| Unknown deployed migration provenance | OPEN | Source mapping, hashes, semantic diff and review |
| Staging synthetic-only status unconfirmed | BLOCKER | Owner attestation/privacy-safe verification |
| RLS/Auth regression not tested in Staging | NOT TESTED | Exact approval gate then scoped tests |
| Leaked password protection previously noted disabled | OPEN / prior observation | Owner-directed configuration change with separate approval; not changed |
| Evidence store not provisioned | OPEN | Approve restricted storage/access/retention |
| No dedicated typecheck/test script observed in package manifest | TECHNICAL DEBT | Define quality gates; do not imply tests ran |
| Curriculum sample/seed content vs published content distinction | OPEN GOVERNANCE | Maintain labeling and approval workflow |

## 8. Decision and stop conditions
- Continue Tier A documentation and repository review.
- Read-only live checks, active tests, synthetic writes, remediation, configuration, deployment, provisioning, merges and publishing remain subject to scoped approvals and environment confirmation.
- Stop if environment or data classification is unclear, Production could be involved, secrets/PII appear, scope/time/permission differs, unexpected changes occur, or rollback/evidence handling is uncertain.
- Never mark blocked/not-tested controls PASS.

## 9. Milestone result
**PARTIAL PASS — LONG-TERM SECURITY GOVERNANCE ROADMAP AND MAINTENANCE CHECKLIST CREATED; OPERATIONAL CONTROLS ARE NOT CLAIMED VERIFIED.**

Security Gate remains **NO-GO / SECURITY HOLD**. No live security validation occurred. Production remains untouched.
