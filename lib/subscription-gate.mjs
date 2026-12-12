import { isSubscriptionActive } from "./subscription-access.mjs";

/**
 * Converts the Supabase subscription lookup result into a fail-closed
 * middleware decision. Kept pure so lookup failure paths are unit-testable.
 */
export function getSubscriptionGateDecision({ subscription, error, now = new Date() }) {
  if (error) return { allowed: false, reason: "check" };
  if (!isSubscriptionActive(subscription, now)) {
    return { allowed: false, reason: "inactive" };
  }
  return { allowed: true, reason: null };
}
