import type { Metadata } from "next";
import "@bigshor/design-tokens/tokens.css";
import "./globals.css";

export const metadata: Metadata = { title: "BIGSHOR Admin", robots: { index: false, follow: false } };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en-IN">
      <body>{children}</body>
    </html>
  );
}
