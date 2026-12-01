# M31.4.38 — Security Test Evidence Storage, Retention & Access Control Design

**Status:** PARTIAL PASS — design documented; live storage/configuration changes NOT AUTHORIZED.
**Branch:** `test/m31-4-4-rls-isolated`
**Scope:** Documentation-only. No storage created, no access controls changed, no files uploaded, no retention jobs/configurations applied, no Production access.

## 1. Purpose and principles
Specify secure handling for evidence from future authorized Staging security tests:
- Minimize collected data and avoid personal or secret data.
- Store only redacted evidence and sanitized summaries in shareable locations.
- Restrict raw/working evidence to explicitly approved reviewers/operators.
- Preserve traceability and integrity without claiming immutable storage unless technically verified.
- Retain only for an approved period; dispose of evidence safely at expiry.
- Separate test evidence from application production content and credentials.

## 2. Storage tiers (proposed, not provisioned)
| Tier | Content | Access | Status |
|---|---|---|---|
| A — Repo documentation | Framework, sanitized result summaries, non-sensitive evidence IDs and restricted-storage pointers | Repository contributors with repo access | Existing repo; no evidence uploaded |
| B — Restricted evidence repository | Redacted screenshots, sanitized logs, metadata, reviewer notes | Named authorized test operator/reviewer and evidence custodian, minimum necessary | Proposed; not created |
| C — Temporary working area | Short-lived capture/edit files before redaction and review | Authorized operator only | Proposed; no working files created |

Raw evidence with secrets/PII is prohibited in repository commits, issues, PRs, chat, or shared artifacts. If accidentally captured, stop sharing, restrict/remove exposure through an approved incident process, and assess whether incident escalation is required. Do not rewrite history or delete evidence without an approved process.

## 3. Access-control design
Recommended roles (least privilege):
- **Evidence Custodian:** manages storage permissions, retention schedule, disposal records; no test execution privileges required.
- **Test Operator:** can create evidence for the approved run and access only relevant folders.
- **Independent Reviewer:** read-only access to evidence and test records; can approve or request correction.
- **Project Owner / Security Gate Approver:** reviews scope and release-gate evidence; access granted only as needed.
- **Repository Contributor:** can edit documentation and sanitized summaries, not restricted evidence.

Controls to require before provisioning:
- Individual authenticated identities; no shared accounts.
- MFA where supported and required by policy.
- Folder/project scoped permissions, deny public/anonymous access.
- Read-only reviewer permissions; upload/modify limited to operator/custodian.
- Periodic access review and prompt removal when assignment ends.
- Access logs available and reviewed where the platform supports them.
- Permission changes approved and recorded.
- No secrets in access links, URLs, filenames, or commit history.

No role or access permission is presently granted or changed by this milestone.

## 4. Evidence classification
| Class | Example | Handling |
|---|---|---|
| Public-safe | Test framework, sanitized status, non-sensitive IDs | May be committed after review |
| Restricted | Redacted screenshots, sanitized detailed logs, reviewer records | Approved restricted store; need-to-know |
| Prohibited | Tokens, passwords, private keys, raw personal data, live user records | Do not collect/store/share; if encountered, stop and escalate |

Classification is proposed. The organization's applicable data policy and legal obligations must be confirmed before a live evidence repository is selected.

## 5. Retention and disposal (proposed schedule)
No retention period is assumed to be legally or organizationally approved. Before collecting evidence, the owner must approve a written schedule. Suggested default planning ranges—not policy or legal advice:
- Temporary unredacted capture/work files: delete promptly after redaction review, preferably same work session; never retain unless a specific approved exception exists.
- Redacted evidence for a test run: retain through the release decision and audit window; proposed planning period 90 days after final gate, subject to policy/contract requirements.
- Run index, approval, review, cleanup, and gate records: proposed 12 months for audit traceability, subject to policy.
- Incident-related evidence: retention determined by incident owner/legal/security process; preserve only under authorized hold.

Disposal must be documented with date, custodian, scope, method/platform confirmation, and any exceptions. Avoid claiming secure deletion where the storage platform cannot verify it. Backups and provider retention may affect deletion; confirm those terms before adopting a storage platform.

## 6. Integrity and change tracking
Recommended:
- Assign Evidence IDs per M31.4.37.
- Record file metadata (type, size, capture timestamp UTC, redaction reviewer, version).
- Calculate cryptographic hash (e.g., SHA-256) only after final redaction, in an approved local workflow.
- Keep an append-only evidence index or controlled version history, if supported.
- Corrections create a new version/record linked to the prior one with a reason; never silently replace an observation.
- Verify hash on review/download where practical.
- Hashes and version history support integrity checks but do not by themselves prove capture authenticity, immutability, or chain of custody.

No hashes of live evidence are created in this milestone because no evidence files exist.

## 7. Storage selection checklist
Before selecting/provisioning a repository:
- [ ] Owner and custodian identified
- [ ] Data classification and permitted evidence types confirmed
- [ ] Access model, MFA, logging, and public-access prevention reviewed
- [ ] Provider region, encryption, backup, and deletion behavior understood
- [ ] Retention schedule approved
- [ ] Restricted evidence and sanitized repo content separated
- [ ] Access and evidence audit trail validated
- [ ] Incident response and accidental disclosure process identified
- [ ] Independent reviewer confirms setup
- [ ] Provisioning/change approval documented

## 8. Workflow
1. Obtain explicit run authorization, scope, window, synthetic-data assurance, and permissions.
2. Capture only allowed evidence for an approved testcase.
3. Move evidence to the approved temporary workspace with restricted access.
4. Redact/minimize; review redaction.
5. Store approved evidence in restricted Tier B; generate metadata/hash after finalization if approved.
6. Add only sanitized summary and restricted pointer to Tier A.
7. Reviewer checks traceability, evidence quality, access, and cleanup.
8. Record gate decision.
9. Apply retention schedule and record disposal when due.

## 9. Stop conditions
Stop capture and restrict access if:
- Non-synthetic or personal data is encountered.
- Credentials, tokens, secrets, or sensitive raw content are captured.
- Storage becomes public or access is broader than approved.
- Environment, scope, or authorization is uncertain.
- Evidence integrity or safe redaction cannot be established.
Escalate to the owner/security contact and follow the approved incident process; do not attempt unapproved cleanup, probing, or remediation.

## 10. Current status
- Framework/design: **PASS**
- Repository documentation: **PASS**
- Restricted evidence store: **NOT PROVISIONED**
- Access controls: **NOT CONFIGURED / NOT TESTED**
- Retention policy: **PROPOSED / NOT APPROVED**
- Live evidence: **NONE**
- Security test execution: **BLOCKED**
- Production: **UNTOUCHED**

**Milestone result: PARTIAL PASS — STORAGE, RETENTION, AND ACCESS-CONTROL DESIGN READY; IMPLEMENTATION NOT AUTHORIZED. Security Gate remains NO-GO / SECURITY HOLD.**
