// Turns the content modules into one JSON file for the website and one Dart file for the app,
// so both always say the same thing. Run: node packages/content/build.mjs (add --check in CI).
import { existsSync, mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { help, helpTopics } from "./help.mjs";
import * as community from "./community.mjs";
import * as guides from "./guides.mjs";
import * as organizer from "./organizer.mjs";
import * as hosting from "./hosting.mjs";
import * as goingOut from "./going-out.mjs";
import * as about from "./about.mjs";

export const content = { helpTopics, help, ...community, ...guides, ...organizer, ...hosting, ...goingOut, ...about };

const here = dirname(fileURLToPath(import.meta.url));
const str = (s) => "'" + s.replace(/\\/g, "\\\\").replace(/'/g, "\\'").replace(/\$/g, "\\$").replace(/\n/g, "\\n") + "'";
const lit = (v) => (typeof v === "string" ? str(v) : Array.isArray(v) ? `[${v.map(lit).join(", ")}]` : String(v));
const record = (o) => `(${Object.entries(o).map(([k, v]) => `${k}: ${lit(v)}`).join(", ")})`;

let dart = "// GENERATED from packages/content by build.mjs. Do not edit by hand.\n\nabstract final class BsContent {\n";
for (const [name, value] of Object.entries(content)) {
  if (!Array.isArray(value)) {
    dart += `  static const ${name} = {\n${Object.entries(value).map(([k, v]) => `    ${str(k)}: ${lit(v)},\n`).join("")}  };\n\n`;
  } else {
    dart += `  static const ${name} = [\n${value.map((v) => `    ${typeof v === "string" ? str(v) : record(v)},\n`).join("")}  ];\n\n`;
  }
}
dart = dart.trimEnd() + "\n}\n";

const outputs = {
  [join(here, "dist/content.json")]: JSON.stringify(content, null, 1) + "\n",
  [join(here, "../../packages/localization/lib/content.g.dart")]: dart,
};
if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const check = process.argv.includes("--check");
  for (const [path, text] of Object.entries(outputs)) {
    if (check) {
      if (!existsSync(path) || readFileSync(path, "utf8") !== text) {
        console.error(`${path} is out of date. Run: node packages/content/build.mjs`);
        process.exitCode = 1;
      }
    } else {
      mkdirSync(dirname(path), { recursive: true });
      writeFileSync(path, text);
    }
  }
}
