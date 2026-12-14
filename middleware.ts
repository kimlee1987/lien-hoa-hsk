import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";
import { resolveLearningAccess } from "./lib/learning-access-flow.mjs";
import { applyCookiesToResponse } from "./lib/middleware-cookies.mjs";

const protectedLearningRoutes = [
  "/roadmap", "/lessons", "/vocabulary", "/grammar", "/writing",
  "/skills", "/listening", "/speaking", "/reading", "/quiz",
  "/mock-exams", "/smart-review", "/progress", "/ai-tutor",
];

function isLearningRoute(pathname: string) {
  return protectedLearningRoutes.some(
    (route) => pathname === route || pathname.startsWith(`${route}/`),
  );
}

export async function middleware(request: NextRequest) {
  if (!isLearningRoute(request.nextUrl.pathname)) return NextResponse.next();

  const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const key = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key) {
    return NextResponse.redirect(new URL("/subscription?reason=config", request.url));
  }

  let response = NextResponse.next({ request });
  const refreshedCookies: Array<{ name: string; value: string; options?: Parameters<typeof response.cookies.set>[2] }> = [];
  const supabase = createServerClient(url, key, {
    cookies: {
      getAll() {
        return request.cookies.getAll();
      },
      setAll(cookiesToSet) {
        cookiesToSet.forEach((cookie) => {
          request.cookies.set(cookie.name, cookie.value);
          refreshedCookies.push(cookie);
        });
        response = NextResponse.next({ request });
        cookiesToSet.forEach(({ name, value, options }) => response.cookies.set(name, value, options));
      },
    },
  });

  const decision = await resolveLearningAccess({
    getUser: async () => {
      const { data, error } = await supabase.auth.getUser();
      return { user: data.user, error };
    },
    getRoles: async (user) => {
      const { data, error } = await supabase
        .from("user_roles")
        .select("role")
        .eq("user_id", user.id)
        .in("role", ["admin", "editor", "superadmin"]);
      return { roles: data?.map((row) => row.role ?? "") ?? [], error };
    },
    getSubscription: async (user, now) => {
      const nowIso = now.toISOString();
      const { data, error } = await supabase
        .from("user_subscriptions")
        .select("id, status, starts_at, ends_at")
        .eq("user_id", user.id)
        .eq("status", "active")
        .lte("starts_at", nowIso)
        .or(`ends_at.is.null,ends_at.gt.${nowIso}`)
        .limit(1)
        .maybeSingle();
      return { subscription: data, error };
    },
  });

  if (decision.allowed) return response;

  const destination = decision.destination === "account"
    ? new URL("/account", request.url)
    : new URL("/subscription", request.url);
  if (decision.destination === "account") {
    destination.searchParams.set("next", request.nextUrl.pathname);
  } else if (decision.reason) {
    destination.searchParams.set("reason", decision.reason);
  }

  return applyCookiesToResponse(NextResponse.redirect(destination), refreshedCookies);
}

export const config = {
  matcher: [
    "/roadmap/:path*", "/lessons/:path*", "/vocabulary/:path*", "/grammar/:path*",
    "/writing/:path*", "/skills/:path*", "/listening/:path*", "/speaking/:path*",
    "/reading/:path*", "/quiz/:path*", "/mock-exams/:path*", "/smart-review/:path*",
    "/progress/:path*", "/ai-tutor/:path*",
  ],
};
