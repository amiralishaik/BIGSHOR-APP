/** Help text: lines that start with "- " become a list, the rest are paragraphs. */
export function Answer({ lines }: { lines: string[] }) {
  const points = lines.filter((l) => l.startsWith("- "));
  return (
    <>
      {lines.filter((l) => !l.startsWith("- ")).map((l) => <p key={l}>{l}</p>)}
      {points.length > 0 && <ul>{points.map((l) => <li key={l}>{l.slice(2)}</li>)}</ul>}
    </>
  );
}
