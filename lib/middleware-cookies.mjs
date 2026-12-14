/**
 * Reapply Supabase cookie refreshes to a response that replaces the middleware
 * response (for example, an authentication or subscription redirect).
 */
export function applyCookiesToResponse(response, cookiesToSet = []) {
  for (const cookie of cookiesToSet) {
    response.cookies.set(cookie.name, cookie.value, cookie.options);
  }
  return response;
}
