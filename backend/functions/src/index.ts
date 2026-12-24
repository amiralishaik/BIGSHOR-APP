import { initializeApp } from "firebase-admin/app";
import { getAppCheck } from "firebase-admin/app-check";
import { getAuth } from "firebase-admin/auth";
import type { Express } from "express";
import { defineSecret, defineString } from "firebase-functions/params";
import { onRequest } from "firebase-functions/v2/https";
import { createApp, type Verifier } from "./app.js";
import { readConfig } from "./config.js";
import { Database } from "./db.js";

const databaseUrl = defineSecret("DATABASE_URL");
const appCheck = defineString("APP_CHECK", { description: 'Must be "enforce" in production; "monitor" only logs' });
const allowedOrigins = defineString("ALLOWED_ORIGINS", { description: "Websites that may call the API, separated by commas" });

initializeApp();

const verifier: Verifier = {
  async idToken(token) {
    const user = await getAuth().verifyIdToken(token);
    return { uid: user.uid, email: user.email ?? null, phone: user.phone_number ?? null };
  },
  async appCheck(token) {
    await getAppCheck().verifyToken(token);
  },
};

// Built on the first request, because secrets are not available while Firebase reads this file to deploy it.
let app: Express | undefined;
function start(): Express {
  const config = readConfig({ DATABASE_URL: databaseUrl.value(), APP_CHECK: appCheck.value(), ALLOWED_ORIGINS: allowedOrigins.value() });
  return createApp({ config, db: Database.connect(config.databaseUrl), verifier });
}

export const api = onRequest(
  { region: "asia-south1", maxInstances: 10, memory: "512MiB", timeoutSeconds: 30, secrets: [databaseUrl] },
  (req, res) => { (app ??= start())(req, res); },
);
