// Apply the trusted part of data/recipe-audit.json to the site data (profitmancer.html) and its addon mirror
// (Static.lua, Levels.lua). Usage: node scripts/apply-recipe-audit.mjs [--dry]
// Trusted = levels where ForeverDB's value is not Classic trainer data (flag 0, confirmed by Wowhead Forever
// recipe-item tooltips), reagent/yield changes ForeverDB marks as Forever changes, and our obvious data bugs.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const P = f => path.join(ROOT, f);
const DRY = process.argv.includes("--dry");
const audit = JSON.parse(fs.readFileSync(P("data/recipe-audit.json"), "utf8"));
const all = []; const walk = o => { if (Array.isArray(o)) o.forEach(walk); else if (o && typeof o === "object") { if (o.category && o.field) all.push(o); else Object.values(o).forEach(walk); } }; walk(audit.entries);
const INGAME = new Set(["tail:10002", "tail:10004", "tail:10023", "tail:10028", "tail:10031"]);
const SKIP = new Set(["Goblin Rocket Boots"]);
const LV = ["skill", "orange", "yellow", "green", "grey"];
const BUG = e => (e.field === "yield" && /^0-0$/.test(String(e.ours))) || (e.field === "reagents" && /(^|,)(2570|10284)x/.test(e.ours));
const todo = all.filter(e => e.category === "fdb_verified_differs" && !e.lowPriority && !SKIP.has(e.name) && !INGAME.has(e.prof + ":" + e.item)
  && (LV.includes(e.field) ? e.fdbClassicFlag === 0 : (e.fdbSaysChanged || BUG(e) || e.field === "reagents"))) // reagents: 2026-12-08 crafting-cost hotfix, all 181 diffs confirmed by the Wowhead article;

// ---- site consts: one JSON literal per line ----
let html = fs.readFileSync(P("profitmancer.html"), "utf8");
const consts = {};
for (const name of ["DATA", "COOK", "PROFX"]) {
  const re = new RegExp("^(const " + name + "\\s*=\\s*)(.*?)(;?[ \\t]*(?://.*)?)(\\r?)$", "m");
  const m = re.exec(html); if (!m) throw new Error("const not found " + name);
  let lit = m[2], tail = m[3]; const end = Math.max(lit.lastIndexOf("}"), lit.lastIndexOf("]")); tail = lit.slice(end + 1) + tail; lit = lit.slice(0, end + 1);
  const obj = JSON.parse(lit);
  // numeric keys come back sorted: the page's own JSON parse sorts them the same way, so the data is identical
  consts[name] = { m, obj, tail };
}
const listsOf = prof => prof === "alch" ? [consts.DATA.obj.rec] : prof === "cook" ? [consts.COOK.obj.rec] : [consts.PROFX.obj.rec[prof]];
const rowsFor = (prof, item) => listsOf(prof).flatMap(l => (l || []).filter(r => r[0] === item));

// ---- addon mirror ----
let stat = fs.readFileSync(P("addon/Profitmancer/Static.lua"), "utf8");
let lvls = fs.readFileSync(P("addon/Profitmancer/Levels.lua"), "utf8");
const reag = s => s.split(",").map(x => x.split("x").map(Number));
const applied = [], skipped = [];
for (const e of todo) {
  const rows = rowsFor(e.prof, e.item);
  if (rows.length !== 1) { skipped.push(`${e.prof}:${e.item} ${e.name} ${e.field}: ${rows.length} site rows`); continue; }
  const r = rows[0], v = e.proposedValue;
  if (e.field === "skill") { r[3] = v; if (r[4][0] !== v) r[4][0] = v; }
  else if (e.field === "orange") r[4][0] = v;
  else if (e.field === "yellow") r[4][1] = v;
  else if (e.field === "green") r[4][2] = v;
  else if (e.field === "grey") r[4][3] = v;
  else if (e.field === "yield") { const [a, b] = String(v).split("-").map(Number); r[1] = a; r[2] = b; }
  else if (e.field === "reagents") r[5] = reag(v);
  else { skipped.push(`${e.prof}:${e.item} unknown field ${e.field}`); continue; }
  applied.push(e);
}
// rewrite the touched site rows into Static.lua / Levels.lua
const touched = new Map(); for (const e of applied) touched.set(e.prof + ":" + e.item, rowsFor(e.prof, e.item)[0]);
for (const [k, r] of touched) {
  const [prof, id] = k.split(":");
  const re = new RegExp(`^\\{${id},"${prof}",\\d+,[\\d.]+,\\{.*\\}\\},?$`, "gm"), hits = stat.match(re) || [];
  if (hits.length !== 1) skipped.push(`${k}: ${hits.length} Static.lua rows (addon not updated)`);
  else { const qty = Math.max(1, (r[1] + r[2]) / 2), comma = hits[0].endsWith(",") ? "," : "";
    stat = stat.replace(hits[0], `{${id},"${prof}",${r[3]},${qty},{${r[5].map(([i, n]) => `{${i},${n}}`).join(",")}}}${comma}`); }
  const lre = new RegExp(`\\[${id}\\]=\\{[\\d,]+\\}`, "g"), lh = lvls.match(lre) || [];
  if (lh.length === 1) lvls = lvls.replace(lh[0], `[${id}]={${r[4].join(",")}}`); else skipped.push(`${k}: ${lh.length} Levels.lua entries`);
}
for (const name of ["DATA", "COOK", "PROFX"]) { const { m, obj, tail } = consts[name]; html = html.replace(m[0], m[1] + JSON.stringify(obj) + tail + m[4]); }
const byField = {}; for (const e of applied) byField[e.field] = (byField[e.field] || 0) + 1;
console.log(`candidates ${todo.length} | applied ${applied.length} on ${touched.size} recipes`, byField);
if (skipped.length) console.log("skipped:\n  " + skipped.join("\n  "));
if (!DRY) { fs.writeFileSync(P("profitmancer.html"), html); fs.writeFileSync(P("addon/Profitmancer/Static.lua"), stat); fs.writeFileSync(P("addon/Profitmancer/Levels.lua"), lvls); }
