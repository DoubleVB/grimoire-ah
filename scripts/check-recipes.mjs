// Audit the site's recipe data (Wowhead Forever snapshot) against ForeverDB (data/foreverdb/Recipes.lua).
// Usage: node scripts/check-recipes.mjs        (read only; writes data/recipe-audit.json)
// Inputs: profitmancer.html (DATA, COOK, PROFX), addon/Profitmancer/Static.lua + Levels.lua (mirror check),
// data/foreverdb/Recipes.lua. Recipes are matched one to one like build-sources.mjs: profession + made item,
// then reagent signature, then skill.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const read = (...p) => fs.readFileSync(path.join(ROOT, ...p), "utf8");
const OUT = path.join(ROOT, "data", "recipe-audit.json");

// In-game truth already applied locally (trainer showed these learn levels); kept even when ForeverDB disagrees.
const KNOWN = { "tail:10002": 175, "tail:10004": 180, "tail:10023": 190, "tail:10028": 195, "tail:10031": 200 };

// ---- site data ----
const html = read("profitmancer.html");
function pageConst(name) {
  const m = html.match(new RegExp("^const " + name + "\\s*=\\s*([\\[{].*?)\\r?$", "m"));
  if (!m) throw new Error("page const not found: " + name);
  let s = m[1]; const end = Math.max(s.lastIndexOf("};"), s.lastIndexOf("];"));
  if (end >= 0) s = s.slice(0, end + 1);
  return JSON.parse(s);
}
const DATA = pageConst("DATA"), COOK = pageConst("COOK"), PROFX = pageConst("PROFX");
const ITEMS = { ...DATA.items, ...COOK.items, ...PROFX.items };
const sig = r => r.map(([i, q]) => i + "x" + q).sort().join(",");
const SITE = [];
const addSite = (prof, list) => list.forEach(row => SITE.push({ prof, id: row[0], min: row[1], max: row[2], skill: row[3],
  lv: row[4], reag: row[5], sig: sig(row[5]), cat: row[7] ?? null }));
addSite("alch", DATA.rec); addSite("cook", COOK.rec);
for (const [p, l] of Object.entries(PROFX.rec)) addSite(p, l);

// ---- ForeverDB (Lua literal parser, never executed; same grammar subset as build-sources.mjs) ----
function parseLuaData(text) {
  let p = 0;
  const fail = m => { throw new Error(`${m} at offset ${p}: ${text.slice(p, p + 40)}`); };
  const SKIP = /(?:\s+|--\[\[[\s\S]*?\]\]|--[^\n]*)*/y, NUM = /-?(?:\d+(?:\.\d*)?(?:[eE][+-]?\d+)?|\.\d+)/y, NAME = /[A-Za-z_]\w*/y;
  const take = re => { re.lastIndex = p; const m = re.exec(text); if (m) p = re.lastIndex; return m && m[0]; };
  const ESC = { n: "\n", t: "\t", r: "\r", "\\": "\\", '"': '"', "'": "'" };
  function str(q) {
    let out = "", bytes = [];
    const flush = () => { if (bytes.length) { out += Buffer.from(bytes).toString("utf8"); bytes = []; } };
    p++;
    for (;;) {
      const c = text[p++];
      if (c === undefined || c === "\n") fail("unfinished string");
      if (c === q) { flush(); return out; }
      if (c !== "\\") { flush(); out += c; continue; }
      let d = "";
      while (d.length < 3 && /\d/.test(text[p])) d += text[p++];
      if (d) { bytes.push(+d); continue; }
      const e = ESC[text[p++]];
      if (e === undefined) fail("unsupported escape");
      flush(); out += e;
    }
  }
  function value(depth) {
    if (depth > 40) fail("too deep");
    take(SKIP);
    const c = text[p];
    if (c === '"' || c === "'") return str(c);
    if (c === "{") {
      p++; const arr = [], obj = Object.create(null); let keyed = false;
      for (;;) {
        take(SKIP);
        if (text[p] === "}") { p++; break; }
        let key;
        if (text[p] === "[") {
          p++; key = value(depth + 1); take(SKIP);
          if (text[p++] !== "]") fail("expected ]");
          take(SKIP);
          if (text[p++] !== "=") fail("expected =");
        } else {
          const start = p, n = take(NAME);
          if (n) { take(SKIP); if (text[p] === "=") { p++; key = n; } else p = start; }
        }
        const v = value(depth + 1);
        if (key === undefined) arr.push(v); else { obj[key] = v; keyed = true; }
        take(SKIP);
        if (text[p] === "," || text[p] === ";") p++; else if (text[p] !== "}") fail("expected , or }");
      }
      if (!keyed) return arr;
      arr.forEach((v, i) => { obj[i + 1] = v; });
      return obj;
    }
    const n = take(NUM); if (n !== null) return Number(n);
    const w = take(NAME);
    if (w === "true") return true; if (w === "false") return false; if (w === "nil") return null;
    return fail("unsupported value");
  }
  const ns = Object.create(null), re = /^ns\.(\w+)\s*=/gm;
  for (let m; (m = re.exec(text));) { p = re.lastIndex; ns[m[1]] = value(0); re.lastIndex = p; }
  return ns;
}
const fdbText = read("data", "foreverdb", "Recipes.lua");
const FR = parseLuaData(fdbText);
const PCODE = { Alchemy: "alch", Cooking: "cook", Blacksmithing: "bs", Leatherworking: "lw", Tailoring: "tail", Engineering: "eng", Enchanting: "ench", Mining: "mine", "First Aid": "fa" };
const reagents = s => String(s || "").split(",").filter(Boolean).map(x => x.split(":").map(Number));
const FDB = [];
for (const [prof, list] of Object.entries(FR.recipes)) {
  if (!PCODE[prof]) continue;
  for (const r of list) {
    const info = FR.recipeInfo[r[0]] || {};
    FDB.push({ prof: PCODE[prof], spell: r[0], name: r[1], skill: r[2], lv: [r[3], r[4], r[5]], item: r[6], qty: r[7],
      reag: reagents(r[8]), learned: String(r[9] || ""), newF: r[11], classicFlag: r[12], few: r[13], most: r[14],
      classic: info.w ? sig(reagents(info.w)) : null, info });
  }
}

