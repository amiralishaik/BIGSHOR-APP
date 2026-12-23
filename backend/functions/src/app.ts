import { randomUUID } from "node:crypto";
import express, { type NextFunction, type Request, type RequestHandler, type Response } from "express";
import type { Config } from "./config.js";
import type { Database, FirebaseAccount } from "./db.js";
import { ApiError, toApiError } from "./errors.js";

/** The two Firebase checks, passed in so tests can stand in for them. Both throw when a token is not valid. */
export interface Verifier {
  idToken(token: string): Promise<FirebaseAccount>;
  appCheck(token: string): Promise<void>;
}

export interface Services {
  config: Pick<Config, "appCheck" | "allowedOrigins">;
  db: Pick<Database, "asPerson" | "personFor">;
  verifier: Verifier;
}

export function createApp({ config, db, verifier }: Services): express.Express {
  const app = express();
  app.disable("x-powered-by");

  app.use((req, res, next) => {
    res.locals.requestId = randomUUID();
    res.set({ "X-Request-Id": res.locals.requestId, "Cache-Control": "no-store", Vary: "Origin" });
    const origin = req.get("origin");
    if (origin && config.allowedOrigins.includes(origin)) {
      res.set({
        "Access-Control-Allow-Origin": origin,
        "Access-Control-Allow-Headers": "authorization, content-type, x-firebase-appcheck, idempotency-key",
        "Access-Control-Allow-Methods": "GET, POST, PATCH, DELETE",
        "Access-Control-Expose-Headers": "x-request-id",
        "Access-Control-Max-Age": "3600",
      });
    }
    if (req.method === "OPTIONS") res.status(204).end();
    else next();
  });

  app.get("/v1/health", (_req, res) => { res.json({ status: "ok" }); });

  const fromOurApp: RequestHandler = async (req, res, next) => {
    const token = req.get("x-firebase-appcheck");
    const valid = token !== undefined && await verifier.appCheck(token).then(() => true, () => false);
    if (!valid && config.appCheck === "enforce") throw new ApiError(401, "app_not_verified");
    if (!valid) console.warn(JSON.stringify({ severity: "WARNING", message: "request without App Check", requestId: res.locals.requestId }));
    next();
  };

  const signedIn: RequestHandler = async (req, res, next) => {
    const token = /^Bearer (\S+)$/.exec(req.get("authorization") ?? "")?.[1];
    if (!token) throw new ApiError(401, "not_signed_in");
    const account = await verifier.idToken(token).catch(() => { throw new ApiError(401, "not_signed_in"); });
    res.locals.personId = await db.personFor(account);
    next();
  };

  app.use("/v1", fromOurApp, express.json({ limit: "100kb" }));

  // `profile` is null until the person finishes onboarding.
  app.get("/v1/me", signedIn, async (_req, res) => {
    const { rows } = await db.asPerson(res.locals.personId, (query) => query("select * from my_profile()"));
    res.json({ id: res.locals.personId, profile: rows[0] ?? null });
  });

  app.use(() => { throw new ApiError(404, "not_found"); });

  app.use((error: unknown, req: Request, res: Response, _next: NextFunction) => {
    const known = toApiError(error);
    if (!known) {
      // The path and the fault only. Never the body, the token or who asked.
      console.error(JSON.stringify({
        severity: "ERROR", message: "request failed", requestId: res.locals.requestId, method: req.method, path: req.path,
        error: error instanceof Error ? error.stack : String(error),
      }));
    }
    res.status(known?.status ?? 500).json({ error: known?.code ?? "server_error", requestId: res.locals.requestId });
  });

  return app;
}
