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
