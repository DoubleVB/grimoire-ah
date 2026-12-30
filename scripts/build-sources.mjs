// Build addon/Profitmancer/Sources.lua (where each recipe comes from, for in-game display).
// Usage: node scripts/build-sources.mjs
// Main source: ForeverDB addon data in data/foreverdb/ (see scripts/fetch-foreverdb.mjs); without it, only the
// fallback data below is used. Fallbacks: data/recipe-sources.json, profitmancer.html and, optionally,
// data/recipe-npcs.json ({npc:{id:{n,a,z,x,y,f}}, sold:{recipeItemId:[npcId]}}).
// Recipe list: addon/Profitmancer/Static.lua.
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..");
const read = (...p) => fs.readFileSync(path.join(ROOT, ...p), "utf8");
const OUT = path.join(ROOT, "addon", "Profitmancer", "Sources.lua");
const CHUNK = 250; // entries per Lua function, to stay far from the per-function constant limit
const CREDIT = "Data from ForeverDB.net (https://foreverdb.net)";

// ---- fallback inputs ----
const html = read("profitmancer.html");
function pageConst(name) {
  const m = html.match(new RegExp("^const " + name + "\\s*=\\s*([\\[{].*?)\\r?$", "m"));
  if (!m) throw new Error("page const not found: " + name);
  let s = m[1]; const end = Math.max(s.lastIndexOf("};"), s.lastIndexOf("];"));
  if (end >= 0) s = s.slice(0, end + 1);
  try { return JSON.parse(s); } catch (e) { throw new Error("cannot parse page const " + name + ": " + e.message); }
}
const optionalConst = name => (new RegExp("^const " + name + "\\s*=", "m").test(html) ? pageConst(name) : {});
const DATA = pageConst("DATA"), COOK = pageConst("COOK"), PROFX = pageConst("PROFX");
const RITEMS = pageConst("RITEMS"), FLIP_NPC = pageConst("FLIP_NPC"), FLIP_SRC = pageConst("FLIP_SRC");
const RVEND = optionalConst("RVEND"), FLIP_BUY = optionalConst("FLIP_BUY"), ZONES = pageConst("ZONES");
const REC_SRC = JSON.parse(read("data", "recipe-sources.json")).REC_SRC;
const hasExtra = fs.existsSync(path.join(ROOT, "data", "recipe-npcs.json"));
const EXTRA = hasExtra ? JSON.parse(read("data", "recipe-npcs.json")) : {};
// enchanting spells of the page, [spell, name, skill, [orange, yellow, green, grey], ...]: skill fallback
const enchMatch = /\bENCH_SPELLS\s*=\s*(\[.*?\])\s*;\s*(?:\r?$|(?:const|let|var)\b|\/\/)/m.exec(html);
let ENCH = new Map();
try { ENCH = new Map(JSON.parse(enchMatch[1]).map(e => [e[0], e])); } catch { console.log("warning: ENCH_SPELLS not readable"); }

