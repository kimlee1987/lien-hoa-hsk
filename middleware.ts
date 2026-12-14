import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";
import { runLearningMiddleware } from "./lib/learning-middleware-adapter.mjs";

export async function middleware(request: NextRequest) {
  return runLearningMiddleware({
    request,
    env: process.env,
    NextResponse,
    createServerClient,
  });
}

export const config = {
  matcher: [
    "/roadmap/:path*", "/lessons/:path*", "/vocabulary/:path*", "/grammar/:path*",
    "/writing/:path*", "/skills/:path*", "/listening/:path*", "/speaking/:path*",
    "/reading/:path*", "/quiz/:path*", "/mock-exams/:path*", "/smart-review/:path*",
    "/progress/:path*", "/ai-tutor/:path*",
  ],
};