// ---- one to one matching, best evidence first ----
const group = (list, key) => { const m = new Map(); for (const x of list) { const k = key(x); if (!m.has(k)) m.set(k, []); m.get(k).push(x); } return m; };
function match(rows, pool, tests) {
  const used = new Set();
  for (const test of tests) for (const r of rows) {
    if (r.fdb) continue;
    const c = (pool.get(r.prof + ":" + r.id) || []).find(c => !used.has(c) && test(r, c));
    if (c) { r.fdb = c; used.add(c); }
  }
  return used;
}
const sameReag = (r, f) => sig(f.reag) === r.sig || f.classic === r.sig;
const usedFdb = match(SITE, group(FDB.filter(f => f.item), f => f.prof + ":" + f.item),
  [(r, f) => sameReag(r, f) && f.skill === r.skill, sameReag, (r, f) => f.skill === r.skill, () => true]);

// ---- compare ----
const entries = [];
const nameOf = r => (ITEMS[r.id] && ITEMS[r.id][0]) || r.fdb?.name || String(r.id);
const fmtReag = l => l.map(([i, q]) => `${i}x${q}`).join(",");
function add(r, field, ours, fdb, category, proposedValue, note) {
  const e = { prof: r.prof, item: r.id, name: nameOf(r), field, ours, fdb, category, proposedValue };
  if (r.fdb) Object.assign(e, { spell: r.fdb.spell, learned: r.fdb.learned, fdbClassicFlag: r.fdb.classicFlag });
  if (note) e.note = note;
  entries.push(e);
  return e;
}
const CF = { skill: "skill", orange: "skill", yellow: "skill", green: "skill", grey: "skill", reagents: "reagents", yield: "product" };
function diff(r, field, ours, fdb, appliesFlag, extra = {}) {
  const known = KNOWN[r.prof + ":" + r.id];
  if (known != null && (field === "skill" || field === "orange"))
    return add(r, field, ours, fdb, "known_ingame", ours, "in-game trainer truth, keep ours");
  const unverified = appliesFlag && r.fdb.classicFlag === 1;
  const e = add(r, field, ours, fdb, unverified ? "fdb_unverified_differs" : "fdb_verified_differs", unverified ? null : fdb, extra.note);
  const info = r.fdb.info, ws = info.ws;
  if (String(info.c || "").split(",").includes(CF[field])) e.fdbSaysChanged = true;
  if ((field === "yellow" && ws && ours === ws[0]) || (field === "grey" && ws && ours === ws[1]) ||
      (field === "reagents" && r.fdb.classic === r.sig)) e.oursIsClassic = true;
  Object.assign(e, extra, { note: extra.note });
  if (!e.note) delete e.note;
  // ranking for the apply list: learn level matters most, then evidence that ours is stale Classic data
  e.priority = e.category !== "fdb_verified_differs" ? 0 :
    (field === "skill" ? 3 : field === "reagents" ? 2 : 1) + (e.yellowFallback ? 3 : 0) + (e.oursIsClassic ? 2 : 0) + (e.fdbSaysChanged ? 1 : 0) - (e.lowPriority ? 3 : 0);
}
let noData = 0, orangeMatches = 0;
for (const r of SITE) {
  const f = r.fdb;
  if (!f) continue;
  const [o, y, g, gr] = r.lv;
  // ForeverDB placeholders: 0 = no learn level, 1 on automatic recipes = known from the start, empty learned = no data
  const fdbNoSkill = f.skill <= 1 || f.learned === "";
  if (r.skill !== f.skill) {
    if (fdbNoSkill) { noData++; add(r, "skill", r.skill, f.skill, "fdb_no_data", null, f.learned === "a" ? "auto-learned" : "no ForeverDB learn level"); }
    else if (o === f.skill) orangeMatches++; // FDB skill needed = orange start: our orange already agrees
    else diff(r, "skill", r.skill, f.skill, true, o === 0 && r.skill === y ? { yellowFallback: true, ourOrange: o, ourYellow: y, note: "our learn level is the yellow value (no orange)" } : { ourOrange: o, ourYellow: y });
  }
  if (o && o !== f.skill && o !== r.skill && !fdbNoSkill) diff(r, "orange", o, f.skill, true);
  // yellow = green = grey in ForeverDB is a stub (camp items, Mana Well...): no colour data
  const fdbStub = f.lv[0] === f.lv[1] && f.lv[1] === f.lv[2];
  [["yellow", y, f.lv[0]], ["green", g, f.lv[1]], ["grey", gr, f.lv[2]]].forEach(([k, a, b]) => {
    if (a === b) return;
    if (fdbStub) add(r, k, a, b, "fdb_no_data", null, "ForeverDB yellow = green = grey (stub)");
    else diff(r, k, a, b, false, a === 0 ? { note: "ours missing (0)" } : {});
  });
  if (r.sig !== sig(f.reag)) diff(r, "reagents", fmtReag(r.reag), fmtReag(f.reag), false);
  const fmin = f.few ?? f.qty, fmax = f.most ?? f.qty;
  if (r.min !== fmin || r.max !== fmax) {
    const avgOnly = r.min === r.max && r.min === f.qty;
    diff(r, "yield", `${r.min}-${r.max}`, `${fmin}-${fmax}`, false, avgOnly ? { lowPriority: true, note: "ours stores ForeverDB's average count" } : r.min === 0 ? { note: "our yield is 0" } : {});
  }
  // same learn level on both sides, but ForeverDB's value is unverified Classic trainer data and our orange
  // is missing or equals yellow: the Shadoweave pattern (in-game trainer was 15 lower)
  if (r.skill === f.skill && f.classicFlag === 1 && f.learned === "t" && (o === 0 || o === y) && !KNOWN[r.prof + ":" + r.id])
    add(r, "skill", r.skill, f.skill, "suspect_classic", null, o === 0 ? "no orange given" : "orange == yellow");
}

