"use client";
import { useEffect, useState } from "react";
import type { Session } from "@supabase/supabase-js";
import { errorText, supabase } from "@/lib/supabase";
import { Banner, Support } from "./more";
import { Activity, Events, Money, Organizers, Overview, People, Reports, type TabProps } from "./tabs";

export type Role = "super_admin" | "moderator" | "finance" | "support";

// Which roles the database lets into each tab. The database is what enforces it; this only hides dead ends.
const tabs: { id: string; label: string; roles: Role[]; view: (p: TabProps) => React.ReactNode }[] = [
  { id: "overview", label: "Overview", roles: ["super_admin", "moderator", "finance", "support"], view: Overview },
  { id: "events", label: "Events", roles: ["super_admin", "moderator"], view: Events },
  { id: "reports", label: "Reports", roles: ["super_admin", "moderator"], view: Reports },
  { id: "organizers", label: "Organizers", roles: ["super_admin", "moderator", "finance"], view: Organizers },
  { id: "people", label: "People", roles: ["super_admin", "moderator"], view: People },
  { id: "money", label: "Payouts and refunds", roles: ["super_admin", "finance"], view: Money },
  { id: "support", label: "Help requests", roles: ["super_admin", "support", "moderator", "finance"], view: Support },
  { id: "home", label: "App home", roles: ["super_admin"], view: Banner },
  { id: "activity", label: "Activity log", roles: ["super_admin"], view: Activity },
];

const ROLE_NAMES: Record<Role, string> = { super_admin: "Super admin", moderator: "Moderator", finance: "Finance", support: "Support" };
const IDLE_MINUTES = 30;

/** The open section is kept in the address, so refresh, Back and shared links work. */
function useTab(): [string, (id: string) => void] {
  const [tab, setTab] = useState("overview");
  useEffect(() => {
    const read = () => setTab(tabs.some((t) => t.id === location.hash.slice(1)) ? location.hash.slice(1) : "overview");
    read();
    window.addEventListener("hashchange", read);
    return () => window.removeEventListener("hashchange", read);
  }, []);
  useEffect(() => { document.title = `${tabs.find((t) => t.id === tab)?.label ?? "Overview"} · BIGSHOR Admin`; }, [tab]);
  // A sign-in link comes back with its token after the #, so the address only changes when someone picks a section.
  return [tab, (id) => { location.hash = id; }];
}

/** An admin screen left open on a shared computer signs itself out. */
function useSignOutWhenIdle(signedIn: boolean) {
  useEffect(() => {
    if (!signedIn) return;
    let last = Date.now();
    const active = () => { last = Date.now(); };
    const events = ["pointerdown", "keydown", "scroll"] as const;
    events.forEach((e) => window.addEventListener(e, active, { passive: true, capture: true }));
    const timer = setInterval(() => { if (Date.now() - last > IDLE_MINUTES * 60_000) void supabase?.auth.signOut({ scope: "local" }); }, 30_000);
    return () => {
      clearInterval(timer);
      events.forEach((e) => window.removeEventListener(e, active, { capture: true }));
    };
  }, [signedIn]);
}

type Access = { state: "checking" } | { state: "none" } | { state: "error"; text: string } | { state: "ok"; role: Role };

export default function AdminHome() {
  const [session, setSession] = useState<Session | null | undefined>(undefined);
  const [access, setAccess] = useState<Access>({ state: "checking" });
  const [attempt, setAttempt] = useState(0);
  const [tab, setTab] = useTab();
  useSignOutWhenIdle(!!session);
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
  const current = mine.find((t) => t.id === tab) ?? mine[0];
  const View = current.view;
  return (
    <main>
      <a href="#section" className="skip" onClick={(e) => { e.preventDefault(); document.getElementById("section")?.focus(); }}>Skip to the section</a>
      <div className="row between">
        <h1>BIGSHOR Admin</h1>
        <div className="row"><span className="muted">{session.user.email} · {ROLE_NAMES[access.role]}</span><button className="ghost" onClick={() => supabase!.auth.signOut()}>Sign out</button></div>
      </div>
      <nav className="tabs" aria-label="Sections">
        {mine.map((t) => <button key={t.id} aria-current={current.id === t.id ? "page" : undefined} onClick={() => setTab(t.id)}>{t.label}</button>)}
      </nav>
      <div id="section" tabIndex={-1}><View key={current.id} role={access.role} open={setTab} can={(id) => mine.some((t) => t.id === id)} /></div>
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
