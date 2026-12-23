export interface Config {
  databaseUrl: string;
  /** "enforce" refuses requests without a valid App Check token. "monitor" only logs them. */
  appCheck: "enforce" | "monitor";
  /** Websites allowed to call the API from a browser. */
  allowedOrigins: readonly string[];
}

/** Reads the settings and refuses to start with a missing or misspelled one. */
export function readConfig(env: Record<string, string | undefined>): Config {
  const databaseUrl = env.DATABASE_URL;
  if (!databaseUrl) throw new Error("DATABASE_URL is not set");
  const appCheck = env.APP_CHECK;
  if (appCheck !== "enforce" && appCheck !== "monitor") throw new Error('APP_CHECK must be "enforce" or "monitor"');
  const allowedOrigins = (env.ALLOWED_ORIGINS ?? "").split(",").map((o) => o.trim()).filter(Boolean);
  for (const origin of allowedOrigins) {
    if (!URL.canParse(origin) || new URL(origin).origin !== origin) throw new Error(`ALLOWED_ORIGINS has a bad entry: ${origin}`);
  }
  return { databaseUrl, appCheck, allowedOrigins };
}
