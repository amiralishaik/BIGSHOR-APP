import type { AddressInfo } from "node:net";
import type { Server } from "node:http";
import { afterEach, expect, test, vi } from "vitest";
import { createApp, type Services } from "../../src/app.js";

let server: Server | undefined;
afterEach(() => { server?.close(); vi.restoreAllMocks(); });

const person = "00000000-0000-4000-8000-000000000001";

function start(change: { appCheck?: "enforce" | "monitor"; asPerson?: Services["db"]["asPerson"] } = {}) {
  const app = createApp({
    config: { appCheck: change.appCheck ?? "enforce", allowedOrigins: ["https://app.example.com"] },
    db: {
      personFor: async () => person,
      asPerson: change.asPerson ?? (async (id, work) => work(async () => ({ rows: [{ id, full_name: "Asha" }] }) as never)),
    },
    verifier: {
      idToken: async (t) => { if (t !== "good") throw new Error("bad token"); return { uid: "u1", email: null, phone: null }; },
      appCheck: async (t) => { if (t !== "real-app") throw new Error("bad app"); },
    },
  });
  server = app.listen(0);
  const base = `http://127.0.0.1:${(server.address() as AddressInfo).port}`;
  return (path: string, headers: Record<string, string> = {}, init: RequestInit = {}) => fetch(base + path, { ...init, headers });
}
const good = { authorization: "Bearer good", "x-firebase-appcheck": "real-app" };

test("a signed-in person in the real app gets their own profile", async () => {
  const res = await start()("/v1/me", good);
  expect(res.status).toBe(200);
  expect(await res.json()).toEqual({ id: person, profile: { id: person, full_name: "Asha" } });
  expect(res.headers.get("cache-control")).toBe("no-store");
});

test("no token, a bad token and a malformed header are all refused", async () => {
  const call = start();
  for (const authorization of [undefined, "Bearer bad", "good", "Bearer "]) {
    const headers = { "x-firebase-appcheck": "real-app", ...(authorization === undefined ? {} : { authorization }) };
    const res = await call("/v1/me", headers);
    expect(res.status).toBe(401);
    expect((await res.json() as { error: string }).error).toBe("not_signed_in");
  }
});

test("App Check refuses unknown apps when enforced and only logs when watching", async () => {
  const warn = vi.spyOn(console, "warn").mockImplementation(() => {});
  const call = start();
  for (const token of [undefined, "fake"]) {
    const res = await call("/v1/me", { authorization: "Bearer good", ...(token ? { "x-firebase-appcheck": token } : {}) });
    expect((await res.json() as { error: string }).error).toBe("app_not_verified");
  }
  expect(warn).not.toHaveBeenCalled();
  server?.close();
  expect((await start({ appCheck: "monitor" })("/v1/me", { authorization: "Bearer good" })).status).toBe(200);
  expect(warn).toHaveBeenCalledOnce();
});

test("only listed websites may call from a browser", async () => {
  const call = start();
  const ok = await call("/v1/me", { origin: "https://app.example.com" }, { method: "OPTIONS" });
  expect([ok.status, ok.headers.get("access-control-allow-origin")]).toEqual([204, "https://app.example.com"]);
  expect((await call("/v1/health", { origin: "https://evil.example.com" })).headers.get("access-control-allow-origin")).toBeNull();
});

test("database refusals keep their meaning, and faults are logged but not shown", async () => {
  const log = vi.spyOn(console, "error").mockImplementation(() => {});
  const failing = (error: Error) => start({ asPerson: async () => { throw error; } })("/v1/me", good);
  for (const [error, status, code] of [
    [new Error("sold_out"), 409, "sold_out"],
    [Object.assign(new Error("permission denied for table orders"), { code: "42501" }), 403, "forbidden"],
  ] as const) {
    const res = await failing(error);
    expect([res.status, (await res.json() as { error: string }).error]).toEqual([status, code]);
    server?.close();
  }
  expect(log).not.toHaveBeenCalled();
  const res = await failing(new Error("connection to 10.0.0.3 refused"));
  const body = await res.text();
  expect(res.status).toBe(500);
  expect(body).not.toContain("10.0.0.3");
  expect(log.mock.calls[0]?.[0]).toContain((JSON.parse(body) as { requestId: string }).requestId);
});

test("bad JSON and unknown paths get clear answers", async () => {
  const call = start();
  expect((await call("/v1/me", { ...good, "content-type": "application/json" }, { method: "POST", body: "{" })).status).toBe(400);
  expect((await call("/v1/nope", good)).status).toBe(404);
});
