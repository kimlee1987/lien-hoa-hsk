import test from "node:test";
import assert from "node:assert/strict";
import { runLearningMiddleware } from "../lib/learning-middleware-adapter.mjs";

const env = {
  NEXT_PUBLIC_SUPABASE_URL: "https://mock.supabase.invalid",
  NEXT_PUBLIC_SUPABASE_ANON_KEY: "mock-anon-key",
};
const fixedNow = new Date("2026-12-14T12:00:00.000Z");
const activeSubscription = {
  id: "mock-subscription",
  status: "active",
  starts_at: "2026-12-01T00:00:00.000Z",
  ends_at: "2027-01-01T00:00:00.000Z",
};

function createIntegrationHarness({
  pathname = "/lessons/unit-1",
  user = { id: "mock-user-1" },
  authError = null,
  authThrows = false,
  roles = [{ role: "learner" }],
  rolesError = null,
  rolesThrows = false,
  subscription = activeSubscription,
  subscriptionError = null,
  subscriptionThrows = false,
  cookieBatches = [],
} = {}) {
  const events = [];
  const requestCookieWrites = [];
  const request = {
    url: "https://learn.example.test/lessons/unit-1?campaign=spring",
    nextUrl: { pathname },
    cookies: {
      getAll: () => [{ name: "sb-existing", value: "mock-existing" }],
      set: (name, value) => requestCookieWrites.push({ name, value }),
    },
  };
  const makeResponse = (kind, url = null, options = undefined) => ({
    kind,
    url,
    options,
    cookies: {
      written: [],
      set(name, value, cookieOptions) {
        this.written.push({ name, value, options: cookieOptions });
      },
    },
  });
  const NextResponse = {
    next(options) {
      events.push("response.next");
      return makeResponse("next", null, options);
    },
    redirect(url) {
      events.push("response.redirect");
      return makeResponse("redirect", url.toString());
    },
  };

  const createQuery = (table) => ({
    select(value) { events.push(table + ".select:" + value); return this; },
    eq(field, value) { events.push(table + ".eq:" + field + "=" + value); return this; },
    in(field, values) {
      events.push(table + ".in:" + field);
      if (rolesThrows && table === "user_roles") throw new Error("mock role transport failure");
      return Promise.resolve({ data: roles, error: rolesError });
    },
    lte(field, value) { events.push(table + ".lte:" + field); return this; },
    or(value) { events.push(table + ".or"); return this; },
    limit(value) { events.push(table + ".limit:" + value); return this; },
    async maybeSingle() {
      events.push("user_subscriptions.maybeSingle");
      if (subscriptionThrows) throw new Error("mock subscription transport failure");
      return { data: subscription, error: subscriptionError };
    },
  });

  const supabase = {
    auth: {
      async getUser() {
        events.push("auth.getUser");
        if (authThrows) throw new Error("mock auth transport failure");
        return { data: { user }, error: authError };
      },
    },
    from(table) {
      events.push("db.from:" + table);
      return createQuery(table);
    },
  };

  const createServerClient = (url, key, options) => {
    events.push("supabase.createServerClient");
    assert.equal(url, env.NEXT_PUBLIC_SUPABASE_URL);
    assert.equal(key, env.NEXT_PUBLIC_SUPABASE_ANON_KEY);
    assert.deepEqual(options.cookies.getAll(), [{ name: "sb-existing", value: "mock-existing" }]);
    for (const batch of cookieBatches) options.cookies.setAll(batch);
    return supabase;
  };

  return { request, NextResponse, createServerClient, events, requestCookieWrites };
}

function run(harness) {
  return runLearningMiddleware({
    request: harness.request,
    env,
    NextResponse: harness.NextResponse,
    createServerClient: harness.createServerClient,
    resolveAccess: (options) => import("../lib/learning-access-flow.mjs").then(({ resolveLearningAccess }) =>
      resolveLearningAccess({ ...options, now: fixedNow })),
  });
}

test("full chain: middleware → Auth → Role → Subscription → learner allow", async () => {
  const h = createIntegrationHarness();
  const response = await run(h);
  assert.equal(response.kind, "next");
  assert.deepEqual(h.events.filter((event) =>
    ["supabase.createServerClient", "auth.getUser", "db.from:user_roles", "db.from:user_subscriptions", "user_subscriptions.maybeSingle"].includes(event)
  ), [
    "supabase.createServerClient",
    "auth.getUser",
    "db.from:user_roles",
    "db.from:user_subscriptions",
    "user_subscriptions.maybeSingle",
  ]);
});

