/**
 * Resolve and validate the public Supabase configuration before either SSR
 * client is created. Callers pass only build/deployment environment values;
 * request data is never consulted.
 */
import { validateSupabaseEnvironment } from "./environment-guard.mjs";

/**
 * @typedef {Object} SupabaseRuntimeEnvironment
 * @property {string | undefined} NEXT_PUBLIC_APP_ENV
 * @property {string | undefined} NEXT_PUBLIC_SUPABASE_URL
 * @property {string | undefined} NEXT_PUBLIC_SUPABASE_ANON_KEY
 * @property {string | undefined} NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF
 * @property {string | undefined} NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL
 */

/**
 * @param {SupabaseRuntimeEnvironment} env
 * @returns {{ url: string, publicKey: string }}
 */
export function resolveSupabaseClientConfig(env) {
  const environment = env?.NEXT_PUBLIC_APP_ENV;
  const allowedProjectRef = env?.NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF;

  if (
    environment !== "development" &&
    environment !== "test" &&
    environment !== "staging" &&
    environment !== "production"
  ) {
    throw new Error("Supabase environment configuration rejected: INVALID_ENVIRONMENT.");
  }

  /** @type {Partial<Record<"development" | "test" | "staging" | "production", readonly string[]>>} */
  const allowedProjectRefs = allowedProjectRef
    ? { [environment]: [allowedProjectRef] }
    : {};

  const result = validateSupabaseEnvironment({
    environment,
    url: env?.NEXT_PUBLIC_SUPABASE_URL,
    publicKey: env?.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    allowedProjectRefs,
    allowLocalDevelopment: env?.NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL === "true",
  });

  if (!result.ok) {
    throw new Error(`Supabase environment configuration rejected: ${result.code}.`);
  }

  // Validation proves these are non-empty strings; never include them in errors.
  return {
    url: /** @type {string} */ (env.NEXT_PUBLIC_SUPABASE_URL),
    publicKey: /** @type {string} */ (env.NEXT_PUBLIC_SUPABASE_ANON_KEY),
  };
}
