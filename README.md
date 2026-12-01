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
- The Supabase `user_roles` table accepts `superadmin`; Super Admins are assigned an additional `admin` role for compatibility with existing CMS policies.
- The role/RLS patch applied to the remote project is documented at `docs/superadmin-role-rls.sql`.
- Bootstrap SQL in `/admin/setup` grants only the two approved, verified emails; accounts must first register and confirm email.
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
- Placeholder pages for four skills, mock exams, AI tutor, CMS admin

## Roadmap
- Build real curriculum HSK 1–9 and lesson sequencing
- Populate reviewed lessons, vocabulary, grammar and exercises
- Listening, speaking, reading and writing practice
- Sync learner progress with Supabase and add spaced repetition
- Mock exam flow, scoring and analysis
- Secure CMS with admin/editor roles and RLS
- AI Tutor server-side with usage limits
- PWA; native mobile via Expo/React Native later

## Validation status
- GitHub commit checks are inspected when available
- Vercel production status was reported as failure on the latest observed deployment; deployment logs are not accessible through the current connector, so the cause is not confirmed
- Build and lint have not been run locally in this environment

## Project status
Content remains a learning prototype. Sample content is not a fully reviewed curriculum and is not yet published as authoritative teaching material.

## Supabase project reference
`kpqvmfmcbhqdkhukknfk` (public project ref only; no secrets).

## Hanzi writing module
- Writing practice: freehand, copy, memory modes, stroke-order animation and stroke-order quiz.
- Character/radical catalog tables: `hanzi_character_catalog`, `hanzi_radicals`, and vocabulary-character mapping.
- Learner sessions: `hanzi_writing_sessions` with per-user RLS; local progress remains available without sign-in.
- Stroke animation uses Hanzi Writer 3.7.3 (MIT) and stroke data from hanzi-writer-data 2.0.1 derived from Make Me a Hanzi / Arphic sources (Arphic Public License). License copies and provenance notes are in `licenses/` and `docs/hanzi-writing-data-sources.md`.
- The current radical seed is 12 common radicals and 6 example characters; it is not the complete 214-radical database. Catalog examples are unreviewed.
- Runtime stroke JSON is fetched character-by-character from jsDelivr; no ink or learner account data is sent to the data CDN.

- At the time of this implementation, Supabase has **0 published vocabulary rows**, so the vocabulary connection is wired but will display the six sample catalog characters until the HSK vocabulary import is completed.

## Grammar data-load fallback (2026-12-01)
- Grammar page now explicitly reports when Supabase data cannot be fetched, while retaining clearly labeled sample content; it does not expose raw errors or mark samples as published.
- This UX-only change does not modify database schema or publication state.

## Four-skills hub update (2026-11-30)
- The /skills page now presents Listening, Speaking, Reading, and Writing as responsive cards with explicit development status and links to existing vocabulary, grammar, and writing tools.
- Writing links to the existing writing prototype. Listening, speaking, and reading cards are navigational starters, not completed exercises; speech scoring and reviewed skill content are not implemented.
- No curriculum publication or database/schema changes were made.
