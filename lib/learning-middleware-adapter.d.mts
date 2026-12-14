export type LearningMiddlewareRequest = {
  url: string;
  nextUrl: { pathname: string };
  cookies: {
    getAll(): unknown[];
    set(name: string, value: string): unknown;
  };
};
export type LearningMiddlewareResponse = {
  cookies: { set(name: string, value: string, options?: unknown): unknown };
};
export function isLearningRoute(pathname: string): boolean;
export function runLearningMiddleware(options: {
  request: LearningMiddlewareRequest;
  env?: Record<string, string | undefined>;
  NextResponse: {
    next(options?: { request: LearningMiddlewareRequest }): LearningMiddlewareResponse;
    redirect(url: URL): LearningMiddlewareResponse;
  };
  createServerClient: (url: string, key: string, options: {
    cookies: {
      getAll(): unknown[];
      setAll(cookies: Array<{ name: string; value: string; options?: unknown }>): void;
    };
  }) => {
    auth: { getUser(): Promise<{ data: { user: { id: string } | null }; error: unknown }> };
    from(table: string): any;
  };
  resolveAccess?: (readers: {
    getUser(): Promise<{ user: { id: string } | null; error: unknown }>;
    getRoles(user: { id: string }): Promise<{ roles: string[]; error: unknown }>;
    getSubscription(user: { id: string }, now: Date): Promise<{ subscription: unknown; error: unknown }>;
  }) => Promise<{ allowed: boolean; destination: "account" | "subscription" | null; reason: string | null }>;
  applyCookies?: (response: LearningMiddlewareResponse, cookies: Array<{ name: string; value: string; options?: unknown }>) => LearningMiddlewareResponse;
}): Promise<LearningMiddlewareResponse>;
