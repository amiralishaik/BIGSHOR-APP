"use client";
import { useState } from "react";
import { inr, supabase, when, words } from "@/lib/supabase";
import type { Role } from "./page";
import { ACCOUNT_REASONS, flags, KYC_NOTES, matches, REVIEW_NOTES, rupees, until, waited } from "@/lib/tools";
import { Growth, PersonFacts } from "./more";
import { AskDialog, Choice, CopyId, Export, FilterBox, Message, Panel, Table, useAction, useLoad, type Ask } from "./ui";

const db = () => supabase!;

export type TabProps = { role: Role; open: (tab: string) => void; can: (tab: string) => boolean };

/** "All", then each value present in the rows with its count. */
function choices(all: string, values: string[]): [string, string][] {
  const counts = new Map<string, number>();
  for (const v of values) counts.set(v, (counts.get(v) ?? 0) + 1);
  return [["", all], ...[...counts].sort().map(([v, n]) => [v, `${words(v)} (${n})`] as [string, string])];
}

// ---------------------------------------------------------------- Overview

type Totals = {
  members: number; live_events: number; in_review: number; open_reports: number;
  tickets_30d: number; sales_30d_paise: number; refunds_waiting: number; refunds_failed: number;
};

export function Overview({ open, can }: TabProps) {
  const state = useLoad<Totals>(() => db().rpc("admin_overview"));
  const t = state.data;
  return (
    <>
    <Panel title="Overview" state={state}>
      {t && (
        <dl className="stats">
          {([
            ["Events to review", t.in_review, "events", t.in_review > 0], ["Open reports", t.open_reports, "reports", t.open_reports > 0], ["Failed refunds", t.refunds_failed, "money", t.refunds_failed > 0],
            ["Refunds in progress", t.refunds_waiting, "money"], ["Members", t.members, "people"], ["Live events", t.live_events, "events"], ["Tickets, last 30 days", t.tickets_30d],
            ["Sales, last 30 days", inr(t.sales_30d_paise)], ["Average ticket, last 30 days", t.tickets_30d ? inr(Math.round(t.sales_30d_paise / t.tickets_30d)) : "–"],
          ] as [string, number | string, string?, boolean?][]).map(([label, value, tab, urgent]) => (
            <div key={label} className={urgent ? "urgent" : undefined}>
              <dt>{label}</dt><dd>{typeof value === "number" ? value.toLocaleString("en-IN") : value}</dd>
              {tab && can(tab) && <button className="ghost" aria-label={`Open ${label.toLowerCase()}`} onClick={() => open(tab)}>Open</button>}
            </div>
          ))}
        </dl>
      )}
    </Panel>
    <Growth />
    </>
  );
}

// ---------------------------------------------------------------- Events

type EventRow = {
  id: string; title: string; summary: string | null; description: string | null; cover_url: string | null; starts_at: string; ends_at: string;
  mode: string; city: string | null; status: string; is_featured: boolean;
  organizers: { name: string; kyc_status: string } | null; venues: { name: string; address: string | null } | null;
  categories: { name: string } | null; ticket_tiers: { name: string; price_paise: number; quantity: number; sold: number }[];
};

const EVENT_COLUMNS =
  "id, title, summary, description, cover_url, starts_at, ends_at, mode, city, status, is_featured, organizers(name, kyc_status), venues(name, address), categories(name), ticket_tiers(name, price_paise, quantity, sold)";

