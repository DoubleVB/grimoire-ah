// Download the ForeverDB addon data files used by build-sources.mjs into data/foreverdb/.
// Usage: node scripts/fetch-foreverdb.mjs
// Only the addon manifest and the files listed in WANTED are requested (1 request per second), each checked
// against the size and SHA-256 of the manifest. The files are data from ForeverDB.net (https://foreverdb.net),
// GPL-3.0 with an attribution term: they are parsed, never executed.
import fs from "node:fs";
import path from "node:path";
import crypto from "node:crypto";
import { fileURLToPath } from "node:url";
import { setTimeout as sleep } from "node:timers/promises";

const OUT = path.join(path.resolve(path.dirname(fileURLToPath(import.meta.url)), ".."), "data", "foreverdb");
const SITE = "https://foreverdb.net/";
const MANIFEST = SITE + "downloads/addon-manifest.json";
const WANTED = ["Data/Recipes.lua", "Data/NPCs.lua", "Data/Items.lua", "Data/Atlas.lua"];
const MAX_BYTES = 20e6;

let last = 0;
async function get(url) {
  await sleep(Math.max(0, last + 1000 - Date.now()));
  last = Date.now();
  const res = await fetch(url, { headers: { "User-Agent": "addon-data-client" }, redirect: "error", signal: AbortSignal.timeout(60000) });
  if (!res.ok) throw new Error(`HTTP ${res.status} for ${url}`);
  const body = Buffer.from(await res.arrayBuffer());
  if (body.length > MAX_BYTES) throw new Error("response too large: " + url);
  return body;
}

const manifestBody = await get(MANIFEST);
const manifest = JSON.parse(manifestBody.toString("utf8"));
// download and verify everything first, so that a failure leaves the previous files untouched
const files = [];
for (const wanted of WANTED) {
  const f = (manifest.data?.files || []).find(f => f.path === wanted);
  if (!f) throw new Error("not in the manifest: " + wanted);
  const url = new URL(f.url, SITE);
  if (url.origin !== new URL(SITE).origin || !url.pathname.startsWith("/downloads/")) throw new Error("unexpected download address: " + f.url);
  const body = await get(url.href);
  const sha = crypto.createHash("sha256").update(body).digest("hex");
  if (body.length !== f.bytes || sha !== String(f.sha256).toLowerCase()) throw new Error("size or SHA-256 mismatch: " + wanted);
  files.push([path.posix.basename(wanted), body]); // name taken from WANTED, never from the manifest
}
fs.mkdirSync(OUT, { recursive: true });
for (const [name, body] of [...files, ["manifest.json", manifestBody]]) {
  const target = path.join(OUT, name);
  fs.writeFileSync(target + ".tmp", body);
  fs.renameSync(target + ".tmp", target);
}
console.log("ForeverDB data", manifest.data.version, "-", files.map(([n, b]) => `${n} ${(b.length / 1024).toFixed(0)} KB`).join(", "));
