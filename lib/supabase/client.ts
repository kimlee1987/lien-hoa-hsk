import { createBrowserClient } from "@supabase/ssr";
import { resolveSupabaseClientConfig } from "@/lib/security/supabase-runtime-config.mjs";

export function createClient() {
  const { url, publicKey } = resolveSupabaseClientConfig({
    NEXT_PUBLIC_APP_ENV: process.env.NEXT_PUBLIC_APP_ENV,
    NEXT_PUBLIC_SUPABASE_URL: process.env.NEXT_PUBLIC_SUPABASE_URL,
    NEXT_PUBLIC_SUPABASE_ANON_KEY: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF: process.env.NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF,
    NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL: process.env.NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL,
  });

  return createBrowserClient(url, publicKey);
}
