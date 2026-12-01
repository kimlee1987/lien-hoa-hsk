# M31.4.19 candidate package

Test-branch/disposable environment only. **Do not apply to Main/Production.**

Files:
- `candidate.sql`: candidate hardening and allowlist audit payload.
- `rollback.sql`: restores observed M31.4.18 function bodies.
- `assertions.sql`: catalog assertions.
- `behavior_matrix.md`: behavior/role test plan.

Important: candidate audit function omits provider_reference and activation_note from JSON payload. Before testing, verify event table policies and whether the audit details field is exposed to any client role. Candidate function ACL revokes direct execution from API roles while preserving postgres execute. Trigger execution remains implicit.

The vocabulary guard candidate handles NULL review_status as not approved and empties search_path. It currently remains UPDATE-only in this package; the INSERT-with-published test is explicitly a gate and requires a separate reviewed candidate if it can bypass approval. No live changes.
