"use client";
import { useCallback, useEffect, useState } from "react";
import type { Session } from "@supabase/supabase-js";
import { errorText, inr, supabase, when } from "@/lib/supabase";

type Tab = "review" | "reports" | "payouts";

export default function AdminHome() {
  const [session, setSession] = useState<Session | null>(null);
  const [isAdmin, setIsAdmin] = useState<boolean | null>(null);
  const [tab, setTab] = useState<Tab>("review");

  useEffect(() => {
    if (!supabase) return;
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    const { data } = supabase.auth.onAuthStateChange((_e, s) => setSession(s));
    return () => data.subscription.unsubscribe();
  }, []);

  useEffect(() => {
    if (!supabase || !session) return setIsAdmin(null);
    supabase.rpc("is_admin").then(({ data }) => setIsAdmin(data === true));
  }, [session]);

  if (!supabase) return <main><p className="notice">Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY.</p></main>;
  if (!session) return <SignIn />;
  if (isAdmin === false) {
    return (
      <main>
        <p className="notice">This account doesn&apos;t have admin access.</p>
        <button className="ghost" onClick={() => supabase!.auth.signOut()}>Sign out</button>
      </main>
    );
  }

  return (
    <main>
      <div className="row" style={{ justifyContent: "space-between", alignItems: "center" }}>
        <h1>BIGSHOR Admin</h1>
        <button className="ghost" onClick={() => supabase!.auth.signOut()}>Sign out</button>
      </div>
      <nav className="tabs" role="tablist">
        {(["review", "reports", "payouts"] as Tab[]).map((t) => (
          <button key={t} role="tab" aria-selected={tab === t} onClick={() => setTab(t)}>
            {{ review: "Event review", reports: "Reports", payouts: "Payouts" }[t]}
          </button>
        ))}
      </nav>
      {tab === "review" && <ReviewQueue />}
      {tab === "reports" && <Reports />}
      {tab === "payouts" && <Payouts />}
    </main>
  );
}

function SignIn() {
  const [email, setEmail] = useState("");
  const [sent, setSent] = useState(false);
  const [error, setError] = useState<string | null>(null);
  return (
    <main style={{ maxWidth: 420 }}>
      <h1>BIGSHOR Admin</h1>
      {sent ? (
        <p>Check {email} for a sign-in link.</p>
      ) : (
        <form
          onSubmit={async (ev) => {
            ev.preventDefault();
            const { error } = await supabase!.auth.signInWithOtp({ email, options: { shouldCreateUser: false } });
            if (error) setError(errorText(error));
            else setSent(true);
          }}
        >
          <label htmlFor="email">Work email</label>
          <input id="email" type="email" required value={email} onChange={(e) => setEmail(e.target.value)} />
          <p><button className="button" type="submit">Send sign-in link</button></p>
          {error && <p className="error">{error}</p>}
        </form>
      )}
    </main>
  );
}

