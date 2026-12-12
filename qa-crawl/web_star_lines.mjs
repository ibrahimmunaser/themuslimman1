import fs from "node:fs";
import path from "node:path";
import { pathToFileURL } from "node:url";
const root = path.resolve(import.meta.dirname, "..");
const { formatSeerahContent } = await import(pathToFileURL(path.join(root, "lib/text-formatter.ts")).href);
const cases = [["zh", 95], ["hi", 71], ["bn", 13], ["bn", 95], ["fa", 70]];
for (const [lang, n] of cases) {
  const t = JSON.parse(fs.readFileSync(path.join(root, "data/i18n", `${lang}.json`), "utf8")).parts[n].briefingText;
  const html = formatSeerahContent(t);
  for (const line of html.split("\n")) {
    if (line.replace(/<[^>]+>/g, "").includes("**")) console.log(lang, n, JSON.stringify(line.slice(0, 300)));
  }
  t.split("\n").forEach((l, i) => { if (l.includes("**") && /\*\*\s*$/.test(l.trim()) === false && l.split("**").length % 2 === 1) {} });
}
