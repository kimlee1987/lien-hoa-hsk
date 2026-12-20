# Grammar Center retry regression checklist

Scope: client-side retry behavior on `app/grammar/page.tsx`. These checks are manual acceptance scenarios until an automated component-test environment is added.

## Scenarios

1. **Initial query succeeds with published rows** — published rows replace the sample content; no error or retry action is shown.
2. **Initial query succeeds with no published rows** — clearly labeled sample content remains; no query-failure message is shown.
3. **Initial query fails** — sample content remains, an accessible status message appears, and the retry action is available.
4. **Retry succeeds with published rows** — retry progress is announced, the retry action is disabled while loading, published rows replace samples, and the stale error message is cleared.
5. **Retry succeeds with an empty result** — retry progress ends, the stale error message is cleared, and the sample-content notice remains.
6. **Retry fails again** — retry progress ends, the failure message and retry action remain available.
7. **Component unmounts during request** — no state update is applied after cleanup.
8. **Level filter is active during retry** — the selected level remains selected and the displayed rows continue to follow the filter.

## Safety and scope

- Supabase query is read-only and limited to `is_published = true`.
- No database, Auth, RLS, schema, seed data, or publication changes are part of these checks.
- Do not use Production or Staging for this regression checklist; use mocked client behavior in a future automated component test.

## Current automation gap

The repository's `package.json` currently exposes `lint` and `build`, but no `test` or component-test script. These scenarios are not claimed as executed tests.
