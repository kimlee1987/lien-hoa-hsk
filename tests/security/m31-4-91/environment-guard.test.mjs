import test from "node:test";
import assert from "node:assert/strict";
import { validateSupabaseEnvironment } from "../../../lib/security/environment-guard.mjs";

const DEV_REF = "devprojectref0000001";
const STAGING_REF = "stageprojectref00001";
const PRODUCTION_REF = "prodprojectref000001";
const PUBLIC_KEY = "synthetic-public-anon-key";

function config(overrides = {}) {
  return {
    environment: "development",
    url: `https://${DEV_REF}.supabase.co`,
    publicKey: PUBLIC_KEY,
    allowedProjectRefs: {
      development: [DEV_REF],
      test: [DEV_REF],
      staging: [STAGING_REF],
    },
    ...overrides,
  };
}

test("accepts an exact allowlisted development project", () => {
  assert.deepEqual(validateSupabaseEnvironment(config()), {
    ok: true,
    environment: "development",
    projectRef: DEV_REF,
  });
});

test("rejects a missing URL", () => {
  assert.deepEqual(validateSupabaseEnvironment(config({ url: "" })), {
    ok: false,
    code: "MISSING_URL",
  });
});

test("rejects a missing public key", () => {
  assert.deepEqual(validateSupabaseEnvironment(config({ publicKey: " " })), {
    ok: false,
    code: "MISSING_PUBLIC_KEY",
  });
});

test("rejects malformed URLs", () => {
  assert.equal(validateSupabaseEnvironment(config({ url: "not a url" })).code, "INVALID_URL");
});

test("rejects the reserved .invalid example endpoint", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: "https://your-project-ref.invalid" })).code,
    "INVALID_HOST",
  );
});


test("rejects nonstandard ports on managed Supabase endpoints", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: `https://${DEV_REF}.supabase.co:444` })).code,
    "INVALID_HOST",
  );
});

test("rejects non-HTTPS remote Supabase endpoints", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: `http://${DEV_REF}.supabase.co` })).code,
    "HTTPS_REQUIRED",
  );
});

test("rejects unexpected hosts", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: "https://supabase.example.com" })).code,
    "INVALID_HOST",
  );
});

test("rejects malformed Supabase project references", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: "https://shortref.supabase.co" })).code,
    "INVALID_PROJECT_REF",
  );
});

test("rejects project refs absent from the environment allowlist", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: `https://${STAGING_REF}.supabase.co` })).code,
    "ENV_PROJECT_MISMATCH",
  );
});

test("rejects a missing environment allowlist", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ allowedProjectRefs: { development: [] } })).code,
    "MISSING_PROJECT_ALLOWLIST",
  );
});

test("rejects a Production project ref in the staging environment", () => {
  assert.equal(
    validateSupabaseEnvironment(config({
      environment: "staging",
      url: `https://${PRODUCTION_REF}.supabase.co`,
    })).code,
    "ENV_PROJECT_MISMATCH",
  );
});

test("always blocks the known Production project ref even if it is mistakenly allowlisted", () => {
  const knownProductionRef = "kpqvmfmcbhqdkhukknfk";
  assert.equal(
    validateSupabaseEnvironment(config({
      url: `https://${knownProductionRef}.supabase.co`,
      allowedProjectRefs: { development: [knownProductionRef] },
    })).code,
    "ENV_PROJECT_MISMATCH",
  );
});

test("does not enable Production validation in this scoped utility", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ environment: "production" })).code,
    "PRODUCTION_EXCLUDED",
  );
});

test("rejects URL credentials", () => {
  assert.equal(
    validateSupabaseEnvironment(config({
      url: `https://user:password@${DEV_REF}.supabase.co`,
    })).code,
    "URL_CREDENTIALS_NOT_ALLOWED",
  );
});

test("rejects query strings", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: `https://${DEV_REF}.supabase.co?token=x` })).code,
    "URL_QUERY_OR_FRAGMENT_NOT_ALLOWED",
  );
});

test("rejects URL fragments", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: `https://${DEV_REF}.supabase.co#fragment` })).code,
    "URL_QUERY_OR_FRAGMENT_NOT_ALLOWED",
  );
});

test("rejects non-root URL paths", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ url: `https://${DEV_REF}.supabase.co/rest/v1` })).code,
    "URL_PATH_NOT_ALLOWED",
  );
});

test("rejects localhost unless explicit local development is enabled", () => {
  assert.equal(
    validateSupabaseEnvironment(config({
      url: "http://127.0.0.1:54321",
      allowedProjectRefs: { development: ["local"] },
    })).code,
    "LOCAL_ENDPOINT_NOT_ALLOWED",
  );
});

test("accepts the explicitly allowlisted local development endpoint", () => {
  assert.deepEqual(
    validateSupabaseEnvironment(config({
      url: "http://127.0.0.1:54321",
      allowedProjectRefs: { development: ["local"] },
      allowLocalDevelopment: true,
    })),
    { ok: true, environment: "development", projectRef: "local" },
  );
});

test("does not permit local endpoints in staging", () => {
  assert.equal(
    validateSupabaseEnvironment(config({
      environment: "staging",
      url: "http://127.0.0.1:54321",
      allowedProjectRefs: { staging: ["local"] },
      allowLocalDevelopment: true,
    })).code,
    "LOCAL_ENDPOINT_NOT_ALLOWED",
  );
});

test("returns no URL or public-key material in success or error results", () => {
  const secretLikeKey = "synthetic-key-value-that-must-not-be-returned";
  const success = validateSupabaseEnvironment(config({ publicKey: secretLikeKey }));
  const failure = validateSupabaseEnvironment(config({
    url: "not a url",
    publicKey: secretLikeKey,
  }));
  assert.equal(JSON.stringify(success).includes(secretLikeKey), false);
  assert.equal(JSON.stringify(failure).includes(secretLikeKey), false);
  assert.equal(JSON.stringify(success).includes(DEV_REF), true);
  assert.equal(JSON.stringify(failure).includes("not a url"), false);
});

test("rejects unknown environment labels", () => {
  assert.equal(
    validateSupabaseEnvironment(config({ environment: "preview" })).code,
    "INVALID_ENVIRONMENT",
  );
});
