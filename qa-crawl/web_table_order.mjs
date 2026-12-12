import fs from "node:fs";
import path from "node:path";
import { pathToFileURL } from "node:url";
const root = path.resolve(import.meta.dirname, "..");
const { formatSeerahContent } = await import(pathToFileURL(path.join(root, "lib/text-formatter.ts")).href);
const { PART_CONTENT } = await import(pathToFileURL(path.join(root, "lib/part-content-data.ts")).href);
const LANGS = ["id", "ms", "zh", "ru", "sw", "es", "de", "tr", "hi", "ur", "bn", "fa"];
const FIELDS = ["briefingText", "statementOfFactsText", "studyGuideText"];
const norm = (s) => s.replace(/[\u0660-\u0669]/g, (c) => c.charCodeAt(0) - 0x660).replace(/[\u06F0-\u06F9]/g, (c) => c.charCodeAt(0) - 0x6f0).replace(/[\u0966-\u096F]/g, (c) => c.charCodeAt(0) - 0x966).replace(/[\u09E6-\u09EF]/g, (c) => c.charCodeAt(0) - 0x9e6);
const tables = (html) => html.split("<table").slice(1).map((t) => t.split("</table>")[0].split("<tr").slice(1).map((r) => r.replace(/<[^>]+>/g, " ")));
const nums = (row) => (norm(row).match(/\d+/g) || []).join(",");
let sameCount = 0, rowOK = 0, rowBad = 0, introduced = 0, preexisting = 0;
const bad = [];
for (const lang of LANGS) {
  const load = (p) => JSON.parse(fs.readFileSync(p, "utf8")).parts;
  const nu = load(path.join(root, "data/i18n", `${lang}.json`));
  const old = load(path.join(root, "seerah-mobile/seerah_app/build/old_i18n", `${lang}.json`));
  for (const [n, p] of Object.entries(nu)) for (const f of FIELDS) {
    const en = PART_CONTENT[n]?.[f]; if (!en || !p?.[f]) continue;
    const et = tables(formatSeerahContent(en));
    const nt = tables(formatSeerahContent(p[f]));
    const ot = tables(formatSeerahContent(old[n]?.[f] || ""));
    const sig = (t) => t.map((x) => x.length).join(",");
    const newOk = sig(et) === sig(nt), oldOk = sig(et) === sig(ot);
    if (!newOk && oldOk) introduced++;
    if (!newOk && !oldOk) { preexisting++; console.log(`SHAPE ${lang} p${n} ${f}: EN[${sig(et)}] TR[${sig(nt)}]`); }
    if (!newOk) continue;
    sameCount++;
    et.forEach((tb, ti) => tb.forEach((row, ri) => {
      const a = nums(row), b = nums(nt[ti][ri]);
      if (a === b) rowOK++; else { rowBad++; if (bad.length < 200) bad.push(`${lang} p${n} ${f.slice(0, 3)} t${ti} r${ri}: EN[${a}] TR[${b}]`); }
    }));
  }
}
console.log({ fieldsWithSameTableShape: sameCount, rowsNumbersMatch: rowOK, rowsNumbersDiffer: rowBad, tableShapeMismatchIntroducedByRepair: introduced, tableShapeMismatchAlreadyInOldData: preexisting });
console.log(bad.join("\n"));

