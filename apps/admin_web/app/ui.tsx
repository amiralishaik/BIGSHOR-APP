"use client";
import { useCallback, useEffect, useRef, useState, type ReactNode } from "react";
import { errorText } from "@/lib/supabase";
import { csv } from "@/lib/tools";

type Result<T> = PromiseLike<{ data: T | null; error: unknown }>;

/** Loads data for one tab. `load` may change (a new search); an older, slower answer never replaces a newer one. */
export function useLoad<T>(load: () => Result<T>, deps: unknown[] = []) {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [at, setAt] = useState<Date | null>(null);
  const latest = useRef(0);
  const reload = useCallback(async () => {
    const mine = ++latest.current;
    setLoading(true);
    let result: { data: T | null; error: unknown };
    try {
      result = await load();
    } catch (e) {
      result = { data: null, error: e };
    }
    if (mine !== latest.current) return;
    setLoading(false);
    setError(result.error ? errorText(result.error) : null);
    if (!result.error) {
      setData(result.data);
      setAt(new Date());
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps);
  useEffect(() => {
    void reload();
    return () => { latest.current++; };
  }, [reload]);
  return { data, error, loading, reload, at };
}

/** Runs one change at a time: buttons are off while it runs, and the outcome is announced. */
export function useAction(done: () => unknown) {
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<{ ok: boolean; text: string } | null>(null);
  async function run(change: () => PromiseLike<{ error: unknown }>, success: string): Promise<boolean> {
    setBusy(true);
    setMessage(null);
    let error: unknown;
    try {
      ({ error } = await change());
    } catch (e) {
      error = e;
    }
    setBusy(false);
    setMessage(error ? { ok: false, text: errorText(error) } : { ok: true, text: success });
    if (!error) void done();
    return !error;
  }
  return { busy, message, run };
}

export function Message({ value }: { value: { ok: boolean; text: string } | null }) {
  return <p role="status" className={value ? (value.ok ? "success" : "error") : "sr-only"}>{value?.text}</p>;
}

export function Panel({ title, state, empty, count, tools, children }: {
  title: string;
  state: { data: unknown; error: string | null; loading: boolean; reload: () => void; at?: Date | null };
  empty?: string;
  /** How many rows are listed, and how many exist before filtering. */
  count?: [shown: number, all: number];
  /** Filters and export buttons. Stay visible when nothing matches. */
  tools?: ReactNode;
  children?: ReactNode;
}) {
  const isEmpty = Array.isArray(state.data) && state.data.length === 0;
  return (
    <section aria-busy={state.loading}>
      <div className="row between">
        <h2>{title}{count && <span className="muted"> · {count[0] === count[1] ? count[1] : `${count[0]} of ${count[1]}`}</span>}</h2>
        <div className="row">
          {state.at && <span className="muted small">Updated {state.at.toLocaleTimeString("en-IN", { hour: "numeric", minute: "2-digit" })}</span>}
          <button className="ghost" onClick={state.reload} disabled={state.loading}>{state.loading ? "Loading…" : "Refresh"}</button>
        </div>
      </div>
      {state.error && <p className="error" role="alert">{state.error}</p>}
      {tools && !isEmpty && state.data !== null && <div className="row tools">{tools}</div>}
      {isEmpty ? <p className="muted">{empty}</p> : count?.[0] === 0 && count[1] > 0 ? <p className="muted">Nothing matches these filters.</p> : state.data !== null && children}
    </section>
  );
}

export function Table({ head, children }: { head: string[]; children: ReactNode }) {
  return (
    <div className="scroll" tabIndex={0} role="region" aria-label="Table, scrolls sideways">
      <table>
        <thead><tr>{head.map((h, i) => <th key={i} scope="col">{h || <span className="sr-only">Actions</span>}</th>)}</tr></thead>
        <tbody>{children}</tbody>
      </table>
    </div>
  );
}

export type Ask = { title: string; body: string; action: string; reason?: "required" | "optional"; suggestions?: string[]; danger?: boolean; confirm: (reason: string) => void };

/** One confirmation box for every change that affects someone else. */
export function AskDialog({ ask, close }: { ask: Ask | null; close: () => void }) {
  const ref = useRef<HTMLDialogElement>(null);
  const [reason, setReason] = useState("");
  useEffect(() => {
    setReason("");
    if (ask) ref.current?.showModal();
    else ref.current?.close();
  }, [ask]);
  return (
    <dialog ref={ref} onClose={close} aria-labelledby="ask-title">
      {ask && (
        <form
          onSubmit={(e) => {
            e.preventDefault();
            ask.confirm(reason.trim());
            close();
          }}
        >
          <h2 id="ask-title">{ask.title}</h2>
          <p>{ask.body}</p>
          {ask.reason && (
            <label>
              Reason{ask.reason === "optional" && " (optional)"}
              <textarea rows={3} maxLength={500} autoFocus required={ask.reason === "required"} value={reason} onChange={(e) => setReason(e.target.value)} />
              <span className="muted small">{500 - reason.length} characters left</span>
            </label>
          )}
          {ask.reason && ask.suggestions && (
            <div className="row" role="group" aria-label="Common reasons">
              {ask.suggestions.map((s) => <button key={s} type="button" className="ghost suggestion" onClick={() => setReason(reason.trim() ? `${reason.trim()} ${s}`.slice(0, 500) : s)}>{s}</button>)}
            </div>
          )}
          <div className="row end">
            <button type="button" className="ghost" onClick={close}>Cancel</button>
            <button className={ask.danger ? "button danger" : "button"} disabled={ask.reason === "required" && !reason.trim()}>{ask.action}</button>
          </div>
        </form>
      )}
    </dialog>
  );
}

export function FilterBox({ label, value, set }: { label: string; value: string; set: (v: string) => void }) {
  return <input type="search" className="filter" aria-label={label} placeholder={label} value={value} onChange={(e) => set(e.target.value)} />;
}

export function Choice({ label, value, set, options }: { label: string; value: string; set: (v: string) => void; options: [value: string, text: string][] }) {
  return (
    <select aria-label={label} value={value} onChange={(e) => set(e.target.value)}>
      {options.map(([v, text]) => <option key={v} value={v}>{text}</option>)}
    </select>
  );
}

/** Saves the rows on screen, after filtering, as a spreadsheet. */
export function Export({ name, head, rows }: { name: string; head: string[]; rows: () => (string | number | null | undefined)[][] }) {
  return (
    <button className="ghost" onClick={() => {
      const url = URL.createObjectURL(new Blob([csv(head, rows())], { type: "text/csv;charset=utf-8" }));
      const a = Object.assign(document.createElement("a"), { href: url, download: `bigshor-${name}-${new Date().toLocaleDateString("en-CA")}.csv` });
      a.click();
      setTimeout(() => URL.revokeObjectURL(url), 1000);
    }}>Download CSV</button>
  );
}

export function CopyId({ id }: { id: string }) {
  const [copied, setCopied] = useState(false);
  return (
    <button className="copy" aria-label={`Copy ID ${id}`} onClick={() => navigator.clipboard.writeText(id).then(() => { setCopied(true); setTimeout(() => setCopied(false), 1500); }, () => {})}>
      <span aria-live="polite">{copied ? "Copied" : `${id.slice(0, 8)}…`}</span>
    </button>
  );
}
