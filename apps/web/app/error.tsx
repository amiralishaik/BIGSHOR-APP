"use client";

export default function ErrorPage({ reset }: { error: Error; reset: () => void }) {
  return (
    <main>
      <h1>This page didn&apos;t load</h1>
      <p>We couldn&apos;t reach our server. Check your connection and try again.</p>
      <p><button className="button" onClick={reset}>Try again</button></p>
    </main>
  );
}
