// Compares the old (HEAD) formatter with the working-tree one on every English,
// Arabic and French lesson, to show the all-caps fix changes nothing else.
import fs from "node:fs";
import path from "node:path";
import { execSync } from "node:child_process";
import { pathToFileURL } from "node:url";
const root = path.resolve(import.meta.dirname, "..");
const oldSrc = execSync("git show HEAD:lib/text-formatter.ts", { cwd: root, maxBuffer: 1e8 }).toString();
const oldPath = path.join(root, "qa-crawl/_old_text_formatter.ts");
fs.writeFileSync(oldPath, oldSrc);
const oldF = (await import(pathToFileURL(oldPath).href)).formatSeerahContent;
const newF = (await import(pathToFileURL(path.join(root, "lib/text-formatter.ts")).href)).formatSeerahContent;
const sets = {
  en: (await import(pathToFileURL(path.join(root, "lib/part-content-data.ts")).href)).PART_CONTENT,
  ar: (await import(pathToFileURL(path.join(root, "lib/part-content-data-ar.ts")).href)).PART_CONTENT_AR,
  fr: (await import(pathToFileURL(path.join(root, "lib/part-content-data-fr.ts")).href)).PART_CONTENT_FR,
};
for (const [name, set] of Object.entries(sets)) {
  let n = 0, diff = 0; const ex = [];
  for (const [part, v] of Object.entries(set)) for (const f of ["briefingText", "statementOfFactsText"]) {
    if (!v?.[f]) continue; n++;
    if (oldF(v[f]) !== newF(v[f])) { diff++; if (ex.length < 3) ex.push(`${part}/${f}`); }
  }
  console.log(name, "fields", n, "changed", diff, ex.join(","));
}
fs.unlinkSync(oldPath);