export function Events() {
  const queue = useLoad<EventRow[]>(() => db().from("events").select(EVENT_COLUMNS).eq("status", "in_review").order("starts_at").limit(100).returns<EventRow[]>());
  const live = useLoad<EventRow[]>(() =>
    db().from("events").select(EVENT_COLUMNS).eq("status", "published").gt("ends_at", new Date().toISOString()).order("starts_at").limit(100).returns<EventRow[]>());
  const { busy, message, run } = useAction(() => { queue.reload(); live.reload(); });
  const [ask, setAsk] = useState<Ask | null>(null);
  const [find, setFind] = useState("");
  const shown = (live.data ?? []).filter((e) => matches(find, e.title, e.organizers?.name, e.city, e.categories?.name));
  const sold = (e: EventRow) => e.ticket_tiers.reduce((n, t) => n + t.sold, 0);
  const seats = (e: EventRow) => e.ticket_tiers.reduce((n, t) => n + t.quantity, 0);

  const decide = (e: EventRow, approve: boolean) => setAsk({
    title: approve ? `Publish “${e.title}”?` : `Ask for changes to “${e.title}”?`,
    body: approve ? "It becomes visible to everyone and tickets go on sale." : "It goes back to the organizer as a draft, with your note.",
    action: approve ? "Publish" : "Send back",
    reason: approve ? "optional" : "required",
    suggestions: approve ? undefined : REVIEW_NOTES,
    confirm: (note) => run(() => db().rpc("review_event", { p_event: e.id, p_approve: approve, p_note: note || null }), approve ? "Event published." : "Sent back to the organizer."),
  });

  return (
    <>
      <Message value={message} />
      <Panel title="Waiting for review" state={queue} empty="Nothing waiting for review." count={queue.data ? [queue.data.length, queue.data.length] : undefined}>
        {queue.data?.map((e) => (
          <article key={e.id} className="notice">
            <h3>{e.title}</h3>
            <p className="muted">
              {when(e.starts_at)} to {when(e.ends_at)} · {words(e.mode)}{e.venues && ` · ${[e.venues.name, e.venues.address].filter(Boolean).join(", ")}`}
              {e.categories && ` · ${e.categories.name}`}<br />
              {e.organizers?.name} · KYC {words(e.organizers?.kyc_status ?? "unknown").toLowerCase()} · {until(e.starts_at)} · <CopyId id={e.id} />
            </p>
            {flags(e).length > 0 && <div className="flags"><strong>Check these</strong><ul>{flags(e).map((f) => <li key={f}>{f}</li>)}</ul></div>}
            {e.organizers?.kyc_status !== "verified" && e.ticket_tiers.some((t) => t.price_paise > 0) && (
              <p className="warning">This event sells paid tickets, but the organizer isn&apos;t verified. Payouts stay on hold until they are.</p>
            )}
            <details>
              <summary>Description, tickets and cover</summary>
              {e.cover_url && <img src={e.cover_url} alt={`Cover of ${e.title}`} loading="lazy" className="cover" />}
              {e.summary && <p><strong>{e.summary}</strong></p>}
              <p className="prose">{e.description ?? "No description."}</p>
              <ul>{e.ticket_tiers.map((t) => <li key={t.name}>{t.name}: {t.price_paise ? inr(t.price_paise) : "Free"}, {t.quantity.toLocaleString("en-IN")} available</li>)}</ul>
              {e.ticket_tiers.length === 0 && <p className="warning">No ticket types, so nobody could book this.</p>}
            </details>
            <div className="row">
              <button className="button" disabled={busy} onClick={() => decide(e, true)}>Publish</button>
              <button className="ghost" disabled={busy} onClick={() => decide(e, false)}>Request changes</button>
            </div>
          </article>
        ))}
      </Panel>
      <Panel title="Live events" state={live} empty="No live events." count={live.data ? [shown.length, live.data.length] : undefined} tools={<>
        <FilterBox label="Filter by event, organizer or city" value={find} set={setFind} />
        <Export name="live-events" head={["Event", "Organizer", "City", "Starts", "Sold", "Capacity", "ID"]} rows={() => shown.map((e) => [e.title, e.organizers?.name, e.city ?? e.mode, when(e.starts_at), sold(e), seats(e), e.id])} />
      </>}>
        <Table head={["Event", "Organizer", "Starts", "Sold", ""]}>
          {shown.map((e) => (
            <tr key={e.id}>
              <td>{e.title}{e.is_featured && <span className="pill">Featured</span>}<div className="muted">{e.city ?? words(e.mode)}</div></td>
              <td>{e.organizers?.name}</td>
              <td>{when(e.starts_at)}</td>
              <td className="num">{sold(e)} of {seats(e)}{seats(e) > 0 && <div><progress max={seats(e)} value={sold(e)} aria-label={`Tickets sold for ${e.title}`} /></div>}</td>
              <td>
                <button className="ghost" disabled={busy} aria-label={`${e.is_featured ? "Stop featuring" : "Feature"} ${e.title}`}
                  onClick={() => run(() => db().rpc("feature_event", { p_event: e.id, p_featured: !e.is_featured }), e.is_featured ? "No longer featured." : "Featured on the app's home screen.")}>
                  {e.is_featured ? "Stop featuring" : "Feature"}
                </button>
              </td>
            </tr>
          ))}
        </Table>
      </Panel>
      <AskDialog ask={ask} close={() => setAsk(null)} />
    </>
  );
}

