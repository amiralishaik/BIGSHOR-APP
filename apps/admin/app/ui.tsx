"use client";
import { useCallback, useEffect, useRef, useState, type ReactNode } from "react";
import { errorText } from "@/lib/supabase";

type Result<T> = PromiseLike<{ data: T | null; error: unknown }>;

/** Loads data for one tab. `load` may change (a new search); an older, slower answer never replaces a newer one. */
export function useLoad<T>(load: () => Result<T>, deps: unknown[] = []) {
  const [data, setData] = useState<T | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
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
    if (!result.error) setData(result.data);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, deps);
  useEffect(() => {
    void reload();
    return () => { latest.current++; };
  }, [reload]);
  return { data, error, loading, reload };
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

export function Panel({ title, state, empty, children }: {
  title: string;
  state: { data: unknown; error: string | null; loading: boolean; reload: () => void };
  empty?: string;
  children?: ReactNode;
}) {
  const isEmpty = Array.isArray(state.data) && state.data.length === 0;
  return (
    <section aria-busy={state.loading}>
      <div className="row between">
        <h2>{title}</h2>
        <button className="ghost" onClick={state.reload} disabled={state.loading}>{state.loading ? "Loading…" : "Refresh"}</button>
      </div>
      {state.error && <p className="error" role="alert">{state.error}</p>}
      {isEmpty ? <p className="muted">{empty}</p> : state.data !== null && children}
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

export type Ask = { title: string; body: string; action: string; reason?: "required" | "optional"; danger?: boolean; confirm: (reason: string) => void };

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
            </label>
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
