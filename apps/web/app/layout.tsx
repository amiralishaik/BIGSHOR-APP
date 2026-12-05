import type { Metadata } from "next";
import Link from "next/link";
import "@bigshor/design-tokens/tokens.css";
import "./globals.css";

export const metadata: Metadata = {
  title: { default: "BIGSHOR – Life, Connected", template: "%s · BIGSHOR" },
  description: "Find events near you, book tickets, and meet the people who share your interests.",
};

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="en-IN">
      <body>
        <header className="site">
          <Link href="/" className="brand">BIGSHOR</Link>
          <a href="https://news.bigshor.com" className="muted">News</a>
        </header>
        {children}
      </body>
    </html>
  );
}
