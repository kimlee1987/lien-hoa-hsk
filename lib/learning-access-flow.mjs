import { hasSubscriptionExemptRole } from "./subscription-access.mjs";
import { getSubscriptionGateDecision } from "./subscription-gate.mjs";

/**
 * Resolve the learner middleware gate using injected data readers.
 * This keeps authentication/role/subscription decisions testable without
 * importing Next.js or connecting to Supabase.
 */
export async function resolveLearningAccess({
  getUser,
  getRoles,
  getSubscription,
  now = new Date(),
}) {
  let authResult;
  try {
    authResult = await getUser();
  } catch {
    return { allowed: false, destination: "account", reason: "auth" };
  }

  const user = authResult?.user ?? null;
  if (authResult?.error || !user) {
    return { allowed: false, destination: "account", reason: "auth" };
  }

  let roleResult;
  try {
    roleResult = await getRoles(user);
  } catch {
    return { allowed: false, destination: "subscription", reason: "check" };
  }

  if (roleResult?.error) {
    return { allowed: false, destination: "subscription", reason: "check" };
  }

  if (hasSubscriptionExemptRole(roleResult?.roles ?? [])) {
    return { allowed: true, destination: null, reason: null, access: "role-exempt" };
  }

  let subscriptionResult;
  try {
    subscriptionResult = await getSubscription(user, now);
  } catch {
    return { allowed: false, destination: "subscription", reason: "check" };
  }

  const decision = getSubscriptionGateDecision({
    subscription: subscriptionResult?.subscription ?? null,
    error: subscriptionResult?.error ?? null,
    now,
  });

  return {
    ...decision,
    destination: decision.allowed ? null : "subscription",
    access: decision.allowed ? "subscription" : null,
  };
}
