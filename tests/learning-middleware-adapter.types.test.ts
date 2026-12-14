import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";
import {
  runLearningMiddleware,
  type LearningMiddlewareRequest,
} from "../lib/learning-middleware-adapter.mjs";

// Compile-time compatibility fixture only; this function is never invoked by Node tests.
export function verifyMiddlewareDeclarationCompatibility(request: NextRequest) {
  const requestContract: LearningMiddlewareRequest = request;

  return runLearningMiddleware({
    request: requestContract,
    env: process.env,
    NextResponse,
    createServerClient,
  });
}