// ---------------------------------------------------------------- Reports

type ReportRow = { id: string; target_type: string; target_id: string; reason: string; details: string | null; severity: number; created_at: string; snapshot: string | null };

export function Reports() {
  const state = useLoad<ReportRow[]>(() =>
    db().from("reports").select("id, target_type, target_id, reason, details, severity, created_at, snapshot").eq("status", "open")
      .order("severity").order("created_at").limit(100).returns<ReportRow[]>());
  const { busy, message, run } = useAction(state.reload);
  const [ask, setAsk] = useState<Ask | null>(null);
  const [type, setType] = useState("");
  const [level, setLevel] = useState("");
  const shown = (state.data ?? []).filter((r) => (!type || r.target_type === type) && (!level || String(r.severity) === level));
  // The same thing reported by several people is one problem.
  const times = (r: ReportRow) => (state.data ?? []).filter((o) => o.target_id === r.target_id).length;

  const resolve = (r: ReportRow, p_actioned: boolean, p_action: string) => db().rpc("resolve_report", { p_report: r.id, p_actioned, p_action });
  const canHide = (r: ReportRow) => ["post", "review", "message", "question", "comment"].includes(r.target_type);

  return (
    <>
      <Message value={message} />
      <Panel title="Open reports" state={state} empty="No open reports." count={state.data ? [shown.length, state.data.length] : undefined} tools={<>
        <Choice label="Priority" value={level} set={setLevel} options={[["", "Any priority"], ["1", "Safety"], ["2", "Normal"], ["3", "Low"]]} />
        <Choice label="What was reported" value={type} set={setType} options={choices("Everything", (state.data ?? []).map((r) => r.target_type))} />
      </>}>
        <Table head={["Priority", "What was reported", "Reason", "Reported", ""]}>
          {shown.map((r) => (
            <tr key={r.id}>
              <td>{r.severity === 1 ? <strong className="error">Safety</strong> : r.severity === 2 ? "Normal" : "Low"}</td>
              <td>{words(r.target_type)}<blockquote>{r.snapshot ?? "The original text wasn't saved."}</blockquote><CopyId id={r.target_id} />{times(r) > 1 && <span className="pill">Reported {times(r)} times</span>}</td>
              <td>{words(r.reason)}{r.details && <div className="muted">{r.details}</div>}</td>
              <td>{when(r.created_at)}<div className="muted">Waiting {waited(r.created_at)}</div></td>
              <td>
                <div className="row">
                  {canHide(r) && (
                    <button className="button" disabled={busy} onClick={() => setAsk({
                      title: `Hide this ${r.target_type}?`, body: "Nobody will see it any more, and the report is closed.", action: "Hide it", danger: true,
                      confirm: () => run(async () => {
                        const hidden = await db().rpc("hide_content", { p_type: r.target_type, p_id: r.target_id });
                        return hidden.error ? hidden : resolve(r, true, `Hid the ${r.target_type}`);
                      }, "Hidden, and the report is closed."),
                    })}>Hide it</button>
                  )}
                  <button className="ghost" disabled={busy} onClick={() => setAsk({
                    title: "Close as handled?", body: "Write down what you did, for the record.", action: "Close report", reason: "required",
                    confirm: (note) => run(() => resolve(r, true, note), "Report closed."),
                  })}>Handled another way</button>
                  <button className="ghost" disabled={busy} onClick={() => setAsk({
                    title: "Dismiss this report?", body: "Nothing changes for the person who was reported.", action: "Dismiss", reason: "optional",
                    confirm: (note) => run(() => resolve(r, false, note || "dismissed"), "Report dismissed."),
                  })}>Dismiss</button>
                </div>
              </td>
            </tr>
          ))}
        </Table>
      </Panel>
      <AskDialog ask={ask} close={() => setAsk(null)} />
    </>
  );
}