// ---- ForeverDB data: Lua files read as literals only, never executed ----
function parseLuaData(text) {
  let p = 0;
  const fail = m => { throw new Error(`${m} at offset ${p}: ${text.slice(p, p + 40)}`); };
  const SKIP = /(?:\s+|--\[\[[\s\S]*?\]\]|--[^\n]*)*/y, NUM = /-?(?:0x[0-9a-fA-F]+|\d+(?:\.\d*)?(?:[eE][+-]?\d+)?|\.\d+)/y, NAME = /[A-Za-z_]\w*/y;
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
const FDB_FILES = ["Recipes", "NPCs", "Items", "Atlas"];
const hasFdb = FDB_FILES.every(f => fs.existsSync(path.join(ROOT, "data", "foreverdb", f + ".lua")));
const fdbText = hasFdb ? Object.fromEntries(FDB_FILES.map(f => [f, read("data", "foreverdb", f + ".lua")])) : {};
const [FR, FN, FI, FA] = FDB_FILES.map(f => (hasFdb ? parseLuaData(fdbText[f]) : {}));
let dataLine;
if (hasFdb) {
  dataLine = fdbText.Recipes.split(/\r?\n/)[0];
  if (!dataLine.startsWith("-- Data: ForeverDB.net (https://foreverdb.net)")) throw new Error("ForeverDB credit line not found in Recipes.lua");
  if (!FR.recipes || !FR.recipeInfo || !FR.names || !FN.npcs || !FN.sold || !FI.items || !FI.repRanks || !FA.atlasData?.zones) throw new Error("unexpected ForeverDB data layout");
}
const MAPNAME = new Map((FA.atlasData?.zones || []).map(z => [z[0], z[1]]));
const PCODE = { Alchemy: "alch", Cooking: "cook", Blacksmithing: "bs", Leatherworking: "lw", Tailoring: "tail", Engineering: "eng", Enchanting: "ench", Mining: "mine", "First Aid": "fa" };

const sig = r => r.map(([i, q]) => i + "x" + q).sort().join(",");
const reagents = s => String(s || "").split(",").filter(Boolean).map(x => x.split(":").map(Number));
const FDB = [], skippedProf = {};
for (const [prof, list] of Object.entries(FR.recipes || {})) {
  if (!PCODE[prof]) { skippedProf[prof] = list.length; continue; }
  for (const r of list) {
    const info = FR.recipeInfo[r[0]] || {}, learned = String(r[9] || "");
    const li = /^i(\d+)$/.exec(learned);
    FDB.push({ prof: PCODE[prof], spell: r[0], name: r[1], skill: r[2], lv: [r[2], r[3], r[4], r[5]], item: r[6], qty: r[7], reag: reagents(r[8]),
      classic: info.w ? sig(reagents(info.w)) : null, learned, ri: li ? +li[1] : null, info });
  }
}
FDB.sort((a, b) => a.prof.localeCompare(b.prof) || a.spell - b.spell);

// ---- site recipes, keys computed exactly like keyOf in build-recipes.mjs ----
const seen = {}, SITE = [];
function addSite(prof, list) {
  for (const row of list) {
    const id = row[0], sk = prof + id; seen[sk] = (seen[sk] || 0) + 1;
    const base = prof === "alch" ? String(id) : prof === "cook" ? "c" + id : prof + id;
    SITE.push({ prof, id, skill: row[3], sig: sig(row[5]), key: seen[sk] > 1 ? `${base}-${seen[sk]}` : base });
  }
}
addSite("alch", DATA.rec); addSite("cook", COOK.rec);
for (const [p, l] of Object.entries(PROFX.rec)) addSite(p, l);

// ---- addon recipes (Static.lua), matched to site recipes ----
const recBlock = /^rec=\{\r?\n([\s\S]*?)^\},?\r?$/m.exec(read("addon", "Profitmancer", "Static.lua"));
if (!recBlock) throw new Error("rec table not found in Static.lua");
const staticItems = new Set();
const STATIC = recBlock[1].split(/\r?\n/).filter(Boolean).map(line => {
  const m = /^\{(\d+),"([^"]+)",(\d+),[\d.]+,\{(.*)\}\},?$/.exec(line);
  if (!m) throw new Error("unexpected Static.rec line: " + line);
  const reag = [...m[4].matchAll(/\{(\d+),(\d+)\}/g)].map(a => [+a[1], +a[2]]);
  staticItems.add(+m[1]); for (const [i] of reag) staticItems.add(i);
  return { id: +m[1], prof: m[2], skill: +m[3], sig: sig(reag) };
});
// one to one matching, best evidence first
function match(rows, pool, tests, field) {
  const used = new Set();
  for (const test of tests) for (const r of rows) {
    if (r[field]) continue;
    const c = (pool.get(r.prof + ":" + r.id) || []).find(c => !used.has(c) && test(r, c));
    if (c) { r[field] = c; used.add(c); }
  }
  return used;
}
const group = (list, key) => { const m = new Map(); for (const x of list) { const k = key(x); if (!m.has(k)) m.set(k, []); m.get(k).push(x); } return m; };
const used = match(STATIC, group(SITE, s => s.prof + ":" + s.id),
  [(r, s) => s.sig === r.sig && s.skill === r.skill, (r, s) => s.sig === r.sig, (r, s) => s.skill === r.skill], "site");
