import type { NextRequest, NextResponse } from "next/server";

export type LearningMiddlewareRequest = Pick<NextRequest, "url" | "nextUrl" | "cookies">;
export type LearningMiddlewareResponse = NextResponse;

export function isLearningRoute(pathname: string): boolean;

export function runLearningMiddleware(options: {
  request: LearningMiddlewareRequest;
  env?: {
    NEXT_PUBLIC_SUPABASE_URL?: string;
    NEXT_PUBLIC_SUPABASE_ANON_KEY?: string;
  };
  NextResponse: Pick<typeof import("next/server").NextResponse, "next" | "redirect">;
  createServerClient: typeof import("@supabase/ssr").createServerClient;
  resolveAccess?: typeof import("./learning-access-flow.mjs").resolveLearningAccess;
  applyCookies?: typeof import("./middleware-cookies.mjs").applyCookiesToResponse;
}): Promise<LearningMiddlewareResponse>;