// ---- addon mirror check (Static.lua skill/reagents, Levels.lua colors) ----
const recBlock = /^rec=\{\r?\n([\s\S]*?)^\},?\r?$/m.exec(read("addon", "Profitmancer", "Static.lua"));
const STATIC = recBlock[1].split(/\r?\n/).filter(Boolean).map(line => {
  const m = /^\{(\d+),"([^"]+)",(\d+),[\d.]+,\{(.*)\}\},?$/.exec(line);
  return m && { id: +m[1], prof: m[2], skill: +m[3], sig: sig([...m[4].matchAll(/\{(\d+),(\d+)\}/g)].map(a => [+a[1], +a[2]])) };
}).filter(Boolean);
const lvText = read("addon", "Profitmancer", "Levels.lua");
const LEVELS = new Map([...lvText.matchAll(/\[(\d+)\]=\{(\d+),(\d+),(\d+),(\d+)\}/g)].map(m => [+m[1], [+m[2], +m[3], +m[4], +m[5]]]));
const addon = [];
const staticBy = group(STATIC, s => s.prof + ":" + s.id);
for (const r of SITE) {
  const cands = staticBy.get(r.prof + ":" + r.id) || [];
  if (!cands.length) { addon.push({ prof: r.prof, item: r.id, name: nameOf(r), issue: "missing in Static.lua" }); continue; }
  if (!cands.some(s => s.sig === r.sig && s.skill === r.skill))
    addon.push({ prof: r.prof, item: r.id, name: nameOf(r), issue: "Static.lua skill/reagents differ", site: r.skill, addon: cands.map(s => s.skill) });
  const lv = LEVELS.get(r.id);
  const same = (a, b) => a && b && a.every((v, i) => v === b[i]);
  if (lv && !same(lv, r.lv) && !SITE.some(o => o !== r && o.id === r.id && same(lv, o.lv)))
    addon.push({ prof: r.prof, item: r.id, name: nameOf(r), issue: "Levels.lua differs", site: r.lv, addon: lv });
}

