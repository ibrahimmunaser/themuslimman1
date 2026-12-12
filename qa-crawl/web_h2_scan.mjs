import fs from "node:fs";
import path from "node:path";
import { pathToFileURL } from "node:url";
const root = path.resolve(import.meta.dirname, "..");
const mod = process.argv[2] ? pathToFileURL(path.resolve(process.argv[2])).href : pathToFileURL(path.join(root, "lib/text-formatter.ts")).href;
const { formatSeerahContent } = await import(mod);
const LANGS = ["id", "ms", "zh", "ru", "sw", "es", "de", "tr", "hi", "ur", "bn", "fa"];
const FIELDS = ["briefingText", "statementOfFactsText", "studyGuideText"];
let total = 0;
for (const lang of LANGS) {
  const parts = JSON.parse(fs.readFileSync(path.join(root, "data/i18n", `${lang}.json`), "utf8")).parts;
  let cnt = 0; const ex = [];
  for (const [n, p] of Object.entries(parts)) for (const f of FIELDS) {
    if (!p?.[f]) continue;
    for (const m of formatSeerahContent(p[f]).matchAll(/<h2 class="seerah-h2">([^<]*)<\/h2>/g)) {
      const txt = m[1];
      if (/^- |^• /.test(txt)) { cnt++; if (ex.length < 2) ex.push(`${n}:${txt.slice(0, 50)}`); }
    }
  }
  total += cnt;
  console.log(lang, cnt, ex.join(" | "));
}
console.log("total", total);

