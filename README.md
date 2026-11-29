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

## Product modules (roadmap)
- Student dashboard and HSK 1–9 curriculum
- Lesson, vocabulary, grammar, listening, speaking, reading and writing
- Spaced repetition and progress tracking
- Mock exams
- AI Tutor (server-side, with usage limits)
- CMS with admin/editor roles
- PWA first; native mobile via Expo/React Native later

## Project status
Repository initialized. Application source is being added in stages. Supabase project and database schema have been connected/inspected; curriculum framework is draft and not yet published. See project updates in commits.

## Supabase project reference
`kpqvmfmcbhqdkhukknfk` (public project ref only; no secrets).
