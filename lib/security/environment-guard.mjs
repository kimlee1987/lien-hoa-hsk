/**
 * Pure, fail-closed validation for public Supabase client configuration.
 *
 * This module intentionally has no process.env, Next.js, Supabase, filesystem,
 * or network dependencies. Callers must pass deployment context and an
 * environment-specific project-ref allowlist from trusted configuration.
 *
 * Production is deliberately unsupported by this CR-01 utility.
 */

/**
 * @typedef {"development" | "test" | "staging" | "production"} AppEnvironment
 */

/**
 * @typedef {Object} SupabaseEnvironmentInput
 * @property {AppEnvironment} environment Trusted deployment environment label.
 * @property {string | undefined | null} url Public Supabase project URL.
 * @property {string | undefined | null} publicKey Public anon/publishable client key.
 * @property {Partial<Record<AppEnvironment, readonly string[]>>} allowedProjectRefs
 *   Exact project refs approved for each environment.
 * @property {boolean=} allowLocalDevelopment Permit only localhost HTTP endpoints
 *   in development/test, when the literal "local" ref is allowlisted.
 */

/**
 * @typedef {
 *   | "MISSING_URL"
 *   | "MISSING_PUBLIC_KEY"
 *   | "INVALID_ENVIRONMENT"
 *   | "PRODUCTION_EXCLUDED"
 *   | "INVALID_URL"
 *   | "URL_CREDENTIALS_NOT_ALLOWED"
 *   | "URL_QUERY_OR_FRAGMENT_NOT_ALLOWED"
 *   | "URL_PATH_NOT_ALLOWED"
 *   | "HTTPS_REQUIRED"
 *   | "INVALID_HOST"
 *   | "INVALID_PROJECT_REF"
 *   | "MISSING_PROJECT_ALLOWLIST"
 *   | "ENV_PROJECT_MISMATCH"
 *   | "LOCAL_ENDPOINT_NOT_ALLOWED"
 * } SupabaseEnvironmentErrorCode
 */

/**
 * @typedef {
 *   | { ok: true, environment: "development" | "test" | "staging", projectRef: string }
 *   | { ok: false, code: SupabaseEnvironmentErrorCode }
 * } SupabaseEnvironmentResult
 */

/** @param {SupabaseEnvironmentErrorCode} code */
const fail = (code) => ({ ok: false, code });

const validEnvironments = new Set(["development", "test", "staging"]);
const projectRefPattern = /^[a-z0-9]{20}$/;
const localHosts = new Set(["localhost", "127.0.0.1", "[::1]"]);
// Known Production project ref is blocked in every non-Production environment.
const blockedProductionProjectRefs = new Set(["kpqvmfmcbhqdkhukknfk"]);

/**
 * Validate the public Supabase endpoint against a trusted environment allowlist.
 * Secret values are never returned in either success or failure results.
 *
 * @param {SupabaseEnvironmentInput} input
 * @returns {SupabaseEnvironmentResult}
 */
export function validateSupabaseEnvironment(input) {
  if (!input || typeof input !== "object") return fail("INVALID_ENVIRONMENT");
  if (typeof input.url !== "string" || input.url.trim() === "") return fail("MISSING_URL");
  if (typeof input.publicKey !== "string" || input.publicKey.trim() === "") {
    return fail("MISSING_PUBLIC_KEY");
  }
  if (input.environment === "production") return fail("PRODUCTION_EXCLUDED");
  if (!validEnvironments.has(input.environment)) return fail("INVALID_ENVIRONMENT");

  const allowed = input.allowedProjectRefs?.[input.environment];
  if (!Array.isArray(allowed) || allowed.length === 0) {
    return fail("MISSING_PROJECT_ALLOWLIST");
  }

  let parsed;
  try {
    parsed = new URL(input.url);
  } catch {
    return fail("INVALID_URL");
  }

  if (parsed.username !== "" || parsed.password !== "") {
    return fail("URL_CREDENTIALS_NOT_ALLOWED");
  }
  if (parsed.search !== "" || parsed.hash !== "") {
    return fail("URL_QUERY_OR_FRAGMENT_NOT_ALLOWED");
  }
  if (parsed.pathname !== "" && parsed.pathname !== "/") {
    return fail("URL_PATH_NOT_ALLOWED");
  }

  let projectRef;
  if (parsed.hostname.endsWith(".supabase.co")) {
    if (parsed.protocol !== "https:") return fail("HTTPS_REQUIRED");
    // Managed Supabase project URLs must use the standard HTTPS port.
    if (parsed.port !== "") return fail("INVALID_HOST");
    const hostMatch = parsed.hostname.match(/^([a-z0-9]+)\.supabase\.co$/);
    if (!hostMatch) return fail("INVALID_HOST");
    projectRef = hostMatch[1];
    if (!projectRefPattern.test(projectRef)) return fail("INVALID_PROJECT_REF");
  } else {
    const localAllowed =
      input.allowLocalDevelopment === true &&
      (input.environment === "development" || input.environment === "test") &&
      localHosts.has(parsed.hostname) &&
      parsed.protocol === "http:" &&
      parsed.port === "54321" &&
      allowed.includes("local");
    if (!localAllowed) {
      if (localHosts.has(parsed.hostname)) return fail("LOCAL_ENDPOINT_NOT_ALLOWED");
      return fail("INVALID_HOST");
    }
    projectRef = "local";
  }

  if (blockedProductionProjectRefs.has(projectRef) || !allowed.includes(projectRef)) {
    return fail("ENV_PROJECT_MISMATCH");
  }

  return {
    ok: true,
    environment: input.environment,
    projectRef,
  };
}