const nth = {};
for (const r of STATIC) { const k = r.prof + ":" + r.id; nth[k] = (nth[k] || 0) + 1; r.key = nth[k] > 1 ? `${k}#${nth[k]}` : k; }
const sameReag = (r, f) => sig(f.reag) === r.sig || f.classic === r.sig;
const usedFdb = match(STATIC, group(FDB.filter(f => f.item), f => f.prof + ":" + f.item),
  [(r, f) => sameReag(r, f) && f.skill === r.skill, sameReag, (r, f) => f.skill === r.skill, () => true], "fdb");

// ---- ForeverDB recipes the addon does not have ----
const staticMade = new Set(STATIC.map(r => r.prof + ":" + r.id));
const extraKeys = new Set(), EXTRAS = [];
const speculative = new Set();
let variants = 0;
for (const f of FDB) {
  if (usedFdb.has(f)) continue;
  if (f.item && staticMade.has(f.prof + ":" + f.item)) { variants++; continue; } // same product as an addon recipe: no duplicate
  const key = `${f.prof}:s${f.spell}`;
  if (extraKeys.has(key)) continue;
  if (f.info.sp) { speculative.add(key); continue; } // ForeverDB doubts it is in the game
  extraKeys.add(key);
  EXTRAS.push({ prof: f.prof, id: f.item || null, skill: f.skill, key, fdb: f });
}

