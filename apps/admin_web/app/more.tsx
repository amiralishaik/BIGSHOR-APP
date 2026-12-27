"use client";
import { useEffect, useState } from "react";
import { inr, supabase, when, words } from "@/lib/supabase";
import { bannerProblem, change, hasBlanks, matches, SUPPORT_REPLIES, total, waited } from "@/lib/tools";
import { Choice, CopyId, Export, FilterBox, Message, Panel, Table, useAction, useLoad } from "./ui";

const db = () => supabase!;

// ---------------------------------------------------------------- Growth

type Day = { day: string; members: number; tickets: number; sales_paise: number };
type Measure = "members" | "tickets" | "sales_paise";

const MEASURES: [Measure, string][] = [["members", "New members"], ["tickets", "Tickets booked"], ["sales_paise", "Ticket sales"]];
const dayName = (iso: string) => new Intl.DateTimeFormat("en-IN", { day: "numeric", month: "short", timeZone: "UTC" }).format(new Date(iso));

/** One measure per day. The same numbers are in a table below the chart. */
export function Growth() {
  const [days, setDays] = useState("30");
  const [measure, setMeasure] = useState<Measure>("tickets");
  const state = useLoad<Day[]>(() => db().rpc("admin_growth", { p_days: Number(days) }), [days]);
  const rows = state.data ?? [];
  const show = (n: number) => (measure === "sales_paise" ? inr(n) : n.toLocaleString("en-IN"));
  const most = Math.max(1, ...rows.map((d) => Number(d[measure])));
  const diff = change(rows, measure);
  const label = MEASURES.find(([id]) => id === measure)![1];
  return (
    <Panel title="Day by day" state={state} empty="No numbers yet." tools={<>
      <Choice label="What to show" value={measure} set={(v) => setMeasure(v as Measure)} options={MEASURES} />
      <Choice label="How far back" value={days} set={setDays} options={[["7", "Last 7 days"], ["30", "Last 30 days"], ["90", "Last 90 days"]]} />
      <Export name="growth" head={["Day", "New members", "Tickets", "Sales in rupees"]} rows={() => rows.map((d) => [d.day, d.members, d.tickets, d.sales_paise / 100])} />
    </>}>
      <p><strong>{show(total(rows, measure))}</strong> in {rows.length} days{diff !== null && <span className="muted">, {diff === 0 ? "the same as" : `${Math.abs(diff)}% ${diff > 0 ? "more than" : "less than"}`} the half before</span>}</p>
      <div className="bars" role="img" aria-label={`${label} per day. The numbers are in the table below.`}>
        {rows.map((d) => <div key={d.day} title={`${dayName(d.day)}: ${show(d[measure])}`}><span style={{ height: `${(Number(d[measure]) / most) * 100}%` }} /></div>)}
      </div>
      {rows.length > 0 && <div className="row between muted small"><span>{dayName(rows[0].day)}</span><span>Most in a day: {show(Math.max(...rows.map((d) => Number(d[measure]))))}</span><span>{dayName(rows[rows.length - 1].day)}</span></div>}
      <details>
        <summary>Show as a table</summary>
        <Table head={["Day", "New members", "Tickets", "Sales"]}>
          {[...rows].reverse().map((d) => <tr key={d.day}><td>{dayName(d.day)}</td><td className="num">{d.members}</td><td className="num">{d.tickets}</td><td className="num">{inr(d.sales_paise)}</td></tr>)}
        </Table>
      </details>
    </Panel>
  );
}

// ---------------------------------------------------------------- One person

type Facts = { joined: string; status: string; orders: number; tickets: number; connections: number; reports_against: number; reports_made: number; blocked_by: number; help_requests: number };

/** What matters before suspending someone or answering them. Counts only, never messages. */
export function PersonFacts({ id, name, close }: { id: string; name: string; close: () => void }) {
  const state = useLoad<Facts>(() => db().rpc("admin_person", { p_profile: id }), [id]);
  const f = state.data;
  return (
    <div className="notice">
      <Panel title={name} state={state}>
        {f && (
          <dl className="stats">
            {([
              ["Member since", when(f.joined)], ["Account", words(f.status), f.status !== "active"], ["Paid and free orders", f.orders], ["Tickets", f.tickets], ["Connections", f.connections],
              ["Reports about them", f.reports_against, f.reports_against > 0], ["Reports they made", f.reports_made], ["Blocked by", f.blocked_by, f.blocked_by > 2], ["Help requests", f.help_requests],
            ] as [string, string | number, boolean?][]).map(([label, value, urgent]) => <div key={label} className={urgent ? "urgent" : undefined}><dt>{label}</dt><dd className={typeof value === "string" ? "text" : undefined}>{value}</dd></div>)}
          </dl>
        )}
      </Panel>
      <div className="row end"><button className="ghost" onClick={close}>Close details</button></div>
    </div>
  );
}

// ---------------------------------------------------------------- Help requests

type Ticket = {
  id: string; topic: string; body: string; status: string; reply: string | null; order_id: string | null; app_version: string | null;
  created_at: string; profile_id: string; name: string; username: string;
};

