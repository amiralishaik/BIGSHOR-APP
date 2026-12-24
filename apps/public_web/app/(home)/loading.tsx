export default function Loading() {
  return (
    <main aria-busy="true">
      <p className="sr-only" role="status">Loading…</p>
      <div className="grid" aria-hidden="true">
        {Array.from({ length: 6 }, (_, i) => <div key={i} className="card skeleton" />)}
      </div>
    </main>
  );
}
