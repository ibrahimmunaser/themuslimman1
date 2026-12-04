// Read-only dump of the TypeScript content modules to JSON so the Python
// checks can read them.
//   node --experimental-strip-types qa-crawl/parts/scripts/dump_ts_data.mjs [contentRoot] [outDir]
// contentRoot defaults to the repository root (working tree); pass
// qa-crawl/parts/cache/local/rev_origin_main to dump the exported origin/main copy.
// Writes only under qa-crawl/parts/cache/local/.
import fs from "node:fs";
import path from "node:path";
import { pathToFileURL, fileURLToPath } from "node:url";

const here = path.dirname(fileURLToPath(import.meta.url));
const REPO = path.resolve(here, "..", "..", "..");
const ROOT = process.argv[2] ? path.resolve(process.argv[2]) : REPO;
const OUT = process.argv[3]
  ? path.resolve(process.argv[3])
  : path.join(REPO, "qa-crawl", "parts", "cache", "local", "head");
if (!OUT.startsWith(path.join(REPO, "qa-crawl", "parts"))) throw new Error("refusing to write outside qa-crawl/parts");
fs.mkdirSync(OUT, { recursive: true });

async function load(rel) {
  return import(pathToFileURL(path.join(ROOT, rel)).href);
}
function write(name, data) {
  fs.writeFileSync(path.join(OUT, name), JSON.stringify(data), "utf8");
  console.log("wrote", name, Object.keys(data).length);
}

const strip = (rec) =>
  Object.fromEntries(
    Object.entries(rec).map(([k, v]) => [
      k,
      { briefingText: v.briefingText ?? null, statementOfFactsText: v.statementOfFactsText ?? null },
    ]),
  );

write("content_en.json", strip((await load("lib/part-content-data.ts")).PART_CONTENT));
write("content_ar.json", strip((await load("lib/part-content-data-ar.ts")).PART_CONTENT_AR));
write("content_fr.json", strip((await load("lib/part-content-data-fr.ts")).PART_CONTENT_FR));

const batches = ["01-25", "26-50", "51-75", "76-100"];
for (const [lang, kind, dir] of [
  ["ar", "quiz", "ar-quizzes"],
  ["fr", "quiz", "fr-quizzes"],
  ["ar", "flashcards", "ar-flashcards"],
  ["fr", "flashcards", "fr-flashcards"],
]) {
  const merged = {};
  for (const b of batches) {
    const mod = await load(`lib/${dir}/batch-${b}.ts`);
    for (const v of Object.values(mod)) Object.assign(merged, v);
  }
  write(`${kind}_${lang}.json`, merged);
}

write("web_titles_ar.json", (await load("lib/part-titles-ar.ts")).PART_TITLES_AR);
write("web_titles_fr.json", (await load("lib/part-titles-fr.ts")).PART_TITLES_FR);
