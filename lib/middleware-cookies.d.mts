export type RefreshedCookie<TOptions = unknown> = {
  name: string;
  value: string;
  options?: TOptions;
};

export function applyCookiesToResponse<
  TOptions,
  TResponse extends {
    cookies: {
      set(name: string, value: string, options?: TOptions): unknown;
    };
  },
>(response: TResponse, cookiesToSet?: RefreshedCookie<TOptions>[]): TResponse;
