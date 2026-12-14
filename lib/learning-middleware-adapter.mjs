import { resolveLearningAccess } from "./learning-access-flow.mjs";
import { applyCookiesToResponse } from "./middleware-cookies.mjs";

const protectedLearningRoutes = [
  "/roadmap", "/lessons", "/vocabulary", "/grammar", "/writing",
  "/skills", "/listening", "/speaking", "/reading", "/quiz",
  "/mock-exams", "/smart-review", "/progress", "/ai-tutor",
];

export function isLearningRoute(pathname) {
  return protectedLearningRoutes.some(
    (route) => pathname === route || pathname.startsWith(`${route}/`),
  );
}

/**
 * Runs the middleware adapter with injected framework and Supabase boundaries.
 * Tests can supply mocks; production wiring remains in middleware.ts.
 */
export async function runLearningMiddleware({
  request,
  env,
  NextResponse,
  createServerClient,
  resolveAccess = resolveLearningAccess,
  applyCookies = applyCookiesToResponse,
}) {
  if (!isLearningRoute(request.nextUrl.pathname)) return NextResponse.next();

  const url = env?.NEXT_PUBLIC_SUPABASE_URL;
  const key = env?.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  if (!url || !key) {
    return NextResponse.redirect(new URL("/subscription?reason=config", request.url));
  }

  let response = NextResponse.next({ request });
  const refreshedCookies = [];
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
        refreshedCookies.forEach(({ name, value, options }) => {
          response.cookies.set(name, value, options);
        });
      },
    },
  });

  const decision = await resolveAccess({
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

  return applyCookies(NextResponse.redirect(destination), refreshedCookies);
}
