export type RefreshedCookie = {
  name: string;
  value: string;
  options?: Record<string, unknown>;
};

export function applyCookiesToResponse<T extends {
  cookies: { set(name: string, value: string, options?: Record<string, unknown>): unknown };
}>(response: T, cookiesToSet?: RefreshedCookie[]): T;
