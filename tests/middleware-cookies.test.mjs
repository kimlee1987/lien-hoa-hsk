import test from "node:test";
import assert from "node:assert/strict";
import { applyCookiesToResponse } from "../lib/middleware-cookies.mjs";

function createResponse() {
  const written = [];
  return {
    written,
    cookies: {
      set(name, value, options) {
        written.push({ name, value, options });
      },
    },
  };
}

test("reapplies every refreshed Supabase cookie to a replacement response", () => {
  const response = createResponse();
  const cookies = [
    { name: "sb-access-token", value: "access", options: { httpOnly: true, path: "/", sameSite: "lax" } },
    { name: "sb-refresh-token", value: "refresh", options: { httpOnly: true, path: "/", secure: true } },
  ];

  assert.equal(applyCookiesToResponse(response, cookies), response);
  assert.deepEqual(response.written, cookies);
});

test("returns response unchanged when there are no refreshed cookies", () => {
  const response = createResponse();
  assert.equal(applyCookiesToResponse(response), response);
  assert.deepEqual(response.written, []);
});

test("does not mutate the supplied cookie list", () => {
  const response = createResponse();
  const cookies = [{ name: "session", value: "new", options: { path: "/" } }];
  const snapshot = structuredClone(cookies);

  applyCookiesToResponse(response, cookies);

  assert.deepEqual(cookies, snapshot);
  assert.deepEqual(response.written, snapshot);
});
