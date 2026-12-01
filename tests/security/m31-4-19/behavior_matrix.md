# Behavior test matrix (run in isolated Supabase with disposable fixtures)
1. Publish transition with approved + source_verified=true + required text: succeeds.
2. Publish transition review_status='draft': raises and remains unpublished.
3. Publish transition review_status=NULL: raises and remains unpublished.
4. Publish transition source_verified=false or NULL: raises.
5. Publish transition blank hanzi/pinyin/meaning_vi: raises.
6. INSERT with is_published=true: test whether trigger is bypassed (trigger currently UPDATE-only); policy/privileges must independently prevent unsafe publish. If bypass occurs, remediation proposal is to extend trigger to BEFORE INSERT OR UPDATE OF is_published and handle OLD safely.
7. Subscription INSERT: one audit event; actor_id auth.uid(); details contain only allowlisted fields; no provider_reference, activation_note, or full row.
8. Subscription UPDATE: old/new allowlisted values logged; no secrets/sensitive free-text.
9. API roles cannot directly EXECUTE trigger functions; postgres owner/role retains intended privileges.
10. Validate trigger operation under owner and non-owner/CMS roles with RLS; do not assume SQL-level trigger function invocation tests replace role tests.

Use synthetic rows/users only. Do not test on Live.
