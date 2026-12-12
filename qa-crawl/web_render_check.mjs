// Runs the website's own formatter (lib/text-formatter.ts) over the language
// packs (new = working tree, old = git HEAD export) and reports raw markup
// left on screen and table row counts against the English source.
// node --experimental-strip-types qa-crawl/web_render_check.mjs
import fs from "node:fs";
import path from "node:path";
import { pathToFileURL } from "node:url";

const root = path.resolve(import.meta.dirname, "..");
const { formatSeerahContent } = await import(pathToFileURL(path.join(root, "lib/text-formatter.ts")).href);
const { PART_CONTENT } = await import(pathToFileURL(path.join(root, "lib/part-content-data.ts")).href);

const LANGS = ["id", "ms", "zh", "ru", "sw", "es", "de", "tr", "hi", "ur", "bn", "fa"];
const FIELDS = ["briefingText", "statementOfFactsText", "studyGuideText"];
const oldDir = path.join(root, "seerah-mobile/seerah_app/build/old_i18n");

function tableRows(html) {
  return html.split("<table").slice(1).map((t) => (t.split("</table>")[0].match(/<tr/g) || []).length);
}
function metrics(html) {
  const visible = html.replace(/<[^>]+>/g, "\u0001");
  return {
    stars: (visible.match(/\*\*/g) || []).length,
    rawPipe: (html.match(/<p class="seerah-p">\s*\|/g) || []).length,
    rawHash: (html.match(/<p class="seerah-p">\s*#{1,6}\s/g) || []).length,
    thBold: (html.match(/<th>[^<]*\*\*/g) || []).length,
    tables: (html.match(/<table/g) || []).length,
  };
}

const out = { langs: {}, detail: [] };
for (const lang of LANGS) {
  const load = (p) => JSON.parse(fs.readFileSync(p, "utf8")).parts;
  const nu = load(path.join(root, "data/i18n", `${lang}.json`));
  const old = load(path.join(oldDir, `${lang}.json`));
  const agg = { new: { stars: 0, rawPipe: 0, rawHash: 0, thBold: 0, tables: 0, tableMismatchFields: 0 },
                old: { stars: 0, rawPipe: 0, rawHash: 0, thBold: 0, tables: 0, tableMismatchFields: 0 } };
  for (const [which, parts] of [["new", nu], ["old", old]]) {
    for (const [n, p] of Object.entries(parts)) {
      for (const f of FIELDS) {
        const txt = p?.[f];
        if (!txt) continue;
        const html = formatSeerahContent(txt);
        const m = metrics(html);
        for (const k of Object.keys(m)) agg[which][k] += m[k];
        const enTxt = PART_CONTENT[n]?.[f];
        if (enTxt) {
          const a = tableRows(formatSeerahContent(enTxt));
          const b = tableRows(html);
          if (a.join(",") !== b.join(",")) {
            agg[which].tableMismatchFields++;
            if (which === "new") out.detail.push({ lang, part: +n, field: f, en: a, tr: b });
          }
        }
        if (which === "new" && (m.stars || m.rawPipe || m.rawHash || m.thBold)) {
          out.detail.push({ lang, part: +n, field: f, raw: m });
        }
      }
    }
  }
  out.langs[lang] = agg;
}
fs.writeFileSync(path.join(root, "qa-crawl/web_render_check.json"), JSON.stringify(out, null, 1));
console.log("lang  | NEW stars pipe hash thBold tbl mism | OLD stars pipe hash thBold tbl mism");
for (const [l, a] of Object.entries(out.langs)) {
  const f = (x) => `${String(x.stars).padStart(5)} ${String(x.rawPipe).padStart(4)} ${String(x.rawHash).padStart(4)} ${String(x.thBold).padStart(5)} ${String(x.tables).padStart(3)} ${String(x.tableMismatchFields).padStart(4)}`;
  console.log(`${l.padEnd(5)} | ${f(a.new)} | ${f(a.old)}`);
}
console.log("detail entries:", out.detail.length);