// ---- recipe item: ForeverDB's, else matched by name within the same profession ----
const RPROF = { alch: "alchemy", cook: "cooking", bs: "blacksmithing", lw: "leatherworking", tail: "tailoring", eng: "engineering", ench: "enchanting", mine: "mining", fa: "first-aid" };
const PREFIX = /^(?:Recipe|Pattern|Plans|Schematic|Formula|Design|Manual|Guide|Blueprint|Technique)\s*:\s*/i;
const normName = s => String(s || "").toLowerCase().replace(/['’]s\b/g, "").replace(/[^a-z0-9]/g, "");
const ITEMS = { ...DATA.items, ...COOK.items, ...PROFX.items };
const byName = new Map();
for (const [iid, [name, , , prof]] of Object.entries(RITEMS)) {
  if (!PREFIX.test(name)) continue;
  const k = prof + "|" + normName(name.replace(PREFIX, ""));
  if (!byName.has(k)) byName.set(k, []);
  byName.get(k).push(+iid);
}
let ambiguous = 0;
function riByName(rows, nameOf) {
  for (const [k, list] of group(rows.filter(r => normName(nameOf(r))), r => RPROF[r.prof] + "|" + normName(nameOf(r)))) {
    const cands = byName.get(k);
    if (!cands) continue;
    if (cands.length === 1 && list.length === 1) { list[0].nameRi = cands[0]; continue; }
    // several recipes or recipe items share the name: only a one-to-one skill match is accepted
    for (const r of list) {
      const c = cands.filter(i => RITEMS[i][1] === r.skill);
      if (c.length === 1 && list.filter(o => o.skill === r.skill).length === 1) r.nameRi = c[0]; else if (!r.fdb?.ri) ambiguous++;
    }
  }
}
riByName(STATIC, r => ITEMS[r.id] && ITEMS[r.id][0]);
riByName(EXTRAS, r => r.fdb.name);
const ALL = [...STATIC, ...EXTRAS];
const stat = { riConflict: 0, price: new Set(), trainerPrice: 0, rep: 0, favorNoPrice: new Set(), unknownOldPrice: new Set(), vendorsNotInFdb: new Set(), learnedTrainerAdded: 0 };
for (const r of ALL) {
  r.ri = r.fdb?.ri ?? r.nameRi;
  if (r.fdb?.ri && r.nameRi && r.fdb.ri !== r.nameRi) stat.riConflict++;
}

// ---- NPCs: ForeverDB (map position), else recipe-npcs.json, else the page; coordinates are never mixed ----
const FAC = { A: "A", H: "H", N: "AH", AH: "AH" };
const clean = o => Object.fromEntries(Object.entries(o).filter(([, v]) => v != null && v !== ""));
const NPC = new Map();
for (const [id, [n, a, x, y, f]] of Object.entries(FLIP_NPC)) {
  const coords = x != null && y != null;
  NPC.set(+id, clean({ n, a: a || null, z: ZONES[a], x: coords ? x : null, y: coords ? y : null, f: FAC[f] }));
}
for (const [id, e] of Object.entries(EXTRA.npc || {})) {
  const cur = NPC.get(+id) || {};
  const coords = e.x != null && e.y != null;
  const ex = clean({ n: e.n, a: e.a || null, z: e.z || ZONES[e.a], x: coords ? e.x : null, y: coords ? e.y : null, f: FAC[e.f] });
  let merged;
  if (coords) {
    merged = { ...cur, ...ex };
    if (ex.a && ex.a !== cur.a && !ex.z) delete merged.z; // never keep the zone name of another area
  } else merged = { ...ex, ...cur };
  if (merged.n) NPC.set(+id, merged);
}
const OLD_NPC = new Map(NPC);
// uiMapID of the maps that belong to one faction: capital cities and starting zones (never contested or neutral zones)
const HOME = {
  1453: "A", 1455: "A", 1457: "A", 1426: "A", 1429: "A", 1438: "A", // Stormwind, Ironforge, Darnassus, Dun Morogh, Elwynn, Teldrassil
  1454: "H", 1456: "H", 1458: "H", 1411: "H", 1412: "H", 1420: "H", // Orgrimmar, Thunder Bluff, Undercity, Durotar, Mulgore, Tirisfal
};
// the Darkmoon Faire is neutral wherever it stands
const NEUTRAL_TITLE = /Darkmoon/;
for (const [id, [n, title, m, x, y, side]] of Object.entries(FN.npcs || {})) {
  const cur = NPC.get(+id);
  // an empty side says nothing: a faction's own map tells it, else the page, else no faction at all
  const f = side === "" ? (!NEUTRAL_TITLE.test(title) && HOME[m]) || FAC[FLIP_NPC[id]?.[4]] : FAC[side];
  if (m && (x || y)) NPC.set(+id, clean({ n, z: MAPNAME.get(m), m, x, y, f }));
  else NPC.set(+id, clean({ ...cur, n: cur?.n || n, f: side === "" ? f : f || cur?.f }));
}
const idsByName = group([...NPC.keys()].sort((a, b) => a - b), id => NPC.get(id).n.trim().toLowerCase());

// ---- sources ----
const unknownIds = new Set();
// ForeverDB stock: recipe item -> Map(npc -> price in copper, 0 when it is not sold for money)
function fdbSold(ri) {
  const out = new Map(), l = (ri != null && FN.sold?.[ri]) || [];
  for (let i = 0; i + 3 < l.length; i += 4) out.set(l[i], l[i + 1]);
  return out;
}
function oldSold(ri) {
  const ids = new Set();
  if (ri == null) return ids;
  for (const i of (EXTRA.sold || {})[ri] || []) ids.add(+i);
  for (const [i] of FLIP_SRC[ri] || []) ids.add(+i);
  for (const [i] of RVEND[ri] || []) ids.add(+i);
  return ids;
}
const soldBy = ri => [...new Set([...fdbSold(ri).keys(), ...oldSold(ri)])].sort((a, b) => a - b).filter(i => NPC.has(i) || (unknownIds.add(i), false));
// facts ForeverDB attaches to an item: r<faction>~<rank>, v<count>~<vendor>~<zone>, d<source>~..., q<quest>~...
function itemFacts(ri) {
  const out = {};
  for (const part of String((ri != null && FI.items?.[ri]) || "").split("|")) if ("rvdq".includes(part[0]) && part.includes("~")) out[part[0]] = part.slice(1).split("~");
  return out;
}
const priceOf = ri => (ri == null ? undefined : (RITEMS[ri] && RITEMS[ri][4]) || FLIP_BUY[ri] || undefined);
const only = list => { const u = [...new Set(list.map(v => JSON.stringify(v)))]; return u.length === 1 ? JSON.parse(u[0]) : undefined; };

function vendorsOf(entries, ri, favor) {
  const out = new Map(); // npc id or text key -> entry
  const stock = fdbSold(ri), facts = itemFacts(ri);
  // cost / reputation shared by all vendors of this recipe, used when a vendor has no value of its own
  const oldCost = only(entries.filter(e => e.cost).map(e => e.cost)) ?? priceOf(ri);
  const cost = only([...stock.values()].filter(Boolean)) ?? oldCost;
  const oldRep = only(entries.filter(e => e.rep).map(e => e.rep));
  const fdbRep = facts.r ? { faction: facts.r[0], rank: FI.repRanks[+facts.r[1]] } /* standing counted from 0 */ : undefined;
  if (fdbRep && entries.some(e => e.rep && (e.rep.rank !== fdbRep.rank || (e.rep.faction && e.rep.faction !== fdbRep.faction)))) stat.rep++;
  // favor: Merchant's Favor cost of this vendor (true when ForeverDB gives no amount), instead of a money price
  const entry = (head, own, e, fav) => {
    const r = fdbRep || (e && e.rep) || oldRep;
    return clean({ t: "vendor", ...head, c: fav ? null : own || (e && e.cost) || cost, fav, rank: r && r.rank, fac: r && r.faction });
  };
  const put = (v, e) => {
    const own = stock.get(v);
    const old = (e && e.cost) || oldCost;
    if (own && old && old !== own) stat.price.add(ri + ":" + v);
    // listed by ForeverDB without a money price on a Merchant's Favor recipe: it is not sold for money
    const fav = favor && stock.has(v) && !own ? (favor > 0 ? favor : true) : null;
    if (stock.has(v) && !own && (old || cost)) (fav ? stat.favorNoPrice : stat.unknownOldPrice).add(ri + ":" + v);
    if (stock.size && !stock.has(v)) stat.vendorsNotInFdb.add(ri + ":" + v);
    out.set(v, entry({ v }, own, e, fav));
  };
  const ids = soldBy(ri);
  for (const id of ids) put(id);
  const named = e => {
    const all = idsByName.get(e.npc.trim().toLowerCase()) || [];
    const inZone = list => list.filter(i => e.zone && NPC.get(i).z === e.zone);
    let found = all.filter(i => ids.includes(i));
    if (inZone(found).length) found = inZone(found);
    else if (!found.length) found = inZone(all).length ? inZone(all) : all.filter(i => !e.zone || !NPC.get(i).z); // never a namesake from another zone
    if (found.length) for (const i of found) put(i, e);
    else out.set("n:" + e.npc + "|" + (e.zone || ""), entry({ z: e.zone, n: e.npc }, 0, e));
  };
  for (const e of entries) if (e.npc) named(e);
  if (!out.size && facts.v && facts.v[1]) named({ npc: facts.v[1], zone: facts.v[2], cost: oldCost });
  // vendor entries without a name only matter when no vendor could be identified
  if (!out.size) for (const e of entries) {
    const v = entry({ z: e.zone }, 0, e);
    out.set(JSON.stringify(v), v);
  }
  return [...out.values()];
}
function sourcesOf(r) {
  const list = (r.site && REC_SRC[r.site.key]) || [];
  const f = r.fdb, info = f?.info || {}, facts = itemFacts(r.ri);
  const vendors = list.filter(e => e.t === "vendor");
  const expanded = vendors.length || soldBy(r.ri).length || facts.v ? vendorsOf(vendors, r.ri, info.fav) : [];
  const out = []; let placed = false;
  for (const e of list) {
    if (e.t === "vendor") { if (!placed) out.push(...expanded); placed = true; }
    else if (e.t === "trainer") out.push(clean({ t: "trainer", c: e.cost }));
    else if (e.t === "drop") out.push(clean({ t: "drop", n: e.npc, z: e.zone, boss: e.boss || null }));
    else if (e.t === "quest") out.push(clean({ t: "quest", q: e.name, z: e.zone }));
    else if (e.t === "other") out.push({ t: "other" });
  }
  if (!placed) out.push(...expanded);
  if (f) {
    // trainer: ForeverDB's price wins
    let trainers = out.filter(e => e.t === "trainer");
    if (!trainers.length && f.learned === "t") { const e = { t: "trainer" }; out.unshift(e); trainers = [e]; if (list.length) stat.learnedTrainerAdded++; }
    if (info.tc) for (const e of trainers) { if (e.c && e.c !== info.tc) stat.trainerPrice++; e.c = info.tc; }
  }
  // drops and quests: add the names ForeverDB knows; a bare entry gives way to a named one
  const addNamed = (type, field, names) => {
    for (const name of names) {
      if (!name || /^NPC \d+$/.test(name) || out.some(e => e.t === type && e[field] === name)) continue;
      const bare = out.findIndex(e => e.t === type && Object.keys(e).length === 1);
      if (bare >= 0) out.splice(bare, 1, { t: type, [field]: name }); else out.push({ t: type, [field]: name });
    }
  };
  // ForeverDB appends drop chances to some names ("Oggleflint 0.07%")
  const drops = (info.dr ? info.dr.split(", ") : facts.d ? [facts.d[0]] : []).map(n => n.replace(/\s+\d+(?:\.\d+)?%$/, ""));
  // ForeverDB joins several quests with ", ", sometimes repeating a name or using "Quest <id>" for an unnamed one
  const questName = s => { const p = [...new Set(String(s).split(", ").map(x => x.trim()).filter(Boolean))], named = p.filter(x => !/^Quest \d+$/.test(x)); return (named.length ? named : p).join(", "); };
  const quests = (info.q ? [info.q] : facts.q ? [facts.q[0]] : []).map(questName);
  const world = drops.filter(n => /^world drop\b/i.test(n));
  addNamed("drop", "n", drops.filter(n => !world.includes(n)));
  if (world.length && !out.some(e => e.t === "drop" && Object.keys(e).length === 1)) out.push({ t: "drop" }); // bare entry = world drop
  addNamed("quest", "q", quests);
  if (!out.length && f?.learned === "a") out.push({ t: "other" }); // learned automatically with the profession
  const dedup = [...new Map(out.map(e => [JSON.stringify(e), e])).values()];
  return dedup.length ? dedup : [{ t: "unknown" }];
}

// ---- extra recipes and their item names ----
let enchSkill = 0;
const extraList = EXTRAS.map(({ prof, id, key, fdb: f }) => {
  let sk = f.skill, lv = f.lv;
  const page = !sk && prof === "ench" ? ENCH.get(f.spell) : null;
  if (page && page[2]) { sk = page[2]; lv = [sk, ...f.lv.slice(1)]; enchSkill++; }
  // without a skill (sk = 0) the addon ignores the levels: leave lv out
  return clean({ k: key, p: prof, s: f.spell, n: f.name, sk, lv: sk ? lv : null, item: id, q: f.qty || 1, r: f.reag });
});
const itemNames = new Map(), unnamed = new Set();
for (const x of extraList) for (const [id] of x.r) { // the addon reads these names for reagents only
  if (!id || staticItems.has(id)) continue;
  const n = FR.names[id] || FN.soldNames?.[id] || ITEMS[id]?.[0];
  if (n) itemNames.set(id, n); else unnamed.add(id);
}

// ---- profession trainers: ForeverDB's lists, with the skill cap and the rank only when the title states them ----
const RANK_MAX = { Apprentice: 75, Journeyman: 150, Expert: 225, Artisan: 300 };
const RANK = { Junior: 1, Apprentice: 1, Journeyman: 2, Expert: 3, Artisan: 4, Master: 5 };
// "<rank> <job>" only: a specialisation ("Master Goblin Engineer") says nothing about the rank
const RANK_TITLE = /^(Junior|Apprentice|Journeyman|Expert|Artisan|Master) (?:(?:Alchemist|Blacksmith|Leatherworker|Leathercrafter|Leatherworking|Tailor|Engineer|Enchanter|Cook|Cooking|Miner|Mining|First Aid)(?: Trainer)?|Trainer)$/;
const trainers = new Map(), leftOut = [];
for (const [prof, code] of Object.entries(PCODE)) {
  const ids = new Set(FN.profTrainers?.[prof] || []);
  // trainers ForeverDB titles as such but does not list
  for (const [id, n] of Object.entries(FN.npcs || {})) if (n[1] === `Junior ${prof} Trainer`) ids.add(+id);
  const list = [];
  for (const v of [...ids].sort((a, b) => a - b)) {
    const raw = FN.npcs[v], npc = NPC.get(v);
    // no data, a placeholder name, or an untitled NPC that sells things (a supplier)
    if (!raw || !npc || /^NPC \d+$/.test(npc.n) || (!raw[1] && FN.npcSells?.[v])) { leftOut.push(code + ":" + v); continue; }
    const title = /^(Druid|Hunter|Mage|Paladin|Priest|Rogue|Shaman|Warlock|Warrior) Trainer$/.test(raw[1]) ? "" : raw[1]; // a class title is not this job's
    const rank = /^(Apprentice|Journeyman|Expert|Artisan) /.exec(title);
    const level = RANK_TITLE.exec(title);
    list.push(clean({ v, t: title, max: rank && RANK_MAX[rank[1]], rank: level && RANK[level[1]] }));
  }
  if (list.length) trainers.set(code, list);
}

// ---- Lua output ----
const luaStr = s => '"' + String(s).replace(/[\\"\x00-\x1f\x7f]/g, c => (c === "\\" || c === '"' ? "\\" + c : "\\" + String(c.charCodeAt(0)).padStart(3, "0"))) + '"';
function lua(v) {
  if (typeof v === "string") return luaStr(v);
  if (typeof v === "number") { if (!Number.isFinite(v)) throw new Error("bad number"); return String(v); }
  if (typeof v === "boolean") return String(v);
  if (Array.isArray(v)) return "{" + v.map(lua).join(",") + "}";
  return "{" + Object.entries(v).map(([k, x]) => k + "=" + lua(x)).join(",") + "}";
}
const recs = ALL.map(r => ({ r, src: sourcesOf(r) }));
const vendorIds = [...new Set(recs.flatMap(x => x.src).filter(e => e.v != null).map(e => e.v))];
const referenced = [...new Set([...vendorIds, ...[...trainers.values()].flat().map(e => e.v)])].sort((a, b) => a - b);
function chunks(table, lines) {
  const out = [];
  for (let i = 0; i < lines.length; i += CHUNK)
    out.push(";(function(t)", ...lines.slice(i, i + CHUNK), `end)(ProfitmancerSources.${table})`);
  return out;
}
const header = hasFdb ? [
  dataLine,
  "-- Profitmancer: where each recipe comes from. generated, do not edit (scripts/build-sources.mjs)",
  "-- This file holds data taken from ForeverDB.net, combined with Profitmancer's own data. It is distributed under the",
  "-- GNU General Public License version 3 (GPL-3.0), with ForeverDB's attribution term (section 7(b)), without any warranty.",
  "-- See ForeverDB-LICENSE.txt, ForeverDB-NOTICE.txt (upstream sources and their licences) and ForeverDB-COPYING.txt (GPL text).",
] : ["-- Profitmancer: where each recipe comes from. generated, do not edit (scripts/build-sources.mjs)"];
const text = [
  ...header,
  `ProfitmancerSources={v=1,${hasFdb ? "credit=" + luaStr(CREDIT) + "," : ""}npc={},rec={},extra={},itemNames={},trainers={}}`,
  ...chunks("npc", referenced.map(id => `t[${id}]=${lua(NPC.get(id))}`)),
  ...chunks("rec", recs.map(({ r, src }) => `t[${luaStr(r.key)}]=${lua(r.ri != null ? { ri: r.ri, src } : { src })}`)),
  ...chunks("extra", extraList.map((x, i) => `t[${i + 1}]=${lua(x)}`)),
  ...chunks("itemNames", [...itemNames].sort((a, b) => a[0] - b[0]).map(([id, n]) => `t[${id}]=${luaStr(n)}`)),
  ...chunks("trainers", [...trainers].sort((a, b) => a[0].localeCompare(b[0])).map(([code, list]) => `t[${luaStr(code)}]=${lua(list)}`)),
  "",
].join("\n");
fs.writeFileSync(OUT, text);

// ---- report ----
const addon = recs.slice(0, STATIC.length), extras = recs.slice(STATIC.length);
const hasCoords = e => e.v != null && NPC.get(e.v).x != null;
const line = (label, set) => {
  const count = f => set.filter(f).length;
  console.log(`${label}: ${set.length} | ri ${count(x => x.r.ri != null)} | vendor ${count(x => x.src.some(e => e.t === "vendor"))}` +
    ` | identified vendor ${count(x => x.src.some(e => e.v != null))} | vendor with position ${count(x => x.src.some(hasCoords))}` +
    ` | unknown only ${count(x => x.src[0].t === "unknown")}`);
};
console.log("ForeverDB:", hasFdb ? "used" : "absent", "| recipe-npcs.json:", hasExtra ? "used" : "absent");
line("addon recipes", addon);
if (hasFdb) line("extra recipes", extras);
console.log("unmatched addon/site:", STATIC.filter(r => !r.site).length + "/" + (SITE.length - used.size), "| ambiguous names left without ri:", ambiguous);
console.log("npcs referenced:", referenced.length, "| with position:", referenced.filter(i => NPC.get(i).x != null).length,
  "| on a ForeverDB map:", referenced.filter(i => NPC.get(i).m).length, "| without zone name:", referenced.filter(i => !NPC.get(i).z).length,
  "| vendor ids without NPC data:", unknownIds.size);
if (hasFdb) {
  console.log("addon recipes matched to ForeverDB:", STATIC.filter(r => r.fdb).length, "| ForeverDB recipes left out as same product:", variants,
    "| professions skipped:", JSON.stringify(skippedProf));
  console.log("extra per profession:", JSON.stringify(Object.fromEntries([...group(extraList, x => x.p)].map(([p, l]) => [p, l.length]))),
    "| unknown skill:", extraList.filter(x => !x.sk).length, "(filled from the page:", enchSkill + ")", "| speculative left out:", speculative.size, "| recipe item not in the client yet:", EXTRAS.filter(x => x.fdb.info.mi).length, "| item names:", itemNames.size, "| unnamed:", unnamed.size);
  const diff = { faction: 0, zone: 0, position: 0 };
  for (const id of referenced) {
    const a = OLD_NPC.get(id), b = NPC.get(id);
    if (!a || !b.m) continue;
    if (a.f && b.f && a.f !== b.f) diff.faction++;
    if (a.z && b.z && a.z !== b.z) diff.zone++;
    else if (a.x != null && Math.hypot(a.x - b.x, a.y - b.y) > 2) diff.position++;
  }
  console.log("conflicts (ForeverDB kept): ri", stat.riConflict, "| vendor price", stat.price.size, "| trainer price", stat.trainerPrice, "| reputation (recipes)", stat.rep,
    "| npc faction", diff.faction, "| npc zone", diff.zone, "| npc position >2", diff.position,
    "| money price dropped (Merchant's Favor)", stat.favorNoPrice.size);
  console.log("kept from older data: vendors ForeverDB does not list", stat.vendorsNotInFdb.size, "| old money price kept where ForeverDB has none (not Favor)", stat.unknownOldPrice.size,
    "| trainer entries added", stat.learnedTrainerAdded);
}
for (const [code, list] of [...trainers].sort((a, b) => a[0].localeCompare(b[0]))) {
  const by = f => list.filter(e => NPC.get(e.v).f === f).length;
  console.log(`trainers ${code}: ${list.length} | A ${by("A")} H ${by("H")} AH ${by("AH")} none ${by(undefined)} | with position ${list.filter(e => NPC.get(e.v).x != null).length} | with max ${list.filter(e => e.max).length} | with rank ${list.filter(e => e.rank).length}`);
}
if (hasFdb) console.log("trainers left out:", leftOut.join(" ") || "none");
console.log("size:", (Buffer.byteLength(text) / 1024).toFixed(1), "KB");
