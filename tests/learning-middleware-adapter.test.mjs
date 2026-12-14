import test from "node:test";
import assert from "node:assert/strict";
import { isLearningRoute, runLearningMiddleware } from "../lib/learning-middleware-adapter.mjs";

const env = {
  NEXT_PUBLIC_SUPABASE_URL: "https://mock.supabase.invalid",
  NEXT_PUBLIC_SUPABASE_ANON_KEY: "mock-anon-key",
};

function makeHarness({ pathname = "/lessons/unit-1", decision = { allowed: true }, authUser = { id: "mock-user" }, roleRows = [], subscription = null, authError = null, queryError = null, cookieRefresh = [] } = {}) {
  const calls = [];
  const requestCookieWrites = [];
  const responseInstances = [];
  const request = {
    url: "https://lien-hoa.example/lessons/unit-1?from=home",
    nextUrl: { pathname },
    cookies: {
      getAll: () => [{ name: "request-cookie", value: "present" }],
      set: (name, value) => requestCookieWrites.push({ name, value }),
    },
  };
  const NextResponse = {
    next(options) {
      const response = { kind: "next", options, cookies: { written: [], set(name, value, cookieOptions) { this.written.push({ name, value, options: cookieOptions }); } } };
      responseInstances.push(response);
      calls.push(["next", options]);
      return response;
    },
    redirect(url) {
      const response = { kind: "redirect", url: url.toString(), cookies: { written: [], set(name, value, cookieOptions) { this.written.push({ name, value, options: cookieOptions }); } } };
      responseInstances.push(response);
      calls.push(["redirect", url.toString()]);
      return response;
    },
  };
  const query = {
    table: null,
    select(value) { calls.push(["select", value]); return this; },
    eq(...args) { calls.push(["eq", ...args]); return this; },
    in(...args) { calls.push(["in", ...args]); return this; },
    lte(...args) { calls.push(["lte", ...args]); return this; },
    or(...args) { calls.push(["or", ...args]); return this; },
    limit(...args) { calls.push(["limit", ...args]); return this; },
    maybeSingle: async () => ({ data: subscription, error: queryError }),
  };
  const supabase = {
    auth: { getUser: async () => ({ data: { user: authUser }, error: authError }) },
    from(table) { calls.push(["from", table]); query.table = table; return query; },
  };
  const createServerClient = (url, key, options) => {
    calls.push(["createServerClient", url, key]);
    if (cookieRefresh.length) options.cookies.setAll(cookieRefresh);
    return supabase;
  };
  const resolveAccess = async (readers) => {
    calls.push(["resolveAccess"]);
    const auth = await readers.getUser();
    if (auth.error || !auth.user) return { allowed: false, destination: "account", reason: "auth" };
    const roles = await readers.getRoles(auth.user);
    if (roles.error) return { allowed: false, destination: "subscription", reason: "check" };
    if (roles.roles.some((role) => ["admin", "editor", "superadmin"].includes(role))) return { allowed: true, destination: null, reason: null };
    const result = await readers.getSubscription(auth.user, new Date("2026-12-14T10:00:00.000Z"));
    if (result.error) return { allowed: false, destination: "subscription", reason: "check" };
    return decision;
  };
  supabase.from = (table) => {
    calls.push(["from", table]);
    if (table === "user_roles") {
      return {
        select(value) { calls.push(["roles.select", value]); return this; },
        eq(...args) { calls.push(["roles.eq", ...args]); return this; },
        in(...args) { calls.push(["roles.in", ...args]); return Promise.resolve({ data: roleRows, error: queryError }); },
      };
    }
    return query;
  };
  return { request, NextResponse, createServerClient, calls, requestCookieWrites, responseInstances };
}

test("route matcher protects exact paths and nested paths only", () => {
  assert.equal(isLearningRoute("/lessons"), true);
  assert.equal(isLearningRoute("/lessons/unit-1"), true);
  assert.equal(isLearningRoute("/lessons-archive"), false);
  assert.equal(isLearningRoute("/account"), false);
});

test("non-learning route bypasses Supabase and returns NextResponse.next", async () => {
  const h = makeHarness({ pathname: "/account" });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.kind, "next");
  assert.equal(h.calls.length, 1);
  assert.deepEqual(h.calls[0], ["next", undefined]);
});

test("missing public Supabase configuration redirects without creating a client", async () => {
  const h = makeHarness();
  const result = await runLearningMiddleware({ request: h.request, env: {}, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.url, "https://lien-hoa.example/subscription?reason=config");
  assert.equal(h.calls.length, 1);
});

test("valid learner access returns the refreshed Next response and reads cookies", async () => {
  const h = makeHarness({ decision: { allowed: true } });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient, resolveAccess: async (readers) => {
    assert.deepEqual(readers.getUser && typeof readers.getUser, "function");
    return { allowed: true, destination: null, reason: null };
  } });
  assert.equal(result.kind, "next");
  assert.equal(h.calls.filter(([name]) => name === "createServerClient").length, 1);
});

test("auth denial redirects to account with next path and preserves refreshed cookies", async () => {
  const refreshed = [{ name: "sb-session", value: "mock-refreshed", options: { httpOnly: true, path: "/" } }];
  const h = makeHarness({ cookieRefresh: refreshed });
  const result = await runLearningMiddleware({
    request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient,
    resolveAccess: async () => ({ allowed: false, destination: "account", reason: "auth" }),
  });
  assert.equal(result.url, "https://lien-hoa.example/account?next=%2Flessons%2Funit-1");
  assert.deepEqual(h.requestCookieWrites, [{ name: "sb-session", value: "mock-refreshed" }]);
  assert.deepEqual(result.cookies.written, refreshed);
});

test("subscription check failure redirects with reason=check", async () => {
  const h = makeHarness();
  const result = await runLearningMiddleware({
    request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient,
    resolveAccess: async () => ({ allowed: false, destination: "subscription", reason: "check" }),
  });
  assert.equal(result.url, "https://lien-hoa.example/subscription?reason=check");
});

test("inactive subscription redirects with reason=inactive", async () => {
  const h = makeHarness();
  const result = await runLearningMiddleware({
    request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient,
    resolveAccess: async () => ({ allowed: false, destination: "subscription", reason: "inactive" }),
  });
  assert.equal(result.url, "https://lien-hoa.example/subscription?reason=inactive");
});

test("admin role bypasses subscription lookup in the Supabase adapter", async () => {
  const h = makeHarness({ roleRows: [{ role: "admin" }] });
  const result = await runLearningMiddleware({
    request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient,
  });
  assert.equal(result.kind, "next");
  assert.equal(h.calls.some(([name, table]) => name === "from" && table === "user_subscriptions"), false);
});

test("learner adapter issues subscription query with active and date bounds", async () => {
  const h = makeHarness({ roleRows: [{ role: "learner" }], subscription: { id: "mock-sub", status: "active" } });
  await runLearningMiddleware({
    request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient,
  });
  assert.equal(h.calls.some(([name, table]) => name === "from" && table === "user_subscriptions"), true);
  assert.equal(h.calls.some(([name, field, value]) => name === "eq" && field === "status" && value === "active"), true);
  assert.equal(h.calls.some(([name]) => name === "lte"), true);
  assert.equal(h.calls.some(([name]) => name === "or"), true);
});

test("role lookup error is passed through as a fail-closed decision", async () => {
  const h = makeHarness({ roleRows: [], queryError: new Error("mock roles unavailable") });
  const result = await runLearningMiddleware({
    request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient,
  });
  assert.equal(result.url, "https://lien-hoa.example/subscription?reason=check");
});
