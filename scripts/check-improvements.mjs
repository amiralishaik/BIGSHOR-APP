// Checks docs/500-improvements.md: 500 rows, numbered in order, and each row's text is really in the file it names.
import { readFileSync } from "node:fs";

const root = new URL("../", import.meta.url);
const rows = readFileSync(new URL("docs/500-improvements.md", root), "utf8").split("\n").filter((l) => /^\| \d+ \|/.test(l));
const problems = [];
rows.forEach((row, i) => {
  const [, number, , text, file] = row.split(/(?<!\\)\|/).map((c) => c.trim());
  const needle = text.startsWith("`` ") ? text.slice(3, -3) : text.slice(1, -1);
  if (Number(number) !== i + 1) problems.push(`row ${i + 1} is numbered ${number}`);
  let body = "";
  try { body = readFileSync(new URL(file.slice(1, -1).split("/").map(encodeURIComponent).join("/"), root), "utf8"); } catch { /* reported below */ }
  if (needle.length < 3 || !body.includes(needle.replaceAll("\\|", "|"))) problems.push(`${number}: "${needle}" is not in ${file}`);
});
if (rows.length !== 500) problems.push(`expected 500 rows, found ${rows.length}`);
if (problems.length) { console.error(problems.join("\n")); process.exit(1); }
console.log("ok 500 improvements, each found in the code");