// ---------------------------------------------------------------- Organizers

type OrganizerRow = {
  id: string; name: string; kind: string; kyc_status: string; kyc_note: string | null; pan_last4: string | null; gstin: string | null;
  has_payout_account: boolean; commission_bps: number | null; events_count: number; created_at: string;
};

export function Organizers({ role }: TabProps) {
  const state = useLoad<OrganizerRow[]>(() => db().rpc("admin_organizers"));
  const { busy, message, run } = useAction(state.reload);
  const [ask, setAsk] = useState<Ask | null>(null);
  const [find, setFind] = useState("");
  const [status, setStatus] = useState("");
  const shown = (state.data ?? []).filter((o) => (!status || o.kyc_status === status) && matches(find, o.name, o.kind, o.gstin));
  const canDecide = role === "super_admin" || role === "finance";
  const review = (o: OrganizerRow, status: "verified" | "rejected") => setAsk({
    title: status === "verified" ? `Verify ${o.name}?` : `Reject ${o.name}?`,
    body: status === "verified" ? "Only verify after you have checked their PAN and bank details. Payouts can then be released." : "The owner is told, with your reason. Payouts stay on hold.",
    action: status === "verified" ? "Verify" : "Reject", reason: status === "verified" ? "optional" : "required", danger: status === "rejected", suggestions: status === "rejected" ? KYC_NOTES : undefined,
    confirm: (note) => run(() => db().rpc("review_organizer", { p_organizer: o.id, p_status: status, p_note: note || null }), status === "verified" ? `${o.name} is verified.` : `${o.name} was rejected.`),
  });
  return (
    <>
      <Message value={message} />
      <Panel title="Organizers" state={state} empty="No organizers yet." count={state.data ? [shown.length, state.data.length] : undefined} tools={<>
        <FilterBox label="Filter by name or GSTIN" value={find} set={setFind} />
        <Choice label="Identity check" value={status} set={setStatus} options={choices("Any status", (state.data ?? []).map((o) => o.kyc_status))} />
        <Export name="organizers" head={["Organizer", "Kind", "Identity check", "Payout account", "Events", "Since"]} rows={() => shown.map((o) => [o.name, o.kind, o.kyc_status, o.has_payout_account ? "Linked" : "Not linked", o.events_count, when(o.created_at)])} />
      </>}>
        {canDecide && (
          <details><summary>Before you verify someone</summary><ul>
            <li>The PAN matches the legal name, and the name on the bank account.</li><li>If they gave a GSTIN, it is active and has the same PAN.</li>
            <li>The page name doesn&apos;t copy a known brand or venue.</li><li>Their events look like events, with real dates and places.</li>
          </ul></details>
        )}
        <Table head={["Organizer", "Identity check", "PAN and GSTIN", "Payout account", "Events", ""]}>
          {shown.map((o) => (
            <tr key={o.id}>
              <td>{o.name}<div className="muted">{words(o.kind)}, since {when(o.created_at)}</div></td>
              <td>{words(o.kyc_status)}{o.kyc_note && <div className="muted">{o.kyc_note}</div>}</td>
              <td>{o.pan_last4 ? `PAN ending ${o.pan_last4}` : "No PAN"}<div className="muted">{o.gstin ?? "No GSTIN"}</div></td>
              <td>{o.has_payout_account ? "Linked" : "Not linked"}</td>
              <td>{o.events_count}</td>
              <td>
                {canDecide && (
                  <div className="row">
                    {o.kyc_status !== "verified" && <button className="button" disabled={busy} onClick={() => review(o, "verified")}>Verify</button>}
                    {o.kyc_status !== "rejected" && <button className="ghost" disabled={busy} onClick={() => review(o, "rejected")}>Reject</button>}
                  </div>
                )}
              </td>
            </tr>
          ))}
        </Table>
      </Panel>
      <AskDialog ask={ask} close={() => setAsk(null)} />
    </>
  );
}

