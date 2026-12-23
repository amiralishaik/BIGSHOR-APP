"use client";
import { useEffect, useState } from "react";
import type { Session } from "@supabase/supabase-js";
import { errorText, supabase } from "@/lib/supabase";
import { Activity, Events, Money, Organizers, Overview, People, Reports } from "./tabs";

export type Role = "super_admin" | "moderator" | "finance" | "support";

// Which roles the database lets into each tab. The database is what enforces it; this only hides dead ends.
const tabs: { id: string; label: string; roles: Role[]; view: (p: { role: Role }) => React.ReactNode }[] = [
  { id: "overview", label: "Overview", roles: ["super_admin", "moderator", "finance", "support"], view: Overview },
  { id: "events", label: "Events", roles: ["super_admin", "moderator"], view: Events },
  { id: "reports", label: "Reports", roles: ["super_admin", "moderator"], view: Reports },
  { id: "organizers", label: "Organizers", roles: ["super_admin", "moderator", "finance"], view: Organizers },
  { id: "people", label: "People", roles: ["super_admin", "moderator"], view: People },
  { id: "money", label: "Payouts and refunds", roles: ["super_admin", "finance"], view: Money },
  { id: "activity", label: "Activity log", roles: ["super_admin"], view: Activity },
];

type Access = { state: "checking" } | { state: "none" } | { state: "error"; text: string } | { state: "ok"; role: Role };

export default function AdminHome() {
  const [session, setSession] = useState<Session | null | undefined>(undefined);
  const [access, setAccess] = useState<Access>({ state: "checking" });
  const [attempt, setAttempt] = useState(0);
  const [tab, setTab] = useState("overview");
  const userId = session?.user.id;

  useEffect(() => {
    if (!supabase) return;
    supabase.auth.getSession().then(({ data }) => setSession(data.session));
    const { data } = supabase.auth.onAuthStateChange((_e, s) => setSession(s));
    return () => data.subscription.unsubscribe();
  }, []);

  useEffect(() => {
    if (!supabase || !userId) return;
    let current = true;
    setAccess({ state: "checking" });
    supabase.from("admin_users").select("role").eq("profile_id", userId).maybeSingle<{ role: Role }>().then(({ data, error }) => {
      if (!current) return;
      setAccess(error ? { state: "error", text: errorText(error) } : data ? { state: "ok", role: data.role } : { state: "none" });
    });
    return () => { current = false; };
  }, [userId, attempt]);

  if (!supabase) return <main><p className="notice">Set NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY.</p></main>;
  if (session === undefined) return <main><p className="muted" role="status">Loading…</p></main>;
  if (!session) return <SignIn />;
  if (access.state !== "ok") {
    return (
      <main>
        <h1>BIGSHOR Admin</h1>
        {access.state === "checking" && <p className="muted" role="status">Checking your access…</p>}
        {access.state === "none" && <p className="notice">{session.user.email} doesn&apos;t have admin access.</p>}
        {access.state === "error" && <p className="error" role="alert">{access.text} <button className="ghost" onClick={() => setAttempt(attempt + 1)}>Try again</button></p>}
        <button className="ghost" onClick={() => supabase!.auth.signOut()}>Sign out</button>
      </main>
    );
  }

  const mine = tabs.filter((t) => t.roles.includes(access.role));
  const View = (mine.find((t) => t.id === tab) ?? mine[0]).view;
  return (
    <main>
      <div className="row between">
        <h1>BIGSHOR Admin</h1>
        <div className="row"><span className="muted">{session.user.email}</span><button className="ghost" onClick={() => supabase!.auth.signOut()}>Sign out</button></div>
      </div>
      <nav className="tabs" aria-label="Sections">
        {mine.map((t) => <button key={t.id} aria-current={tab === t.id ? "page" : undefined} onClick={() => setTab(t.id)}>{t.label}</button>)}
      </nav>
      <View role={access.role} />
    </main>
  );
}

function SignIn() {
  const [email, setEmail] = useState("");
  const [state, setState] = useState<"idle" | "busy" | "sent">("idle");
  const [error, setError] = useState<string | null>(null);
  return (
    <main style={{ maxWidth: 420 }}>
      <h1>BIGSHOR Admin</h1>
      {state === "sent" ? (
        <>
          <p role="status">If {email} has an admin account, a sign-in link is on its way.</p>
          <button className="ghost" onClick={() => setState("idle")}>Use another email</button>
        </>
      ) : (
        <form
          onSubmit={async (ev) => {
            ev.preventDefault();
            setState("busy");
            setError(null);
            const { error } = await supabase!.auth.signInWithOtp({ email: email.trim(), options: { shouldCreateUser: false, emailRedirectTo: window.location.origin } });
            // Never say whether an address has an account.
            if (error && error.code !== "otp_disabled" && error.code !== "user_not_found") {
              setError(errorText(error));
              setState("idle");
            } else setState("sent");
          }}
        >
          <label htmlFor="email">Work email</label>
          <input id="email" type="email" autoComplete="email" required value={email} onChange={(e) => setEmail(e.target.value)} />
          <p><button className="button" disabled={state === "busy"}>{state === "busy" ? "Sending…" : "Send sign-in link"}</button></p>
          {error && <p className="error" role="alert">{error}</p>}
        </form>
      )}
    </main>
  );
}
