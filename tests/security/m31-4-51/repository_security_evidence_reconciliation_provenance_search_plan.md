# M31.4.51 — Repository Security Evidence Reconciliation & Provenance Search Plan

**Status:** PARTIAL PASS — repository metadata/doc reconciliation completed; provenance recovery remains open.  
**Gate:** NO-GO / SECURITY HOLD. No runtime, Staging, or Production access.

## 1. Scope and safety
Read-only GitHub repository review of `kimlee1987/lien-hoa-hsk`, branch `test/m31-4-4-rls-isolated`. No Supabase access, identity/PII inspection, tests, writes to database, migrations, secrets, config changes, deployment, merge, publish, or remediation.

## 2. Branch/head verification
- Branch endpoint read-back: `test/m31-4-4-rls-isolated`
- Current head: `c6cc66db88e6858a784444b43f938c92ed0982d7` (M31.4.50)
- Parent: `a748ca606895bee753185d166626001dcaccb155` (M31.4.49)
- Branch list returned 9 branches; the observed branch metadata reports all listed branches as unprotected. This is repository metadata only; it does not establish complete protection/ruleset coverage.
- Tags endpoint attempt returned 404 through the connector; tag inventory therefore **not verified**.

## 3. Milestone reconciliation
Verified from branch commit history:
- M31.4.41: commit `60e3598a3b86` — “consolidate M31.4.41 authorization review package”
- M31.4.43: commit `132f5b10d373` — “add M31.4.43 authorization version control”
- M31.4.44: `532a996cbb2a`
- M31.4.46: `d0bfb9ddd400`
- M31.4.47: `6013dc03731d`
- M31.4.48: `95155cc19c8f`
- M31.4.49: `a748ca606895`
- M31.4.50: `c6cc66db88e6`

**M31.4.42 remains unverified**: no commit with that milestone identifier was established in the bounded history/search performed. Do not infer that it never existed; it may be in another branch, archived copy, or chat-only record. Commit search for milestone labels returned no results, which is a search limitation, not proof of absence.

## 4. Migration provenance inventory
Three migration artifacts remain unresolved in the current evidence package:
1. `20261129140815_initial_lien_hoa_hsk_schema`
2. `20261201021834_vocabulary_review_workflow`
3. `20261201034246_subscription_activation_20261201`

Exact-name repository code-search attempts returned no matches. The observed `supabase/migrations` directory listing on the current branch did not establish these three files. Code search is default-branch/index-dependent and migration directory listing was branch-scoped; neither result proves absence from all refs, repository history, backups, or deployed systems. No live schema or Production source was consulted.

## 5. Bounded provenance recovery plan
**Allowed source inventory (read-only):**
- Current branch tree and migration directory; verify pagination/completeness when API access allows.
- Repository branches (observed list) and branch heads; tags remain unavailable through the current connector endpoint.
- Commit history for migration IDs, file names, migration timestamps, and related feature branches.
- GitHub code search, explicitly noting its indexing/default-branch limitation.
- Owner-provided trusted archive/export or original source bundle (not yet provided/reviewed).

**Recovery acceptance criteria for each SQL artifact:**
1. Original SQL file recovered from a trusted source, with provenance recorded (source URL/ref, commit, path, acquisition timestamp, custodian).
2. Compute SHA-256 of the exact recovered bytes; record filename, size, and hash. Git blob SHA is not interchangeable with SHA-256.
3. Independent reviewer checks SQL semantics, ordering/dependencies, grants, RLS policies, functions/triggers, and destructive operations.
4. Establish intended migration runner/deployment mapping and whether/when the artifact was applied—without querying Production.
5. Compare recovered source against independently supplied trusted artifact/history. Do not reconstruct “original SQL” from live database schema or memory.
6. Owner and reviewer sign off on evidence record; only then may authorization gates be reconsidered.

## 6. Evidence storage and search caveats
- Store provenance evidence in a restricted repository evidence directory or approved secure archive; avoid including credentials, customer data, or PII.
- Preserve immutable original artifacts separately from analysis notes; record checksums and access history.
- GitHub API endpoint limitations observed: tag refs endpoint 404; milestone-specific commit search returned no results; branch metadata and recent commit history were available.
- Current branch commit history did verify M31.4.41 and .43, correcting the earlier index's uncertainty for those two. M31.4.42 is still unresolved.

## 7. Authorization blockers (unchanged)
- Production Supabase ref `kpqvmfmcbhqdkhukknfk` remains strictly excluded.
- Staging ref `nacgwurchpnqdjrnmbaj` has not been accessed in this milestone.
- Synthetic-only status, exact test scope/cases, operator/reviewer, window, evidence retention, cleanup/rollback, stop criteria, and scoped permissions remain unconfirmed.
- No live tests, remediation, configuration changes, CI/build checks, or deployment were performed.
- Security gate remains **NO-GO / SECURITY HOLD**.

## 8. Next safe step
Continue doc-only repository review and static backlog planning. For provenance recovery, seek the original trusted SQL source/artifact plus owner confirmation; keep live Staging work blocked until all scope/authorization gates are explicitly satisfied.
