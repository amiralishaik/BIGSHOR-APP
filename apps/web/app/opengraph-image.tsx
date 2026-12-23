import { ImageResponse } from "next/og";

export const alt = "BIGSHOR. Life, connected.";
export const size = { width: 1200, height: 630 };
export const contentType = "image/png";

export default function Image() {
  return new ImageResponse(
    <div style={{ width: "100%", height: "100%", display: "flex", flexDirection: "column", justifyContent: "flex-end", padding: 80, background: "#3B2FD9", color: "#FFFFFF" }}>
      <div style={{ position: "absolute", top: 70, right: 90, width: 210, height: 210, borderRadius: 999, background: "#FFB627" }} />
      <div style={{ fontSize: 120, letterSpacing: -4 }}>BIGSHOR</div>
      <div style={{ fontSize: 44, marginTop: 8 }}>Find events. Book tickets. Meet people.</div>
    </div>,
    size,
  );
}
