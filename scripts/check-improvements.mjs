// Checks the numbered improvement lists: the right number of rows, numbered in order, and each row's text is really in the file it names.
import { readFileSync } from "node:fs";

const root = new URL("../", import.meta.url);
const LISTS = [["docs/500-improvements.md", 500], ["docs/1000-improvements.md", 1000]];
const files = new Map();
const read = (path) => {
  if (!files.has(path)) {
    let body = "";
    try { body = readFileSync(new URL(path.split("/").map(encodeURIComponent).join("/"), root), "utf8"); } catch { /* reported below */ }
    files.set(path, body);
  }
  return files.get(path);
};

const problems = [];
for (const [list, expected] of LISTS) {
  const rows = read(list).split("\n").filter((l) => /^\| \d+ \|/.test(l));
  rows.forEach((row, i) => {
    const [, number, , text, file] = row.split(/(?<!\\)\|/).map((c) => c.trim());
    const needle = text.startsWith("`` ") ? text.slice(3, -3) : text.slice(1, -1);
    if (Number(number) !== i + 1) problems.push(`${list}: row ${i + 1} is numbered ${number}`);
    if (needle.length < 3 || !read(file.slice(1, -1)).includes(needle.replaceAll("\\|", "|"))) problems.push(`${list} ${number}: "${needle}" is not in ${file}`);
  });
  if (rows.length !== expected) problems.push(`${list}: expected ${expected} rows, found ${rows.length}`);
}
if (problems.length) { console.error(problems.join("\n")); process.exit(1); }
console.log(`ok ${LISTS.map(([, n]) => n).join(" + ")} improvements, each found in the code`);