// ---------------------------------------------------------------- People

type PersonRow = { id: string; full_name: string; username: string; city: string | null; status: string; created_at: string };

export function People() {
  const [text, setText] = useState("");
  const [search, setSearch] = useState("");
  const [status, setStatus] = useState("");
  const state = useLoad<PersonRow[]>(() => {
    let q = db().from("profiles").select("id, full_name, username, city, status, created_at").neq("status", "deleted");
    if (status) q = q.eq("status", status);
    // Only letters, numbers, spaces, _ and - reach the filter, so typed text can't change the query.
    const safe = search.replace(/[^\p{L}\p{N}\p{M} _-]/gu, "").trim().replaceAll("_", "\\_");
    if (safe) q = q.or(`full_name.ilike.%${safe}%,username.ilike.%${safe}%`);
    return q.order("created_at", { ascending: false }).limit(50).returns<PersonRow[]>();
  }, [search, status]);
  const { busy, message, run } = useAction(state.reload);
  const [ask, setAsk] = useState<Ask | null>(null);
  const [person, setPerson] = useState<PersonRow | null>(null);

  const change = (p: PersonRow, status: "active" | "suspended" | "banned") => setAsk({
    title: `${{ active: "Restore", suspended: "Suspend", banned: "Ban" }[status]} ${p.full_name}?`,
    body: status === "active" ? "They can use BIGSHOR again." : "Other people no longer see their profile. Tickets they already bought stay valid.",
    action: { active: "Restore", suspended: "Suspend", banned: "Ban" }[status], reason: "required", danger: status !== "active", suggestions: ACCOUNT_REASONS,
    confirm: (reason) => run(() => db().rpc("set_account_status", { p_profile: p.id, p_status: status, p_reason: reason }), `${p.full_name} is now ${status}.`),
  });

  return (
    <>
      <form className="row" role="search" onSubmit={(e) => { e.preventDefault(); setSearch(text); }}>
        <input type="search" aria-label="Search people by name or username" placeholder="Name or username" value={text} onChange={(e) => setText(e.target.value)} style={{ flex: "1 1 220px", width: "auto" }} />
        <Choice label="Account status" value={status} set={setStatus} options={[["", "Any status"], ["active", "Active"], ["suspended", "Suspended"], ["banned", "Banned"]]} />
        <button className="button">Search</button>
        {search && <button type="button" className="ghost" onClick={() => { setText(""); setSearch(""); }}>Clear</button>}
      </form>
      <Message value={message} />
      {person && <PersonFacts key={person.id} id={person.id} name={person.full_name} close={() => setPerson(null)} />}
      <Panel title={search ? `People matching “${search}”` : "Newest people"} state={state} empty="Nobody matches.">
        <Table head={["Person", "City", "Joined", "Status", ""]}>
          {state.data?.map((p) => (
            <tr key={p.id}>
              <td>{p.full_name}<div className="muted">@{p.username} · <CopyId id={p.id} /></div></td>
              <td>{p.city}</td>
              <td>{when(p.created_at)}</td>
              <td>{p.status === "active" ? "Active" : <strong className="error">{words(p.status)}</strong>}</td>
              <td>
                <div className="row">
                  <button className="ghost" aria-label={`Details for ${p.full_name}`} onClick={() => setPerson(p)}>Details</button>
                  {p.status !== "active" && <button className="ghost" disabled={busy} onClick={() => change(p, "active")}>Restore</button>}
                  {p.status === "active" && <button className="ghost" disabled={busy} onClick={() => change(p, "suspended")}>Suspend</button>}
                  {p.status !== "banned" && <button className="ghost" disabled={busy} onClick={() => change(p, "banned")}>Ban</button>}
                </div>
              </td>
            </tr>
          ))}
        </Table>
      </Panel>
      <AskDialog ask={ask} close={() => setAsk(null)} />
    </>
  );
}