// ---- unmatched ----
const unOurs = SITE.filter(r => !r.fdb).map(r => ({ prof: r.prof, item: r.id, name: nameOf(r), skill: r.skill }));
const unFdb = FDB.filter(f => !usedFdb.has(f)).map(f => ({ prof: f.prof, spell: f.spell, item: f.item, name: f.name, skill: f.skill,
  speculative: !!f.info.sp, sameItemAsOurs: SITE.some(r => r.prof === f.prof && r.id === f.item) }));

// ---- summary ----
const CATS = ["fdb_verified_differs", "fdb_unverified_differs", "suspect_classic", "known_ingame", "fdb_no_data"];
const PROFS = [...new Set(SITE.map(r => r.prof)), ...new Set(FDB.map(f => f.prof))].filter((v, i, a) => a.indexOf(v) === i);
const summary = {};
for (const p of PROFS) {
  const s = summary[p] = { ours: SITE.filter(r => r.prof === p).length, fdb: FDB.filter(f => f.prof === p).length,
    matched: SITE.filter(r => r.prof === p && r.fdb).length, unmatchedOurs: unOurs.filter(u => u.prof === p).length,
    unmatchedFdb: unFdb.filter(u => u.prof === p).length, unmatchedFdbNotSpeculative: unFdb.filter(u => u.prof === p && !u.speculative).length,
    unmatchedFdbNoItem: unFdb.filter(u => u.prof === p && !u.item).length };
  for (const c of CATS) s[c] = entries.filter(e => e.prof === p && e.category === c).length;
  s.byField = {};
  for (const e of entries.filter(e => e.prof === p && /differs/.test(e.category))) s.byField[e.field] = (s.byField[e.field] || 0) + 1;
}
const totals = Object.fromEntries(CATS.map(c => [c, entries.filter(e => e.category === c).length]));
const apply = entries.filter(e => e.category === "fdb_verified_differs").sort((a, b) => b.priority - a.priority || a.prof.localeCompare(b.prof) || a.item - b.item);
const byProf = {};
for (const e of entries) (byProf[e.prof] ||= []).push(e);

fs.writeFileSync(OUT, JSON.stringify({
  generated: new Date().toISOString(), credit: fdbText.split(/\r?\n/)[0].replace(/^--\s*/, ""),
  ours: "profitmancer.html (Wowhead Forever snapshot)", known_ingame: KNOWN, totals, orangeAlreadyMatchesFdb: orangeMatches, summary,
  applyTop: apply.slice(0, 40).map(e => `${e.prof} ${e.item} ${e.name}: ${e.field} ${e.ours} -> ${e.fdb} (p${e.priority})`),
  entries: byProf, addonMirror: addon, unmatchedOurs: unOurs, unmatchedFdb: unFdb,
}, null, 1) + "\n");

console.log("totals", totals, "orange already = FDB", orangeMatches, "addon mirror issues", addon.length);
console.log(apply.slice(0, 40).map(e => `${e.prof} ${e.item} ${e.name}: ${e.field} ${e.ours} -> ${e.fdb} p${e.priority}${e.yellowFallback ? " YF" : ""}${e.oursIsClassic ? " CL" : ""}${e.fdbSaysChanged ? " CH" : ""}`).join("\n"));
console.table(Object.fromEntries(Object.entries(summary).map(([p, s]) => [p, { ...s, byField: JSON.stringify(s.byField) }])));
