# Liên Hoa HSK

A Next.js + TypeScript + Tailwind platform starter for Chinese language learning HSK 1–9.

## Stack
- Next.js App Router / React / TypeScript
- Tailwind CSS v4
- Supabase Auth + PostgreSQL + RLS
- Free-first hosting target (Vercel)

## Local development
1. Install Node.js 20+
2. Copy `.env.example` to `.env.local` and fill Supabase URL + anon/publishable key
3. `npm install`
4. `npm run dev`

## Security
Never commit `.env.local`, service-role keys, passwords, access tokens, or private API keys.
Use the anon/publishable key in client code only. Protect privileged operations server-side.

## Dual portal and Super Admin (2026-11-30)
- Learner portal navigation is separated from CMS navigation.
- Super Admin portal lives under `/superadmin` and is guarded by a `superadmin` role check.
- Super Admin role compatibility and remote database changes must be reviewed against the dedicated security documentation before use.
- Dashboard cards use live Supabase counts; modules not yet wired display an explicit not-implemented status instead of sample data.
- Implementation is on branch `feature/dual-portal-superadmin` pending preview build validation.

## Current implemented modules
- Dashboard with navigation to learning areas
- Email magic-link sign-in UI and PKCE auth callback
- HSK level overview (curriculum placeholder)
- Searchable beginner vocabulary cards (sample data)
- HSK 1 flashcard review with locally saved known-word tracking
- 10-question HSK 1 vocabulary quiz with immediate feedback, scoring, and answer review
- Hanzi writing practice prototype with drawing canvas, radical/component analysis, and stroke-order guidance
- Beginner grammar cards (sample content, review required)
- Local-device progress checklist
- Four-skills navigation hub; only linked existing tools are functional
- Placeholder pages for mock exams, AI tutor, and portions of CMS administration

## Roadmap
- Build reviewed curriculum HSK 1–9 and lesson sequencing
- Complete vocabulary and grammar CMS import/review workflow
- Implement listening, speaking, reading and writing exercises
- Sync learner progress with Supabase and add spaced repetition
- Mock exam flow, scoring and analysis
- Secure CMS with admin/editor roles and verified RLS policies
- AI Tutor server-side with usage limits
- PWA; native mobile via Expo/React Native later

## Validation and CI
- `npm run typecheck` runs `tsc --noEmit`; it is wired into the CI workflow before lint and production build on the dedicated typecheck branch / PR.
- CI workflow sequence: install dependencies, typecheck, lint, then Next.js production build.
- GitHub Actions CI run #224 for PR head commit `c35e02d` completed with `conclusion: success`. The job-step report confirms `npm install`, `npm run typecheck`, `npm run lint`, and `npm run build` all completed successfully. [Workflow run #224](https://github.com/kimlee1987/lien-hoa-hsk/actions/runs/47482864828).
- Subscription Feature Build Check run #45 for the same PR head commit also completed successfully; it is a separate workflow, not a substitute for the main CI job. [Workflow run #45](https://github.com/kimlee1987/lien-hoa-hsk/actions/runs/47482864804).
- No npm lockfile (`package-lock.json`, `npm-shrinkwrap.json`, `pnpm-lock.yaml`, or `yarn.lock`) is present on this branch. CI currently uses `npm install`, so dependency resolution is not fully reproducible; do not switch to `npm ci` until a reviewed lockfile is generated and committed in a Node/npm-compatible environment.
- Vercel reported `success` for commit `c35e02d` (Preview status only). This does not authorize or represent a Production deployment. [Vercel Preview](https://vercel.com/kimlee1987/lien-hoa-hsk/4sFTGTmZY3V76k2G236qyGihRxBN).
- The default branch has not yet received this CI enhancement; PR #6 remains open as a draft and is not merged.

## Project status
Content remains a learning prototype. Sample content is not a fully reviewed curriculum and is not yet published as authoritative teaching material.

## Hanzi writing module
- Writing practice: freehand, copy, memory modes, stroke-order animation and stroke-order quiz.
- Character/radical catalog tables and learner sessions are documented in the relevant migrations and writing module documentation.
- Stroke animation uses Hanzi Writer 3.7.3 (MIT) and stroke data from hanzi-writer-data 2.0.1 derived from Make Me a Hanzi / Arphic sources (Arphic Public License). License copies and provenance notes are in `licenses/` and `docs/hanzi-writing-data-sources.md`.
- The current radical seed is 12 common radicals and 6 example characters; it is not the complete 214-radical database. Catalog examples are unreviewed.
- Runtime stroke JSON is fetched character-by-character from jsDelivr; no ink or learner account data is sent to the data CDN.
- The vocabulary connection requires reviewed, published rows before it can represent a complete HSK vocabulary catalog.

## Grammar data-load fallback (2026-12-01)
- Grammar page explicitly reports when Supabase data cannot be fetched, while retaining clearly labeled sample content; it does not expose raw errors or mark samples as published.
- This UX-only change does not modify database schema or publication state.

## Four-skills hub update (2026-11-30)
- The `/skills` page presents Listening, Speaking, Reading, and Writing as responsive cards with explicit development status and links to existing vocabulary, grammar, and writing tools.
- Writing links to the existing writing prototype. Listening, speaking, and reading cards are navigational starters, not completed exercises; speech scoring and reviewed skill content are not implemented.
- No curriculum publication or database/schema changes were made.
