import type { Metadata, Viewport } from "next";
import Link from "next/link";
import { content } from "@/lib/content";
import { SITE_URL } from "@/lib/supabase";
import "@bigshor/design-tokens/tokens.css";
import "./globals.css";

const description = "Find events near you, book tickets, and meet the people who share your interests.";

export const metadata: Metadata = {
  metadataBase: new URL(SITE_URL),
  title: { default: "BIGSHOR – Life, Connected", template: "%s · BIGSHOR" },
  description,
  applicationName: "BIGSHOR",
  alternates: { types: { "application/rss+xml": "/feed.xml" } },
  formatDetection: { telephone: false },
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
          <nav aria-label="Main">
            <Link href="/">Events</Link>
            <Link href="/organizers">Host</Link>
            <Link href="/help">Help</Link>
            <a href="https://news.bigshor.com">News</a>
          </nav>
        </header>
        <div id="content" tabIndex={-1}>{children}</div>
        <footer className="site">
          <div className="columns">
            <nav aria-labelledby="f-cities"><h2 id="f-cities">Cities</h2><ul>{content.cityGuides.slice(0, 8).map((c) => <li key={c.slug}><Link href={`/city/${c.slug}`}>{c.name}</Link></li>)}<li><Link href="/city">All cities</Link></li></ul></nav>
            <nav aria-labelledby="f-things"><h2 id="f-things">Things to do</h2><ul>{content.categoryGuides.slice(0, 8).map((c) => <li key={c.slug}><Link href={`/c/${c.slug}`}>{c.name}</Link></li>)}</ul></nav>
            <nav aria-labelledby="f-help"><h2 id="f-help">Help</h2><ul>
              <li><Link href="/help">Help centre</Link></li>
              <li><Link href="/guides">Guides to going out</Link></li>
              <li><Link href="/what-if">If something goes wrong</Link></li>
              <li><Link href="/safety">Staying safe</Link></li>
              <li><Link href="/guidelines">Community guidelines</Link></li>
              <li><Link href="/glossary">Words we use</Link></li>
            </ul></nav>
            <nav aria-labelledby="f-about"><h2 id="f-about">BIGSHOR</h2><ul>
              <li><Link href="/organizers">For organizers</Link></li>
              <li><Link href="/plan">Plan an event</Link></li>
              <li><Link href="/whats-new">What&apos;s new</Link></li>
              <li><Link href="/your-data">Your information</Link></li>
              <li><a href="https://bigshor.com/terms">Terms</a></li>
              <li><a href="https://bigshor.com/privacy">Privacy</a></li>
              <li><a href="/feed.xml">Events feed (RSS)</a></li>
            </ul></nav>
          </div>
          <p className="muted">BIGSHOR. Life, connected. For people aged 18 and over.</p>
        </footer>
      </body>
    </html>
  );
}
