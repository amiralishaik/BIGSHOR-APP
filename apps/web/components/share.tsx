"use client";
import { useEffect, useState } from "react";

/** Share buttons that work without any other company's scripts on the page. */
export function Share({ text, url }: { text: string; url: string }) {
  const [canShare, setCanShare] = useState(false);
  const [said, setSaid] = useState("");
  useEffect(() => setCanShare(typeof navigator.share === "function"), []);
  return (
    <div className="actions">
      {canShare && <button className="quiet" onClick={() => navigator.share({ text }).catch(() => {})}>Share</button>}
      <a className="quiet" href={`https://wa.me/?text=${encodeURIComponent(text)}`} target="_blank" rel="noreferrer">WhatsApp</a>
      <button className="quiet" onClick={() => navigator.clipboard.writeText(url).then(() => setSaid("Link copied."), () => setSaid("Couldn't copy. Copy the address from your browser instead."))}>Copy link</button>
      <span role="status" className="muted">{said}</span>
    </div>
  );
}