// ---------------------------------------------------------------- Payouts and refunds

type PayoutRow = {
  id: string; status: string; gross_paise: number; commission_paise: number; refunds_paise: number; tds_paise: number; net_paise: number;
  release_after: string; organizers: { name: string; kyc_status: string } | null; events: { title: string } | null;
};
type RefundRow = { id: string; status: string; amount_paise: number; reason: string; created_at: string; orders: { events: { title: string } | null } | null };

export function Money() {
  const payouts = useLoad<PayoutRow[]>(() =>
    db().from("payouts").select("id, status, gross_paise, commission_paise, refunds_paise, tds_paise, net_paise, release_after, organizers(name, kyc_status), events(title)")
      .order("created_at", { ascending: false }).limit(100).returns<PayoutRow[]>());
  const refunds = useLoad<RefundRow[]>(() =>
    db().from("refunds").select("id, status, amount_paise, reason, created_at, orders(events(title))").neq("status", "processed")
      .order("created_at").limit(100).returns<RefundRow[]>());
  const [status, setStatus] = useState("");
  const [find, setFind] = useState("");
  const shown = (payouts.data ?? []).filter((p) => (!status || p.status === status) && matches(find, p.organizers?.name, p.events?.title));
  const sum = (key: "gross_paise" | "commission_paise" | "refunds_paise" | "tds_paise" | "net_paise") => shown.reduce((n, p) => n + p[key], 0);
  return (
    <>
      <Panel title="Refunds not finished" state={refunds} empty="Every refund has gone through." count={refunds.data ? [refunds.data.length, refunds.data.length] : undefined} tools={
        <Export name="open-refunds" head={["Event", "Amount (INR)", "Status", "Reason", "Asked", "ID"]} rows={() => (refunds.data ?? []).map((r) => [r.orders?.events?.title, rupees(r.amount_paise), r.status, r.reason, when(r.created_at), r.id])} />
      }>
        <Table head={["Event", "Amount", "Status", "Reason", "Asked"]}>
          {refunds.data?.map((r) => (
            <tr key={r.id}>
              <td>{r.orders?.events?.title}</td><td className="num">{inr(r.amount_paise)}</td>
              <td className={r.status === "failed" ? "error" : undefined}>{words(r.status)}</td><td>{words(r.reason)}</td><td>{when(r.created_at)}<div className="muted">Waiting {waited(r.created_at)}</div></td>
            </tr>
          ))}
        </Table>
      </Panel>
      <Panel title="Payouts" state={payouts} empty="No payouts yet. They are created after events end and the hold period passes." count={payouts.data ? [shown.length, payouts.data.length] : undefined} tools={<>
        <FilterBox label="Filter by organizer or event" value={find} set={setFind} />
        <Choice label="Payout status" value={status} set={setStatus} options={choices("Any status", (payouts.data ?? []).map((p) => p.status))} />
        <Export name="payouts" head={["Organizer", "Event", "Sales (INR)", "Commission (INR)", "Refunds (INR)", "TDS (INR)", "To pay (INR)", "Status", "ID"]}
          rows={() => shown.map((p) => [p.organizers?.name, p.events?.title, ...[p.gross_paise, p.commission_paise, p.refunds_paise, p.tds_paise, p.net_paise].map(rupees), p.status, p.id])} />
      </>}>
        <Table head={["Organizer and event", "Sales", "Commission", "Refunds", "TDS", "To pay", "Status"]}>
          {shown.map((p) => (
            <tr key={p.id}>
              <td>{p.organizers?.name}<div className="muted">{p.events?.title}</div></td>
              <td className="num">{inr(p.gross_paise)}</td><td className="num">{inr(p.commission_paise)}</td><td className="num">{inr(p.refunds_paise)}</td>
              <td className="num">{inr(p.tds_paise)}</td><td className="num"><strong>{inr(p.net_paise)}</strong></td>
              <td>{words(p.status)}<div className="muted">{p.status === "scheduled" ? `After ${when(p.release_after)}` : p.status === "on_hold" && p.organizers?.kyc_status !== "verified" ? "Organizer not verified" : null}</div></td>
            </tr>
          ))}
          {shown.length > 1 && (
            <tr className="total">
              <td>Total of {shown.length} listed</td><td className="num">{inr(sum("gross_paise"))}</td><td className="num">{inr(sum("commission_paise"))}</td><td className="num">{inr(sum("refunds_paise"))}</td>
              <td className="num">{inr(sum("tds_paise"))}</td><td className="num">{inr(sum("net_paise"))}</td><td />
            </tr>
          )}
        </Table>
      </Panel>
    </>
  );
}

