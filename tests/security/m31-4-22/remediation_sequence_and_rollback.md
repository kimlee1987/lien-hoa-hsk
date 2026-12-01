# Remediation Sequence & Rollback Readiness — M31.4.22

## Candidate order (staging only)
1. **Baseline capture:** grants, policies, RLS/FORCE flags, function definitions, trigger definitions, ACLs, Auth configuration; hash/version record.
2. **Provenance first:** trace live trigger/function source to migrations and resolve discrepancies before changing candidates.
3. **Role/access tests:** test current baseline and candidate least-privilege matrix, including anon/authenticated/admin/editor, ownership and cross-user cases.
4. **RLS policy candidate:** evaluate table-by-table; validate USING/WITH CHECK and update/select dependencies. No blanket FORCE RLS.
5. **Function candidate:** empty search_path, qualified objects, audit payload allowlist, NULL review status handling, function ACL behavior.
6. **Trigger candidate:** vocabulary publish INSERT + UPDATE coverage; test all conditions and legitimate app flows.
7. **Auth config candidate:** leaked-password protection in staging and UX regression.
8. **App regression:** all critical course/content/user progress/exam/writing/admin flows.
9. **Rollback rehearsal:** restore captured baseline; compare catalog and behavioral evidence.
10. **Review package:** peer review, owner approval, maintenance window, monitoring and post-change checks.

## Rollback design principles
- Rollback SQL must be prepared, reviewed, idempotence assessed, and tested against staging baseline before release.
- Capture exact pre-change definitions and ACLs; do not rely on approximate historical reconstruction.
- If schema/function rollback alone cannot restore behavior/data, identify compensating action before approval.
- Keep user data out of candidate regression; use disposable synthetic fixtures.
- Rollback must not reintroduce known vulnerabilities without explicit risk acceptance and time-limited exception.
- Production release requires separately authorized change milestone.

## Monitoring / post-change read-only checks (future authorized release)
- Verify intended grants/policies/function configs/triggers from catalog.
- Confirm anonymous published-content reads and private data denials.
- Confirm authenticated ownership and CMS roles.
- Confirm subscription event actor/payload behavior.
- Confirm vocabulary publishing gates for INSERT and UPDATE.
- Monitor errors, auth/password flow complaints, application logs and database metrics.
- Re-run read-only release gate; keep rollback owner and escalation channel documented.

## Change authorization checklist
- [ ] Staging environment owner and cost approved.
- [ ] Synthetic fixtures verified; production data absent.
- [ ] Source provenance reconciled.
- [ ] Candidate SQL and rollback reviewed.
- [ ] Supabase integration tests pass.
- [ ] Application regression passes.
- [ ] Auth configuration UX passes.
- [ ] Peer reviewer sign-off.
- [ ] Production change window and communication plan.
- [ ] Explicit owner authorization for production change.