test("full chain: elevated role grants access and skips Subscription lookup", async () => {
  const h = createIntegrationHarness({ roles: [{ role: "editor" }], subscription: null });
  const response = await run(h);
  assert.equal(response.kind, "next");
  assert.equal(h.events.includes("db.from:user_roles"), true);
  assert.equal(h.events.some((event) => event.startsWith("db.from:user_subscriptions")), false);
});

test("Auth failure stops the chain before Role and Subscription", async () => {
  const h = createIntegrationHarness({ user: null });
  const response = await run(h);
  assert.equal(response.kind, "redirect");
  assert.equal(new URL(response.url).pathname, "/account");
  assert.equal(h.events.includes("auth.getUser"), true);
  assert.equal(h.events.includes("db.from:user_roles"), false);
  assert.equal(h.events.some((event) => event.startsWith("db.from:user_subscriptions")), false);
});

test("Auth provider error fails closed even if it also returns a user", async () => {
  const h = createIntegrationHarness({ authError: new Error("mock provider error") });
  const response = await run(h);
  assert.equal(new URL(response.url).pathname, "/account");
  assert.equal(h.events.includes("db.from:user_roles"), false);
});

test("Role query error stops before Subscription and fails closed", async () => {
  const h = createIntegrationHarness({ rolesError: new Error("mock role query error") });
  const response = await run(h);
  assert.equal(new URL(response.url).searchParams.get("reason"), "check");
  assert.equal(h.events.includes("db.from:user_subscriptions"), false);
});

test("Role transport exception stops before Subscription and fails closed", async () => {
  const h = createIntegrationHarness({ rolesThrows: true });
  const response = await run(h);
  assert.equal(new URL(response.url).searchParams.get("reason"), "check");
  assert.equal(h.events.includes("db.from:user_subscriptions"), false);
});

test("Subscription query error redirects with reason=check", async () => {
  const h = createIntegrationHarness({ subscriptionError: new Error("mock subscription query error") });
  const response = await run(h);
  assert.equal(new URL(response.url).searchParams.get("reason"), "check");
});

test("Subscription transport exception redirects with reason=check", async () => {
  const h = createIntegrationHarness({ subscriptionThrows: true });
  const response = await run(h);
  assert.equal(new URL(response.url).searchParams.get("reason"), "check");
});

test("expired subscription redirects with reason=inactive", async () => {
  const h = createIntegrationHarness({
    subscription: { ...activeSubscription, ends_at: "2026-12-14T11:59:59.000Z" },
  });
  const response = await run(h);
  assert.equal(new URL(response.url).searchParams.get("reason"), "inactive");
});

test("future subscription redirects with reason=inactive", async () => {
  const h = createIntegrationHarness({
    subscription: { ...activeSubscription, starts_at: "2026-12-15T00:00:00.000Z" },
  });
  const response = await run(h);
  assert.equal(new URL(response.url).searchParams.get("reason"), "inactive");
});

test("multiple cookie refresh batches are retained after final redirect response replacement", async () => {
  const batch1 = [{ name: "sb-access", value: "mock-a", options: { path: "/", httpOnly: true } }];
  const batch2 = [{ name: "sb-refresh", value: "mock-b", options: { path: "/", httpOnly: true } }];
  const h = createIntegrationHarness({ user: null, cookieBatches: [batch1, batch2] });
  const response = await run(h);
  assert.equal(response.kind, "redirect");
  assert.deepEqual(response.cookies.written, [...batch1, ...batch2]);
  assert.deepEqual(h.requestCookieWrites, [
    { name: "sb-access", value: "mock-a" },
    { name: "sb-refresh", value: "mock-b" },
  ]);
});

test("redirect retains same origin and URL-encodes nested return path", async () => {
  const h = createIntegrationHarness({ pathname: "/lessons/chapter 2/中文", user: null });
  const response = await run(h);
  const target = new URL(response.url);
  assert.equal(target.origin, "https://learn.example.test");
  assert.equal(target.pathname, "/account");
  assert.equal(target.searchParams.get("next"), "/lessons/chapter 2/中文");
});
