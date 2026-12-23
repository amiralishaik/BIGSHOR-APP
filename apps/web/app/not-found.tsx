import Link from "next/link";

export const metadata = { title: "Page not found" };

export default function NotFound() {
  return (
    <main>
      <h1>We can&apos;t find that page</h1>
      <p>The event may have been removed, or the link may be incomplete.</p>
      <p className="actions"><Link className="button" href="/">See upcoming events</Link> <Link className="quiet" href="/help">Get help</Link></p>
    </main>
  );
}
