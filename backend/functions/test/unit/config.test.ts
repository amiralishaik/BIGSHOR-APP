import { expect, test } from "vitest";
import { readConfig } from "../../src/config.js";

const good = { DATABASE_URL: "postgres://x", APP_CHECK: "enforce", ALLOWED_ORIGINS: "https://a.com, http://localhost:3000" };

test("reads good settings", () => {
  expect(readConfig(good)).toEqual({ databaseUrl: "postgres://x", appCheck: "enforce", allowedOrigins: ["https://a.com", "http://localhost:3000"] });
});
test("refuses to start with a missing or wrong setting", () => {
  for (const bad of [{ DATABASE_URL: "" }, { APP_CHECK: undefined }, { APP_CHECK: "off" }, { ALLOWED_ORIGINS: "*" }, { ALLOWED_ORIGINS: "https://a.com/" }]) {
    expect(() => readConfig({ ...good, ...bad })).toThrow();
  }
});
