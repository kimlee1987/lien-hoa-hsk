export const SUBSCRIPTION_EXEMPT_ROLES = ["admin", "editor", "superadmin"];

export function hasSubscriptionExemptRole(roles = []) {
  return roles.some((role) => SUBSCRIPTION_EXEMPT_ROLES.includes(role));
}

export function isSubscriptionActive(subscription, now = new Date()) {
  if (!subscription || subscription.status !== "active") return false;
  if (!(now instanceof Date) || Number.isNaN(now.getTime())) return false;
  if (typeof subscription.starts_at !== "string" || subscription.starts_at.length === 0) return false;

  const startsAt = new Date(subscription.starts_at);
  const endsAt = subscription.ends_at ? new Date(subscription.ends_at) : null;
  if (Number.isNaN(startsAt.getTime()) || startsAt > now) return false;
  if (endsAt && (Number.isNaN(endsAt.getTime()) || endsAt <= now)) return false;

  return true;
}
