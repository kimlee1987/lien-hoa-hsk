import test from "node:test";
import assert from "node:assert/strict";
import { resolveLearningAccess } from "../lib/learning-access-flow.mjs";

const now = new Date("2026-12-14T10:00:00.000Z");
const activeSubscription = {
  status: "active",
  starts_at: "2026-12-01T00:00:00.000Z",
  ends_at: "2027-01-01T00:00:00.000Z",
};
const user = { id: "mock-user-1" };

function readers(overrides = {}) {
  const calls = [];
  return {
    calls,
    getUser: async () => { calls.push("auth"); return { user, error: null }; },
    getRoles: async () => { calls.push("roles"); return { roles: ["learner"], error: null }; },
    getSubscription: async () => { calls.push("subscription"); return { subscription: activeSubscription, error: null }; },
    ...overrides,
  };
}

test("auth provider error redirects to account and stops later lookups", async () => {
  const mock = readers({ getUser: async () => ({ user: null, error: new Error("mock auth failure") }) });
  assert.deepEqual(await resolveLearningAccess({ ...mock, now }), {
    allowed: false, destination: "account", reason: "auth",
  });
  assert.deepEqual(mock.calls, []);
});

test("missing user redirects to account", async () => {
  const mock = readers({ getUser: async () => ({ user: null, error: null }) });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.equal(result.destination, "account");
  assert.deepEqual(mock.calls, []);
});

test("thrown auth error fails closed to account", async () => {
  const mock = readers({ getUser: async () => { throw new Error("offline"); } });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.deepEqual(result, { allowed: false, destination: "account", reason: "auth" });
});

for (const role of ["admin", "editor", "superadmin"]) {
  test(role + " bypasses subscription lookup after successful role lookup", async () => {
    const mock = readers({ getRoles: async () => { mock.calls.push("roles"); return { roles: [role], error: null }; } });
    const result = await resolveLearningAccess({ ...mock, now });
    assert.equal(result.allowed, true);
    assert.equal(result.access, "role-exempt");
    assert.deepEqual(mock.calls, ["auth", "roles"]);
  });
}

test("role lookup error fails closed and does not query subscriptions", async () => {
  const mock = readers({ getRoles: async () => { mock.calls.push("roles"); return { roles: [], error: new Error("role query failed") }; } });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.deepEqual(result, { allowed: false, destination: "subscription", reason: "check" });
  assert.deepEqual(mock.calls, ["auth", "roles"]);
});

test("thrown role lookup error fails closed", async () => {
  const mock = readers({ getRoles: async () => { throw new Error("role query failed"); } });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.equal(result.reason, "check");
  assert.equal(result.allowed, false);
});

test("subscription lookup error fails closed", async () => {
  const mock = readers({ getSubscription: async () => ({ subscription: null, error: new Error("subscription query failed") }) });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.deepEqual(result, { allowed: false, reason: "check", destination: "subscription", access: null });
});

test("thrown subscription lookup error fails closed", async () => {
  const mock = readers({ getSubscription: async () => { throw new Error("subscription query failed"); } });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.equal(result.allowed, false);
  assert.equal(result.reason, "check");
});

test("valid active subscription allows learner access", async () => {
  const mock = readers();
  const result = await resolveLearningAccess({ ...mock, now });
  assert.deepEqual(result, {
    allowed: true, reason: null, destination: null, access: "subscription",
  });
  assert.deepEqual(mock.calls, ["auth", "roles", "subscription"]);
});

test("missing or inactive subscription redirects to subscription page", async () => {
  const mock = readers({ getSubscription: async () => ({ subscription: null, error: null }) });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.deepEqual(result, {
    allowed: false, reason: "inactive", destination: "subscription", access: null,
  });
});

test("subscription starting in the future is denied", async () => {
  const mock = readers({
    getSubscription: async () => ({
      subscription: { ...activeSubscription, starts_at: "2026-12-15T00:00:00.000Z" },
      error: null,
    }),
  });
  const result = await resolveLearningAccess({ ...mock, now });
  assert.equal(result.allowed, false);
  assert.equal(result.reason, "inactive");
});