function useRows<T>(load: () => PromiseLike<{ data: T[] | null; error: unknown }>) {
  const [rows, setRows] = useState<T[] | null>(null);
  const [error, setError] = useState<string | null>(null);
  const reload = useCallback(() => {
    load().then(({ data, error }) => {
      if (error) setError(errorText(error));
      else setRows(data ?? []);
    });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);
  useEffect(reload, [reload]);
  return { rows, error, setError, reload };
}

type ReviewRow = { id: string; title: string; starts_at: string; mode: string; organizers: { name: string; kyc_status: string } | null };

function ReviewQueue() {
  const { rows, error, setError, reload } = useRows<ReviewRow>(() =>
    supabase!.from("events").select("id, title, starts_at, mode, organizers(name, kyc_status)").eq("status", "in_review").order("starts_at").returns<ReviewRow[]>(),
  );
  const [notes, setNotes] = useState<Record<string, string>>({});

  async function decide(id: string, approve: boolean) {
    const { error } = await supabase!.rpc("review_event", { p_event: id, p_approve: approve, p_note: notes[id] || null });
    if (error) setError(errorText(error));
    else reload();
  }

  if (!rows) return <p className="muted">Loading…</p>;
  return (
    <>
      {error && <p className="error">{error}</p>}
      {rows.length === 0 ? (
        <p className="muted">Nothing waiting for review.</p>
      ) : (
        <table>
          <thead><tr><th>Event</th><th>Organizer</th><th>Starts</th><th>Note to organizer</th><th /></tr></thead>
          <tbody>
            {rows.map((e) => (
              <tr key={e.id}>
                <td>{e.title}<div className="muted">{e.mode}</div></td>
                <td>{e.organizers?.name}<div className="muted">KYC: {e.organizers?.kyc_status}</div></td>
                <td>{when(e.starts_at)}</td>
                <td><input aria-label={`Note for ${e.title}`} value={notes[e.id] ?? ""} onChange={(ev) => setNotes({ ...notes, [e.id]: ev.target.value })} /></td>
                <td className="row">
                  <button className="button" onClick={() => decide(e.id, true)}>Approve</button>
                  <button className="ghost" onClick={() => decide(e.id, false)}>Request changes</button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}

type ReportRow = { id: string; target_type: string; target_id: string; reason: string; details: string | null; severity: number; created_at: string };

function Reports() {
  const { rows, error, setError, reload } = useRows<ReportRow>(() =>
    supabase!.from("reports").select("id, target_type, target_id, reason, details, severity, created_at").eq("status", "open")
      .order("severity").order("created_at").returns<ReportRow[]>(),
  );

  async function resolve(id: string, actioned: boolean) {
    const action = actioned ? window.prompt("What action did you take?") : "dismissed";
    if (!action) return;
    const { error } = await supabase!.rpc("resolve_report", { p_report: id, p_actioned: actioned, p_action: action });
    if (error) setError(errorText(error));
    else reload();
  }

  if (!rows) return <p className="muted">Loading…</p>;
  return (
    <>
      {error && <p className="error">{error}</p>}
      {rows.length === 0 ? (
        <p className="muted">No open reports.</p>
      ) : (
        <table>
          <thead><tr><th>Priority</th><th>What</th><th>Reason</th><th>Reported</th><th /></tr></thead>
          <tbody>
            {rows.map((r) => (
              <tr key={r.id}>
                <td>{r.severity === 1 ? "Safety" : r.severity === 2 ? "Normal" : "Low"}</td>
                <td>{r.target_type}<div className="muted">{r.target_id}</div></td>
                <td>{r.reason}{r.details && <div className="muted">{r.details}</div>}</td>
                <td>{when(r.created_at)}</td>
                <td className="row">
                  <button className="button" onClick={() => resolve(r.id, true)}>Action taken</button>
                  <button className="ghost" onClick={() => resolve(r.id, false)}>Dismiss</button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      )}
    </>
  );
}

type PayoutRow = { id: string; status: string; net_paise: number; created_at: string; organizers: { name: string } | null };

function Payouts() {
  const { rows, error } = useRows<PayoutRow>(() =>
    supabase!.from("payouts").select("id, status, net_paise, created_at, organizers(name)").order("created_at", { ascending: false }).limit(100).returns<PayoutRow[]>(),
  );
  if (error) return <p className="error">{error}</p>;
  if (!rows) return <p className="muted">Loading…</p>;
  if (rows.length === 0) return <p className="muted">No payouts yet. They are created after events end and the hold period passes.</p>;
  return (
    <table>
      <thead><tr><th>Organizer</th><th>Amount</th><th>Status</th><th>Created</th></tr></thead>
      <tbody>
        {rows.map((p) => (
          <tr key={p.id}><td>{p.organizers?.name}</td><td>{inr(p.net_paise)}</td><td>{p.status}</td><td>{when(p.created_at)}</td></tr>
        ))}
      </tbody>
    </table>
  );
}
