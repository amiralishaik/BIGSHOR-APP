import type { EventExtras } from "@/lib/queries";

/** Good to know, answered questions and reviews. Each part shows only when there is something in it. */
export function GoodToKnow({ details: d }: { details: EventExtras["details"] }) {
  if (!d) return null;
  const facts = [
    ["Doors", d.doors_open_minutes ? `Open ${d.doors_open_minutes} minutes before the start` : null], ["Age", d.min_age ? `${d.min_age} and over` : null], ["Languages", d.languages?.join(", ")],
    ["Bring", d.what_to_bring], ["Dress", d.dress_code], ["Food and drink", d.food], ["Parking", d.parking], ["Getting there", d.getting_there], ["Access", d.accessibility], ["House rules", d.house_rules],
  ].filter((f): f is [string, string] => !!f[1]);
  if (!facts.length) return null;
  return <section aria-labelledby="know"><h2 id="know">Good to know</h2><dl className="facts">{facts.map(([k, v]) => <div key={k}><dt>{k}</dt><dd className="prose">{v}</dd></div>)}</dl></section>;
}

export function Questions({ faqs, questions }: Pick<EventExtras, "faqs" | "questions">) {
  if (!faqs.length && !questions.length) return null;
  return (
    <section aria-labelledby="faq">
      <h2 id="faq">Questions and answers</h2>
      {faqs.map((f) => <details key={f.question}><summary>{f.question}</summary><p className="prose">{f.answer}</p></details>)}
      {questions.map((q) => <details key={q.id}><summary>{q.body}</summary><p className="prose">{q.answer}</p><p className="muted">Asked by {q.asked_by}</p></details>)}
    </section>
  );
}

export function Reviews({ reviews }: Pick<EventExtras, "reviews">) {
  if (!reviews.length) return null;
  const average = reviews.reduce((n, r) => n + r.rating, 0) / reviews.length;
  return (
    <section aria-labelledby="reviews">
      <h2 id="reviews">Reviews</h2>
      <p>{average.toFixed(1)} out of 5, from {reviews.length} {reviews.length === 1 ? "person" : "people"} who went.</p>
      <ul className="tiers">
        {reviews.slice(0, 20).map((r) => (
          <li key={r.id}><span><strong>{r.name}</strong>{r.body && <><br /><span className="prose">{r.body}</span></>}{r.reply && <><br /><span className="muted">The organizer: {r.reply}</span></>}</span><span className="nowrap">{r.rating} of 5</span></li>
        ))}
      </ul>
    </section>
  );
}
