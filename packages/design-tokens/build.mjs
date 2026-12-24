// Generates platform files from tokens.json so the app and the websites never drift apart.
// Run: node packages/design-tokens/build.mjs
import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, "..", "..");
const t = JSON.parse(readFileSync(join(here, "tokens.json"), "utf8"));
const header = "GENERATED from packages/design-tokens/tokens.json. Do not edit by hand.";
const kebab = (s) => s.replace(/[A-Z]/g, (c) => "-" + c.toLowerCase());
const argb = (hex) => "0xFF" + hex.slice(1).toUpperCase();

// Dart (Flutter app)
let dart = `// ${header}\n// ignore_for_file: constant_identifier_names\nimport 'dart:ui';\n\n`;
for (const mode of ["light", "dark"]) {
  const cls = mode === "light" ? "BsLightColors" : "BsDarkColors";
  dart += `abstract final class ${cls} {\n`;
  for (const [name, v] of Object.entries(t.color)) dart += `  static const ${name} = Color(${argb(v[mode])});\n`;
  dart += "}\n\n";
}
for (const [group, cls] of [["space", "BsSpace"], ["radius", "BsRadius"], ["fontSize", "BsFontSize"], ["fontWidth", "BsFontWidth"]]) {
  dart += `abstract final class ${cls} {\n`;
  for (const [name, v] of Object.entries(t[group])) dart += `  static const double ${name} = ${v};\n`;
  dart += "}\n\n";
}
dart += `/// Durations for fades and colour changes. Movement uses the Material [Springs] tokens instead (see core/theme/motion.dart).\nabstract final class BsMotion {\n  static const fast = Duration(milliseconds: ${t.motion.fastMs});\n  static const standard = Duration(milliseconds: ${t.motion.standardMs});\n}\n`;
const dartOut = join(root, "packages/design_system/lib/theme/tokens.g.dart");
mkdirSync(dirname(dartOut), { recursive: true });
writeFileSync(dartOut, dart);

// CSS (Next.js web and admin)
let css = `/* ${header} */\n:root {\n`;
for (const [name, v] of Object.entries(t.color)) css += `  --bs-${kebab(name)}: ${v.light};\n`;
for (const [g, vals] of Object.entries({ space: t.space, radius: t.radius, "font-size": t.fontSize }))
  for (const [name, v] of Object.entries(vals)) css += `  --bs-${g}-${kebab(name)}: ${v}px;\n`;
css += "}\n\n@media (prefers-color-scheme: dark) {\n  :root:not([data-theme='light']) {\n";
for (const [name, v] of Object.entries(t.color)) css += `    --bs-${kebab(name)}: ${v.dark};\n`;
css += "  }\n}\n\n:root[data-theme='dark'] {\n";
for (const [name, v] of Object.entries(t.color)) css += `  --bs-${kebab(name)}: ${v.dark};\n`;
css += "}\n";
const cssOut = join(here, "dist", "tokens.css");
mkdirSync(dirname(cssOut), { recursive: true });
writeFileSync(cssOut, css);

console.log("wrote", dartOut, "and", cssOut);
