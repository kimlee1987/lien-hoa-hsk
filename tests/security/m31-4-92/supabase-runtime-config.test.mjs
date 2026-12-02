import test from "node:test";
import assert from "node:assert/strict";
import { resolveSupabaseClientConfig } from "../../../lib/security/supabase-runtime-config.mjs";

const DEV_REF = "devprojectref0000001";
const STAGING_REF = "stageprojectref00001";
const PUBLIC_KEY = "synthetic-public-anon-key";

function env(overrides = {}) {
  return {
    NEXT_PUBLIC_APP_ENV: "development",
    NEXT_PUBLIC_SUPABASE_URL: `https://${DEV_REF}.supabase.co`,
    NEXT_PUBLIC_SUPABASE_ANON_KEY: PUBLIC_KEY,
    NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF: DEV_REF,
    NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL: "false",
    ...overrides,
  };
}

test("resolves an explicitly allowlisted development configuration", () => {
  assert.deepEqual(resolveSupabaseClientConfig(env()), {
    url: `https://${DEV_REF}.supabase.co`,
    publicKey: PUBLIC_KEY,
  });
});

test("resolves an explicitly allowlisted staging configuration", () => {
  assert.deepEqual(resolveSupabaseClientConfig(env({
    NEXT_PUBLIC_APP_ENV: "staging",
    NEXT_PUBLIC_SUPABASE_URL: `https://${STAGING_REF}.supabase.co`,
    NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF: STAGING_REF,
  })), {
    url: `https://${STAGING_REF}.supabase.co`,
    publicKey: PUBLIC_KEY,
  });
});

test("rejects Production before a Supabase client can be created", () => {
  assert.throws(
    () => resolveSupabaseClientConfig(env({ NEXT_PUBLIC_APP_ENV: "production" })),
    /PRODUCTION_EXCLUDED/,
  );
});

test("rejects a project that differs from the configured allowlist", () => {
  assert.throws(
    () => resolveSupabaseClientConfig(env({
      NEXT_PUBLIC_SUPABASE_URL: `https://${STAGING_REF}.supabase.co`,
    })),
    /ENV_PROJECT_MISMATCH/,
  );
});

test("rejects missing environment and allowlist values", () => {
  assert.throws(
    () => resolveSupabaseClientConfig(env({ NEXT_PUBLIC_APP_ENV: undefined })),
    /INVALID_ENVIRONMENT/,
  );
  assert.throws(
    () => resolveSupabaseClientConfig(env({ NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF: undefined })),
    /MISSING_PROJECT_ALLOWLIST/,
  );
});

test("rejects local Supabase unless explicitly enabled and allowlisted", () => {
  const local = env({
    NEXT_PUBLIC_SUPABASE_URL: "http://127.0.0.1:54321",
    NEXT_PUBLIC_SUPABASE_ALLOWED_PROJECT_REF: "local",
  });
  assert.throws(() => resolveSupabaseClientConfig(local), /LOCAL_ENDPOINT_NOT_ALLOWED/);
  assert.deepEqual(resolveSupabaseClientConfig({
    ...local,
    NEXT_PUBLIC_SUPABASE_ALLOW_LOCAL: "true",
  }), {
    url: "http://127.0.0.1:54321",
    publicKey: PUBLIC_KEY,
  });
});

test("does not expose URL or key values in validation errors", () => {
  const privateLikeKey = "synthetic-key-that-must-not-appear-in-error";
  assert.throws(
    () => resolveSupabaseClientConfig(env({
      NEXT_PUBLIC_SUPABASE_URL: "not a valid url",
      NEXT_PUBLIC_SUPABASE_ANON_KEY: privateLikeKey,
    })),
    (error) => {
      assert.equal(error.message.includes(privateLikeKey), false);
      assert.equal(error.message.includes("not a valid url"), false);
      return true;
    },
  );
});