export function Support() {
  const [all, setAll] = useState("open");
  const [topic, setTopic] = useState("");
  const [find, setFind] = useState("");
  const [person, setPerson] = useState<Ticket | null>(null);
  const state = useLoad<Ticket[]>(() => db().rpc("admin_support_requests", { p_open_only: all === "open" }), [all]);
  const { busy, message, run } = useAction(state.reload);
  const rows = state.data ?? [];
  const shown = rows.filter((t) => (!topic || t.topic === topic) && matches(find, t.name, t.username, t.body, t.order_id));
  const answer = (t: Ticket, p_reply: string, p_close: boolean) =>
    run(() => db().rpc("answer_support", { p_request: t.id, p_reply, p_close }), p_reply ? `Sent to ${t.name}.` : "Closed without a reply.");
  return (
    <>
      <div className="row"><Choice label="Which requests" value={all} set={setAll} options={[["open", "Waiting for an answer"], ["all", "All requests"]]} /></div>
      <Message value={message} />
      {person && <PersonFacts key={person.profile_id} id={person.profile_id} name={person.name} close={() => setPerson(null)} />}
      <Panel title="Help requests" state={state} empty={all === "open" ? "Nobody is waiting for an answer." : "No help requests yet."} count={state.data ? [shown.length, rows.length] : undefined} tools={<>
        <FilterBox label="Filter by name, words or order" value={find} set={setFind} />
        <Choice label="Topic" value={topic} set={setTopic} options={[["", "Every topic"], ...[...new Set(rows.map((t) => t.topic))].sort().map((t) => [t, words(t)] as [string, string])]} />
        <Export name="help-requests" head={["Asked", "Topic", "Status", "Name", "Question", "Reply"]} rows={() => shown.map((t) => [when(t.created_at), t.topic, t.status, t.name, t.body, t.reply])} />
      </>}>
        {shown.map((t) => <Request key={`${t.id}${t.status}`} t={t} busy={busy} answer={answer} about={() => { setPerson(t); window.scrollTo({ top: 0 }); }} />)}
      </Panel>
    </>
  );
}

function Request({ t, busy, answer, about }: { t: Ticket; busy: boolean; answer: (t: Ticket, reply: string, close: boolean) => void; about: () => void }) {
  const [text, setText] = useState("");
  const blanks = hasBlanks(text);
  return (
    <article className="notice">
      <h3>{t.topic === "safety" ? <strong className="error">Safety</strong> : words(t.topic)}{t.status !== "open" && <span className="pill">{words(t.status)}</span>}</h3>
      <p className="muted">
        {t.name} (@{t.username}) · {when(t.created_at)}, waiting {waited(t.created_at)}{t.app_version && ` · app ${t.app_version}`}{t.order_id && <> · order <CopyId id={t.order_id} /></>}
      </p>
      <p className="prose">{t.body}</p>
      {t.reply && <blockquote>Our last reply: {t.reply}</blockquote>}
      <label>
        Reply to {t.name}
        <textarea rows={3} maxLength={2000} value={text} onChange={(e) => setText(e.target.value)} />
      </label>
      <details>
        <summary>Common replies</summary>
        <div className="row">{SUPPORT_REPLIES.map((r) => <button key={r} type="button" className="ghost suggestion" onClick={() => setText(r)}>{r}</button>)}</div>
      </details>
      {blanks && <p className="error" role="status">Fill in the parts in [brackets] first.</p>}
      <div className="row">
        <button className="button" disabled={busy || blanks || !text.trim()} onClick={() => answer(t, text.trim(), false)}>Send reply</button>
        <button className="ghost" disabled={busy || blanks} onClick={() => answer(t, text.trim(), true)}>{text.trim() ? "Send and close" : "Close without a reply"}</button>
        <button className="ghost" onClick={about}>About this person</button>
      </div>
    </article>
  );
}

// ---------------------------------------------------------------- App home

type BannerValue = { active: boolean; title: string; body: string; link: string };

const NO_BANNER: BannerValue = { active: false, title: "", body: "", link: "" };

/** The message at the top of the app's home screen. */
export function Banner() {
  const state = useLoad<{ value: BannerValue } | null>(() => db().from("platform_settings").select("value").eq("key", "home_banner").maybeSingle<{ value: BannerValue }>());
  const { busy, message, run } = useAction(state.reload);
  const [b, setB] = useState<BannerValue | null>(null);
  useEffect(() => { if (state.data) setB({ ...NO_BANNER, ...state.data.value }); }, [state.data]);
  const problem = b && bannerProblem(b);
  const set = (part: Partial<BannerValue>) => setB((old) => ({ ...old!, ...part }));
  return (
    <>
      <Message value={message} />
      <Panel title="Message on the app's home screen" state={state}>
        {!b ? <p className="muted">The server doesn&apos;t have this setting yet. Apply the latest database migration first.</p> : (
          <form className="form" onSubmit={(e) => {
            e.preventDefault();
            // Asking for the changed row back: a change the rules refuse touches no rows and gives no error.
            void run(async () => {
              const { data, error } = await db().from("platform_settings").update({ value: { ...b, title: b.title.trim(), body: b.body.trim(), link: b.link.trim() } }).eq("key", "home_banner").select("key");
              return { error: error ?? (data?.length ? null : { message: "not_allowed" }) };
            }, b.active ? "Saved. Everyone sees it the next time they open the app." : "Saved. The message is off.");
          }}>
            <label className="check"><input type="checkbox" checked={b.active} onChange={(e) => set({ active: e.target.checked })} /> Show the message</label>
            <label>Title<input maxLength={80} value={b.title} onChange={(e) => set({ title: e.target.value })} /></label>
            <label>Message<textarea rows={3} maxLength={240} value={b.body} onChange={(e) => set({ body: e.target.value })} /><span className="muted small">{240 - b.body.length} characters left</span></label>
            <label>Link (optional)<input placeholder="https://bigshor.com/help or /help" value={b.link} onChange={(e) => set({ link: e.target.value })} /></label>
            {problem && <p className="error" role="status">{problem}</p>}
            <section aria-label="How it looks" className="flags"><strong>{b.title || "Title"}</strong><p className="prose">{b.body || "Message"}</p></section>
            <p><button className="button" disabled={busy || !!problem}>Save</button></p>
          </form>
        )}
      </Panel>
    </>
  );
}
