import type { SubscriptionRecord } from "./subscription-access.mjs";

export type SubscriptionGateDecision =
  | { allowed: true; reason: null }
  | { allowed: false; reason: "check" | "inactive" };

export function getSubscriptionGateDecision(input: {
  subscription: SubscriptionRecord | null | undefined;
  error: unknown;
  now?: Date;
}): SubscriptionGateDecision;
