import test from "node:test";
import assert from "node:assert/strict";
import { hasSubscriptionExemptRole, isSubscriptionActive } from "../lib/subscription-access.mjs";
import { getSubscriptionGateDecision } from "../lib/subscription-gate.mjs";

const now = new Date("2026-12-01T12:00:00.000Z");
const startedAt = "2026-11-30T00:00:00.000Z";

test("anonymous/no subscription is denied", () => {
  assert.equal(isSubscriptionActive(null, now), false);
});

test("active subscription within its validity window is allowed", () => {
  assert.equal(isSubscriptionActive({
    status: "active",
    starts_at: "2026-12-01T11:00:00.000Z",
    ends_at: "2027-01-01T00:00:00.000Z",
  }, now), true);
});

test("subscription with no end date remains active when started", () => {
  assert.equal(isSubscriptionActive({ status: "active", starts_at: startedAt, ends_at: null }, now), true);
});

test("future-start subscription is denied", () => {
  assert.equal(isSubscriptionActive({ status: "active", starts_at: "2026-12-02T00:00:00.000Z", ends_at: null }, now), false);
});

test("missing start date fails closed to match the NOT NULL database contract", () => {
  assert.equal(isSubscriptionActive({ status: "active", ends_at: null }, now), false);
  assert.equal(isSubscriptionActive({ status: "active", starts_at: null, ends_at: null }, now), false);
});

test("expired subscription is denied", () => {
  assert.equal(isSubscriptionActive({ status: "active", starts_at: "2026-11-01T00:00:00.000Z", ends_at: "2026-12-01T11:59:59.999Z" }, now), false);
});

test("subscription ending exactly now is denied", () => {
  assert.equal(isSubscriptionActive({ status: "active", starts_at: startedAt, ends_at: now.toISOString() }, now), false);
});

test("subscription starting exactly now is allowed", () => {
  assert.equal(isSubscriptionActive({ status: "active", starts_at: now.toISOString(), ends_at: null }, now), true);
});

test("invalid evaluation clock fails closed", () => {
  assert.equal(isSubscriptionActive({ status: "active", starts_at: startedAt, ends_at: null }, new Date("invalid")), false);
  assert.equal(isSubscriptionActive({ status: "active", starts_at: startedAt, ends_at: null }, null), false);
});

test("suspended, cancelled, or inactive status is denied", () => {
  for (const status of ["suspended", "cancelled", "inactive", "pending"]) {
    assert.equal(isSubscriptionActive({ status, starts_at: startedAt, ends_at: null }, now), false, status);
  }
});

test("malformed validity dates fail closed", () => {
  assert.equal(isSubscriptionActive({ status: "active", starts_at: "bad-date", ends_at: null }, now), false);
  assert.equal(isSubscriptionActive({ status: "active", starts_at: startedAt, ends_at: "bad-date" }, now), false);
});

test("admin, editor, and superadmin roles bypass learner subscription", () => {
  for (const role of ["admin", "editor", "superadmin"]) {
    assert.equal(hasSubscriptionExemptRole([role]), true, role);
  }
});

test("ordinary learner role does not bypass subscription", () => {
  assert.equal(hasSubscriptionExemptRole(["learner"]), false);
  assert.equal(hasSubscriptionExemptRole([]), false);
});

test("subscription lookup error denies access with a check reason", () => {
  assert.deepEqual(getSubscriptionGateDecision({ subscription: null, error: new Error("lookup failed"), now }), { allowed: false, reason: "check" });
});

test("missing subscription denies access", () => {
  assert.deepEqual(getSubscriptionGateDecision({ subscription: null, error: null, now }), { allowed: false, reason: "inactive" });
});

test("valid subscription allows access", () => {
  assert.deepEqual(getSubscriptionGateDecision({
    subscription: { status: "active", starts_at: "2026-12-01T11:00:00Z", ends_at: null },
    error: null,
    now,
  }), { allowed: true, reason: null });
});

test("invalid clock denies access", () => {
  assert.deepEqual(getSubscriptionGateDecision({
    subscription: { status: "active", starts_at: startedAt, ends_at: null },
    error: null,
    now: new Date("invalid"),
  }), { allowed: false, reason: "inactive" });
});
