import test from "node:test";
import assert from "node:assert/strict";
import { isLearningRoute, runLearningMiddleware } from "../lib/learning-middleware-adapter.mjs";

const env = {
  NEXT_PUBLIC_SUPABASE_URL: "https://mock.supabase.invalid",
  NEXT_PUBLIC_SUPABASE_ANON_KEY: "mock-anon-key",
};

function makeHarness({ pathname = "/lessons/unit-1", authUser = { id: "mock-user" }, roleRows = [], subscription = { status: "active", starts_at: "2026-12-01T00:00:00.000Z", ends_at: "2027-01-01T00:00:00.000Z" }, authError = null, authThrows = false, roleQueryError = null, subscriptionQueryError = null, cookieRefreshBatches = [] } = {}) {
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
    maybeSingle: async () => ({ data: subscription, error: subscriptionQueryError }),
  };
  const supabase = {
    auth: { getUser: async () => { calls.push(["auth.getUser"]); if (authThrows) throw new Error("mock auth transport failure"); return { data: { user: authUser }, error: authError }; } },
    from(table) { calls.push(["from", table]); query.table = table; return query; },
  };
  const createServerClient = (url, key, options) => {
    calls.push(["createServerClient", url, key]);
    cookieRefreshBatches.forEach((batch) => options.cookies.setAll(batch));
    return supabase;
  };
  supabase.from = (table) => {
    calls.push(["from", table]);
    if (table === "user_roles") {
      return {
        select(value) { calls.push(["roles.select", value]); return this; },
        eq(...args) { calls.push(["roles.eq", ...args]); return this; },
        in(...args) { calls.push(["roles.in", ...args]); return Promise.resolve({ data: roleRows, error: roleQueryError }); },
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
  const h = makeHarness({ roleRows: [{ role: "learner" }] });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.kind, "next");
  assert.equal(h.calls.filter(([name]) => name === "createServerClient").length, 1);
});

test("auth denial redirects to account with next path and preserves refreshed cookies", async () => {
  const refreshed = [{ name: "sb-session", value: "mock-refreshed", options: { httpOnly: true, path: "/" } }];
  const h = makeHarness({ cookieRefreshBatches: [refreshed], authUser: null });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.url, "https://lien-hoa.example/account?next=%2Flessons%2Funit-1");
  assert.deepEqual(h.requestCookieWrites, [{ name: "sb-session", value: "mock-refreshed" }]);
  assert.deepEqual(result.cookies.written, refreshed);
});

test("subscription check failure redirects with reason=check", async () => {
  const h = makeHarness({ roleRows: [{ role: "learner" }], subscriptionQueryError: new Error("mock subscription failure") });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.url, "https://lien-hoa.example/subscription?reason=check");
});

test("inactive subscription redirects with reason=inactive", async () => {
  const h = makeHarness({ roleRows: [{ role: "learner" }], subscription: null });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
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
  const h = makeHarness({ roleRows: [], roleQueryError: new Error("mock roles unavailable") });
  const result = await runLearningMiddleware({
    request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient,
  });
  assert.equal(result.url, "https://lien-hoa.example/subscription?reason=check");
});


test("Auth provider error fails closed even when a mock user is present", async () => {
  const h = makeHarness({ authError: new Error("mock auth provider rejected request") });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.url, "https://lien-hoa.example/account?next=%2Flessons%2Funit-1");
  assert.deepEqual(h.calls.filter(([name]) => name === "auth.getUser"), [["auth.getUser"]]);
  assert.equal(h.calls.some(([name, table]) => name === "from" && table === "user_roles"), false);
});

test("thrown Auth provider error fails closed without role or subscription lookup", async () => {
  const h = makeHarness({ authThrows: true });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.url, "https://lien-hoa.example/account?next=%2Flessons%2Funit-1");
  assert.equal(h.calls.some(([name, table]) => name === "from" && (table === "user_roles" || table === "user_subscriptions")), false);
});

test("multiple cookie refresh batches are all present on the final allowed response", async () => {
  const firstBatch = [{ name: "sb-access-token", value: "mock-access-1", options: { httpOnly: true, path: "/" } }];
  const secondBatch = [{ name: "sb-refresh-token", value: "mock-refresh-2", options: { httpOnly: true, path: "/" } }];
  const h = makeHarness({ roleRows: [{ role: "learner" }], cookieRefreshBatches: [firstBatch, secondBatch] });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.kind, "next");
  assert.deepEqual(result.cookies.written, [...firstBatch, ...secondBatch]);
  assert.deepEqual(h.requestCookieWrites, [
    { name: "sb-access-token", value: "mock-access-1" },
    { name: "sb-refresh-token", value: "mock-refresh-2" },
  ]);
});

test("multiple cookie refresh batches survive an auth redirect response replacement", async () => {
  const firstBatch = [{ name: "sb-access-token", value: "mock-access-1", options: { httpOnly: true, path: "/" } }];
  const secondBatch = [{ name: "sb-refresh-token", value: "mock-refresh-2", options: { httpOnly: true, path: "/" } }];
  const h = makeHarness({ authUser: null, cookieRefreshBatches: [firstBatch, secondBatch] });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  assert.equal(result.kind, "redirect");
  assert.deepEqual(result.cookies.written, [...firstBatch, ...secondBatch]);
});

test("redirect URL keeps the request origin and URL-encodes the nested next path", async () => {
  const h = makeHarness({ pathname: "/lessons/unit 1/中文", authUser: null });
  const result = await runLearningMiddleware({ request: h.request, env, NextResponse: h.NextResponse, createServerClient: h.createServerClient });
  const redirect = new URL(result.url);
  assert.equal(redirect.origin, "https://lien-hoa.example");
  assert.equal(redirect.pathname, "/account");
  assert.equal(redirect.searchParams.get("next"), "/lessons/unit 1/中文");
  assert.equal(redirect.searchParams.has("from"), false);
});
