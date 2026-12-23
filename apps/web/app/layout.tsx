import type { Metadata, Viewport } from "next";
import Link from "next/link";
import { SITE_URL } from "@/lib/supabase";
import "@bigshor/design-tokens/tokens.css";
import "./globals.css";

const description = "Find events near you, book tickets, and meet the people who share your interests.";

export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  title: { default: "BIGSHOR – Life, Connected", template: "%s · BIGSHOR" },
  description,
  openGraph: { siteName: "BIGSHOR", type: "website", locale: "en_IN", title: "BIGSHOR – Life, Connected", description },
  twitter: { card: "summary_large_image" },
};

export const viewport: Viewport = {
  colorScheme: "light dark",
  themeColor: [
    { media: "(prefers-color-scheme: light)", color: "#FFFFFF" },
    { media: "(prefers-color-scheme: dark)", color: "#0E0E14" },
  ],
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en-IN">
      <body>
        <a href="#content" className="skip">Skip to content</a>
        <header className="site">
          <Link href="/" className="brand">BIGSHOR</Link>
          <nav aria-label="Main"><a href="https://news.bigshor.com">News</a></nav>
        </header>
        <div id="content" tabIndex={-1}>{children}</div>
        <footer className="site">
          <nav aria-label="Footer">
            <a href="https://bigshor.com/support">Help</a>
            <a href="https://bigshor.com/community-guidelines">Community guidelines</a>
            <a href="https://bigshor.com/terms">Terms</a>
            <a href="https://bigshor.com/privacy">Privacy</a>
          </nav>
          <p className="muted">BIGSHOR. Life, connected. For people aged 18 and over.</p>
        </footer>
      </body>
    </html>
  );
}
