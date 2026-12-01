export type SubscriptionRecord = {
  status?: string | null;
  starts_at?: string | null;
  ends_at?: string | null;
};
export function hasSubscriptionExemptRole(roles?: string[]): boolean;
export function isSubscriptionActive(subscription: SubscriptionRecord | null | undefined, now?: Date): boolean;
