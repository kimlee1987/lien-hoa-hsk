import { createServerClient } from "@supabase/ssr";
import { cookies } from "next/headers";
import { resolveSupabaseClientConfig } from "@/lib/security/supabase-runtime-config.mjs";

export async function createClient() {
  const { url, publicKey } = resolveSupabaseClientConfig({
    NEXT_PUBLIC_APP_ENV: process.env.NEXT_PUBLIC_APP_ENV,
    NEXT_PUBLIC_SUPABASE_URL: process.env.NEXT_PUBLIC_SUPABASE_URL,
    NEXT_PUBLIC_SUPABASE_ANON_KEY: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF: process.env.NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF,
    NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL: process.env.NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL,
  });
  const cookieStore = await cookies();

  return createServerClient(url, publicKey, {
    cookies: {
      getAll() {
        return cookieStore.getAll();
      },
      setAll(cookiesToSet) {
        try {
          cookiesToSet.forEach(({ name, value, options }) => cookieStore.set(name, value, options));
        } catch {
          // Server component cookie writes are handled by middleware/actions.
        }
      },
    },
  });
}