// ---------------------------------------------------------------- Activity

type LogRow = { id: number; action: string; target_type: string | null; target_id: string | null; after: Record<string, unknown> | null; created_at: string; profiles: { full_name: string } | null };

export function Activity() {
  const [limit, setLimit] = useState(100);
  const [find, setFind] = useState("");
  const [action, setAction] = useState("");
  const state = useLoad<LogRow[]>(() =>
    db().from("audit_logs").select("id, action, target_type, target_id, after, created_at, profiles(full_name)").order("created_at", { ascending: false }).limit(limit).returns<LogRow[]>(), [limit]);
  const shown = (state.data ?? []).filter((l) => (!action || l.action === action) && matches(find, l.profiles?.full_name ?? "Automatic", l.target_id, typeof l.after?.reason === "string" ? l.after.reason : null));
  return (
    <Panel title="Activity log" state={state} empty="No admin activity yet." count={state.data ? [shown.length, state.data.length] : undefined} tools={<>
      <FilterBox label="Filter by person, reason or ID" value={find} set={setFind} />
      <Choice label="Kind of change" value={action} set={setAction} options={choices("Every change", (state.data ?? []).map((l) => l.action))} />
      <Export name="activity" head={["When", "Who", "What", "Item", "ID", "Reason"]} rows={() => shown.map((l) => [when(l.created_at), l.profiles?.full_name ?? "Automatic", l.action, l.target_type, l.target_id, typeof l.after?.reason === "string" ? l.after.reason : null])} />
      {(state.data?.length ?? 0) >= limit && limit < 1000 && <button className="ghost" onClick={() => setLimit(limit + 200)}>Load older</button>}
    </>}>
      <Table head={["When", "Who", "What", "Item"]}>
        {shown.map((l) => (
          <tr key={l.id}>
            <td>{when(l.created_at)}</td>
            <td>{l.profiles?.full_name ?? "Automatic"}</td>
            <td>{words(l.action)}{[l.after?.status ?? l.after?.kyc_status].map((s) => typeof s === "string" && `: ${words(s).toLowerCase()}`)}{typeof l.after?.reason === "string" && <div className="muted">{l.after.reason}</div>}</td>
            <td>{words(l.target_type ?? "")}{l.target_id && <div><CopyId id={l.target_id} /></div>}</td>
          </tr>
        ))}
      </Table>
    </Panel>
  );
}
