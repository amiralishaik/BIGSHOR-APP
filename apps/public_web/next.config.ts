import type { NextConfig } from "next";

const securityHeaders = [
  { key: "X-Content-Type-Options", value: "nosniff" },
  { key: "X-Frame-Options", value: "DENY" },
  { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
  { key: "Permissions-Policy", value: "camera=(), microphone=(), geolocation=()" },
  { key: "Strict-Transport-Security", value: "max-age=31536000; includeSubDomains" },
  { key: "Content-Security-Policy", value: "frame-ancestors 'none'; base-uri 'self'; object-src 'none'; form-action 'self'" },
];

const config: NextConfig = {
  transpilePackages: ["@bigshor/design-tokens", "@bigshor/content"],
  poweredByHeader: false,
  // Older links and the app's settings use these names.
  redirects: async () => [
    { source: "/support", destination: "/help", permanent: false },
    { source: "/community-guidelines", destination: "/guidelines", permanent: false },
    { source: "/faq", destination: "/help", permanent: false },
  ],
  headers: async () => [{ source: "/:path*", headers: securityHeaders }],
};

export default config;
