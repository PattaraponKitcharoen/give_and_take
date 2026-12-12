// Offline test of the AI listing check (functions/listingScan.js): fake Gemini, fake photo downloads.
// Run from the project root:  node functions/test/listingScan.offline.test.js
const Module = require("module");
const path = require("path");

let store = {};
let calls = [];
let answer = { verdict: "normal", reason: "ของทั่วไป" };
let failModel = false;
let onAsk = null;

const docRef = (p) => ({
  path: p,
  get: async () => ({ exists: p in store, data: () => store[p] }),
  update: async (d) => { store[p] = { ...store[p], ...d }; },
});
const fakeGenAI = class {
  constructor() {
    this.interactions = {
      create: async (req) => {
        calls.push(req);
        if (onAsk) onAsk();
        if (failModel) throw new Error("429 quota");
        return { output_text: JSON.stringify(answer) };
      },
    };
  }
};
global.fetch = async (url) => ({
  ok: !url.includes("broken"),
  status: url.includes("broken") ? 404 : 200,
  headers: { get: () => (url.includes("pdf") ? "application/pdf" : "image/jpeg") },
  arrayBuffer: async () => Buffer.from("img:" + url),
});

const orig = Module._load;
Module._load = function (req, ...a) {
  if (req === "firebase-functions/v2/firestore") return { onDocumentWritten: (_o, f) => f };
  if (req === "firebase-functions/params") return { defineSecret: () => ({ value: () => "KEY" }) };
  if (req === "firebase-functions/logger") return { error() {}, warn() {}, info() {} };
  if (req === "@google/genai") return { GoogleGenAI: fakeGenAI };
  if (req === "firebase-admin/firestore") return { FieldValue: { serverTimestamp: () => "TS" } };
  return orig.call(this, req, ...a);
};
const m = require(path.join(__dirname, "..", "listingScan.js"));
const { fingerprintOf, needsScan } = m._internal;

const write = (id, data) => {
  const p = `listings/${id}`;
  if (data) store[p] = data; else delete store[p];
  return m.onListingWrittenForScan({
    params: { listingId: id },
    data: { after: { exists: !!data, data: () => data, ref: docRef(p) } },
  });
};
let fail = 0;
const check = (name, ok, detail) => { if (!ok) fail++; console.log((ok ? "PASS" : "FAIL") + "  " + name + (ok ? "" : "   <-- " + detail)); };

(async () => {
  const base = {
    owner_id: "A", status: "active", title: "หูฟัง", description: "ใช้น้อย", category: "อุปกรณ์ไอที & แก็ดเจ็ต",
    thumbnail_url: "https://x/thumb", images: [{ url: "https://x/1" }, { url: "https://x/2" }, "https://x/3", { url: "https://x/4" }],
  };

  await write("L1", { ...base });
  let r = store["listings/L1"].ai_review;
  check("SCAN-01 new listing is scanned and tagged", r && r.verdict === "normal" && r.reason === "ของทั่วไป" &&
    r.fingerprint === fingerprintOf(base) && r.scanned_at === "TS" && r.model === "gemini-3.6-flash", JSON.stringify(r));
  const imgs = calls[0].input.filter((i) => i.type === "image");
  check("SCAN-02 sends at most 3 photos, the photos not the thumbnail, plus the text",
    imgs.length === 3 && Buffer.from(imgs[0].data, "base64").toString() === "img:https://x/1" &&
    calls[0].input[0].text.includes("หูฟัง") && calls[0].input[0].text.includes("ใช้น้อย"), JSON.stringify(imgs.map((i) => i.mime_type)));

  calls = [];
  await write("L1", { ...store["listings/L1"] });
  check("SCAN-03 our own write (same content) doesn't scan again", calls.length === 0, String(calls.length));
  await write("L1", { ...store["listings/L1"], estimated_coins: 99, updated_at: 5 });
  check("SCAN-04 editing coins only doesn't scan again", calls.length === 0, String(calls.length));

  answer = { verdict: "suspicious", reason: "เห็นบุหรี่ไฟฟ้าในรูป" };
  await write("L1", { ...store["listings/L1"], title: "พอต" });
  r = store["listings/L1"].ai_review;
  check("SCAN-05 changing the title scans again", calls.length === 1 && r.verdict === "suspicious" && r.reason.includes("บุหรี่"), JSON.stringify(r));

  calls = [];
  await write("L1", { ...store["listings/L1"], images: [{ url: "https://x/9" }] });
  check("SCAN-06 changing the photos scans again", calls.length === 1, String(calls.length));

  calls = [];
  for (const status of ["in_progress", "completed", "banned"]) await write(`S_${status}`, { ...base, status });
  check("SCAN-07 only active listings are scanned", calls.length === 0, String(calls.length));
  await write("GONE", null);
  check("SCAN-08 a deleted listing is ignored", calls.length === 0 && !("listings/GONE" in store), "");

  answer = { verdict: "illegal!!", reason: "" };
  await write("L2", { ...base, title: "อะไรก็ไม่รู้" });
  check("SCAN-09 an answer outside the 3 verdicts becomes unclear", store["listings/L2"].ai_review.verdict === "unclear", JSON.stringify(store["listings/L2"].ai_review));

  failModel = true; calls = [];
  await write("L3", { ...base, title: "กล่อง" });
  r = store["listings/L3"].ai_review;
  check("SCAN-10 AI down: tries both models, tags unclear + failed so an admin looks",
    calls.length === 2 && r.verdict === "unclear" && r.failed === true && r.fingerprint === fingerprintOf(store["listings/L3"]), JSON.stringify(r));
  failModel = false;

  answer = { verdict: "normal", reason: "ok" }; calls = [];
  await write("L4", { ...base, thumbnail_url: "", images: [{ url: "https://x/broken" }, { url: "https://x/doc.pdf" }, { url: "https://x/ok" }] });
  check("SCAN-11 a photo that won't load or isn't an image is skipped, the rest still go",
    calls[0].input.filter((i) => i.type === "image").length === 1 && store["listings/L4"].ai_review.verdict === "normal", "");

  calls = [];
  await write("L5", { owner_id: "A", status: "active", title: "หนังสือ", description: "" });
  check("SCAN-12 a listing without photos is checked on its text",
    calls.length === 1 && calls[0].input.length === 1 && calls[0].input[0].text.includes("ไม่มีรูป"), "");

  // Edited while the AI was answering: the stale result must not land.
  onAsk = () => { store["listings/L6"] = { ...store["listings/L6"], title: "แก้แล้ว" }; };
  await write("L6", { ...base, title: "เดิม" });
  onAsk = null;
  check("SCAN-13 a result for content that changed meanwhile is dropped", !store["listings/L6"].ai_review, JSON.stringify(store["listings/L6"].ai_review));

  check("SCAN-14 needsScan: admin-cleared flag stays cleared until the content changes",
    !needsScan({ ...base, ai_review: { verdict: "normal", previous_verdict: "suspicious", fingerprint: fingerprintOf(base) } }) &&
    needsScan({ ...base, title: "ใหม่", ai_review: { verdict: "normal", fingerprint: fingerprintOf(base) } }), "");

  console.log(fail ? fail + " FAILED" : "ALL PASSED");
  process.exit(fail ? 1 : 0);
})();
