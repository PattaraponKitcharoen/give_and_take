// One-off (safe to re-run): deletes photos in Storage that no document
// points at any more. They piled up because, before listingPhotos.js and the
// account.js fix of 2026-12-13, deleting a listing never removed its photos
// and deleting an account removed only each listing's first photo. Old
// profile photos replaced by a new one are swept up too.
//
// A file is kept when any string anywhere in Firestore points at it
// (listings, users, public profiles, reviews, report evidence, chats, ...),
// or when it was uploaded in the last 24 hours (a listing may still be
// being created or edited). If any collection can't be read, nothing is
// deleted.
//
// Uses the Firebase CLI's login (project owner), so it bypasses security
// rules — run deliberately.
//
//   node functions/scripts/cleanupOrphanPhotos.js            # dry run: lists what would go
//   node functions/scripts/cleanupOrphanPhotos.js --delete   # deletes
const fs = require("fs");
const os = require("os");
const path = require("path");
const { execSync } = require("child_process");

const PROJECT = "give-and-take-4d7d2";
const BUCKET = "give-and-take-4d7d2.firebasestorage.app";
const ROOT = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;
const DELETE = process.argv.includes("--delete");
const PREFIXES = ["listing_images/", "profile_images/"];
const GRACE_MS = 24 * 60 * 60 * 1000;
// Every collection the app and functions write (top-level or nested, e.g.
// chat_rooms/*/messages). listing_vectors only holds embeddings: skipped.
const COLLECTIONS = [
  "listings", "users", "public_profiles", "reviews", "reports", "offers", "chat_rooms",
  "messages", "transactions", "wallet_transactions", "wants", "matches", "admin_actions",
  "deleted_accounts",
];

execSync("firebase projects:list", { stdio: "ignore" }); // refresh CLI token
const token = JSON.parse(fs.readFileSync(path.join(os.homedir(), ".config/configstore/firebase-tools.json"), "utf8")).tokens.access_token;
const api = async (url, opts = {}) => {
  const res = await fetch(url, { ...opts, headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" } });
  if (res.status === 204) return {};
  const json = await res.json();
  if (!res.ok) throw new Error(`${res.status} ${JSON.stringify(json)}`);
  return json;
};

/** Same parsing as storagePathOf in functions/account.js. */
function storagePathOf(url) {
  const m = /\/o\/([^?]+)/.exec(url || "");
  return m && /firebasestorage\.googleapis\.com/.test(url) ? decodeURIComponent(m[1]) : null;
}

/** Collects Storage paths from every string inside a Firestore REST value. */
function collect(value, out) {
  if (!value || typeof value !== "object") return;
  if (typeof value.stringValue === "string") {
    const p = storagePathOf(value.stringValue);
    if (p) out.add(p);
    return;
  }
  if (value.mapValue) for (const v of Object.values(value.mapValue.fields || {})) collect(v, out);
  if (value.arrayValue) for (const v of value.arrayValue.values || []) collect(v, out);
}

/** All documents of a collection id, at any depth, a page at a time. */
async function scanGroup(collectionId, out) {
  let count = 0;
  let after = null;
  for (;;) {
    const structuredQuery = {
      from: [{ collectionId, allDescendants: true }],
      orderBy: [{ field: { fieldPath: "__name__" } }],
      limit: 300,
      ...(after ? { startAt: { values: [{ referenceValue: after }], before: false } } : {}),
    };
    const rows = await api(`${ROOT}:runQuery`, { method: "POST", body: JSON.stringify({ structuredQuery }) });
    const docs = rows.map((r) => r.document).filter(Boolean);
    for (const d of docs) for (const v of Object.values(d.fields || {})) collect({ mapValue: { fields: { v } } }, out);
    count += docs.length;
    if (docs.length < 300) return count;
    after = docs[docs.length - 1].name;
  }
}

async function listFiles(prefix) {
  const files = [];
  let pageToken = "";
  do {
    const page = await api(`https://storage.googleapis.com/storage/v1/b/${BUCKET}/o?prefix=${encodeURIComponent(prefix)}` +
      `&fields=items(name,timeCreated,size),nextPageToken${pageToken ? `&pageToken=${pageToken}` : ""}`);
    files.push(...(page.items || []));
    pageToken = page.nextPageToken || "";
  } while (pageToken);
  return files;
}

(async () => {
  const used = new Set();
  for (const c of COLLECTIONS) {
    const n = await scanGroup(c, used); // throws on any error: nothing gets deleted
    console.log(`scanned ${c}: ${n} documents`);
  }
  console.log(`${used.size} photos are in use\n`);

  const now = Date.now();
  let orphans = 0;
  let bytes = 0;
  let recent = 0;
  for (const prefix of PREFIXES) {
    const files = await listFiles(prefix);
    for (const f of files) {
      if (used.has(f.name)) continue;
      if (now - Date.parse(f.timeCreated) < GRACE_MS) { recent++; continue; }
      orphans++;
      bytes += Number(f.size) || 0;
      console.log(`${DELETE ? "delete" : "would delete"} ${f.name} (${f.timeCreated.slice(0, 10)})`);
      if (DELETE) {
        await api(`https://storage.googleapis.com/storage/v1/b/${BUCKET}/o/${encodeURIComponent(f.name)}`, { method: "DELETE" });
      }
    }
    console.log(`${prefix}: ${files.length} files`);
  }
  console.log(`\n${orphans} unused photos (${(bytes / 1024 / 1024).toFixed(1)} MB)${DELETE ? " deleted" : " — dry run, add --delete to remove them"}` +
    (recent ? `; ${recent} unused but uploaded in the last 24 h, kept` : ""));
})().catch((e) => {
  console.error(`cleanupOrphanPhotos stopped, nothing more deleted: ${e.message}`);
  process.exit(1);
});
