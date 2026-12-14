export type LearningAccessResult = {
  allowed: boolean;
  destination: "account" | "subscription" | null;
  reason: "auth" | "check" | "inactive" | null;
  access?: "role-exempt" | "subscription";
};

export function resolveLearningAccess(options: {
  getUser: () => Promise<{ user?: { id: string } | null; error?: unknown }>;
  getRoles: (user: { id: string }) => Promise<{ roles?: string[]; error?: unknown }>;
  getSubscription: (user: { id: string }, now: Date) => Promise<{
    subscription?: { status: string; starts_at: string; ends_at: string | null } | null;
    error?: unknown;
  }>;
  now?: Date;
}): Promise<LearningAccessResult>;
