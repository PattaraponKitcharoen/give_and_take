// Offline test of reports + admin moderation (functions/reports.js) against an in-memory fake Firestore.
// Run from the project root:  node functions/test/reports.offline.test.js
const Module = require("module");
const path = require("path");
class HttpsError extends Error { constructor(code, msg) { super(msg); this.code = code; } }

let store = {};
let pushes = [];
let auto = 0;
const ts = (ms) => ({ toMillis: () => ms });
const applyUpdate = (p, d) => {
  if (!(p in store)) throw new Error("missing " + p);
  const next = { ...store[p], ...d };
  for (const k of Object.keys(d)) if (d[k] === "DEL") delete next[k];
  store[p] = next;
};
const snapOf = (p) => ({ id: p.split("/").pop(), ref: ref(p), exists: p in store, data: () => store[p] });
const ref = (p) => ({
  path: p, id: p.split("/").pop(),
  get: async () => snapOf(p),
  update: async (d) => applyUpdate(p, d),
  delete: async () => { delete store[p]; },
  collection: (n) => col(p + "/" + n),
});
const query = (p, filters = [], order = null, lim = Infinity) => ({
  where: (f, op, v) => query(p, [...filters, [f, op, v]], order, lim),
  orderBy: (f, dir) => query(p, filters, [f, dir], lim),
  limit: (n) => query(p, filters, order, n),
  get: async () => {
    let keys = Object.keys(store)
      .filter((k) => k.startsWith(p + "/") && k.split("/").length === p.split("/").length + 1)
      .filter((k) => filters.every(([f, , v]) => store[k][f] === v));
    if (order) {
      const [f, dir] = order;
      keys.sort((a, b) => (store[a][f].toMillis() - store[b][f].toMillis()) * (dir === "desc" ? -1 : 1));
    }
    const docs = keys.slice(0, lim).map(snapOf);
    return { size: docs.length, empty: !docs.length, docs };
  },
});
const col = (p) => ({
  doc: (id) => ref(p + "/" + id),
  where: (...a) => query(p).where(...a),
  orderBy: (...a) => query(p).orderBy(...a),
  add: async (d) => { const k = `${p}/auto${++auto}`; store[k] = d; return ref(k); },
});
const db = {
  collection: (n) => col(n),
  batch: () => { const ops = []; return { update: (r, d) => ops.push(() => applyUpdate(r.path, d)), commit: async () => ops.forEach((o) => o()) }; },
};
const NOW = 1_800_000_000_000;
const adminMock = {
  initializeApp() {},
  firestore: Object.assign(() => db, {
    FieldValue: { serverTimestamp: () => "TS", delete: () => "DEL" },
    Timestamp: { now: () => ts(NOW), fromMillis: (ms) => ts(ms) },
  }),
  messaging: () => ({ send: async (m) => pushes.push(m) }),
  auth: () => ({
    getUser: async (uid) => { if (!authUsers[uid]) throw new Error("no user"); return authUsers[uid]; },
    updateUser: async (uid, d) => { authUsers[uid] = { ...authUsers[uid], ...d }; },
  }),
};
let authUsers = {};
let deleted = [];
let activeTrades = {};
let cancelled = [];
let filesDeleted = [];
const accountMock = {
  cancelPendingOffer: async (o, msg) => { cancelled.push([o.id, msg]); delete store[o.ref.path]; },
  deleteFiles: async (urls) => { filesDeleted.push(...urls.filter(Boolean).map((u) => (typeof u === "object" ? u.url : u))); },
  activeTradeCount: async (uid) => activeTrades[uid] || 0,
  deleteAccountCompletely: async (uid) => { deleted.push(uid); },
};
const orig = Module._load;
Module._load = function (req, ...a) {
  if (req === "firebase-admin") return adminMock;
  if (req === "firebase-admin/firestore") return adminMock.firestore;
  if (req === "firebase-functions/v2/firestore") return { onDocumentCreated: (_p, f) => f };
  if (req === "firebase-functions/v2/https") return { onCall: (a, b) => b || a, HttpsError };
  if (req === "firebase-functions/logger") return { error() {}, warn() {}, info() {} };
  // delete_account calls into account.js; its own tests cover what it deletes.
  if (req === "./account") return { _internal: accountMock };
  return orig.call(this, req, ...a);
};
const m = require(path.join(__dirname, "..", "reports.js"));

const created = (id) => m.onReportCreated({ params: { reportId: id }, data: snapOf(`reports/${id}`) });
const moderate = async (uid, data) => {
  try { return await m.adminModerate({ auth: uid ? { uid } : null, data }); } catch (e) { return { code: e.code }; }
};
let fail = 0;
const check = (name, ok, detail) => { if (!ok) fail++; console.log((ok ? "PASS" : "FAIL") + "  " + name + (ok ? "" : "   <-- " + detail)); };

(async () => {
  const seed = () => {
    store = {
      "users/ADMIN": { role: "admin", name: "Admin" },
      "users/A": { name: "Alice", fcm_token: "tA" },
      "users/B": { name: "Bob", fcm_token: "tB", bio: "hi" },
      "users/C": { name: "Cat", fcm_token: "tC" },
      "listings/LB": { owner_id: "B", status: "active", title: "iPhone ปลอม", description: "แท้ 100%", images: [{ url: "u1" }] },
      "listings/LB_busy": { owner_id: "B", status: "in_progress", title: "busy" },
      "chat_rooms/R": { members: ["A", "B"] },
    };
    for (let i = 0; i < 35; i++) {
      store[`chat_rooms/R/messages/m${i}`] = { sender_id: i % 2 ? "A" : "B", content: `msg ${i}`, type: "text", timestamp: ts(NOW + i) };
    }
    pushes = [];
  };
  const report = (id, d) => { store[`reports/${id}`] = { status: "open", reason: "x", detail: "", created_at: ts(NOW), ...d }; return created(id); };

  seed();
  await report("A_listing_LB", { reporter_id: "A", target_type: "listing", target_id: "LB", reason: "ของปลอม" });
  let r = store["reports/A_listing_LB"];
  check("REP-01 listing report gets owner + evidence copy",
    r.target_user_id === "B" && r.target_title === "iPhone ปลอม" && r.snapshot.description === "แท้ 100%" && r.snapshot.images[0] === "u1", JSON.stringify(r));

  await report("A_chat_R", { reporter_id: "A", target_type: "chat", target_id: "R", reason: "คุกคาม" });
  r = store["reports/A_chat_R"];
  const msgs = r.snapshot.messages;
  check("REP-02 chat report keeps the last 30 messages, oldest first, and names the other member",
    r.target_user_id === "B" && msgs.length === 30 && msgs[0].content === "msg 5" && msgs[29].content === "msg 34" &&
    r.snapshot.member_names.B === "Bob", `${r.target_user_id} ${msgs.length} ${msgs[0] && msgs[0].content}`);

  await report("C_user_B", { reporter_id: "C", target_type: "user", target_id: "B", reason: "โกง" });
  check("REP-03 user report copies the profile", store["reports/C_user_B"].snapshot.name === "Bob" && store["reports/C_user_B"].target_user_id === "B", "");

  await report("A_listing_GONE", { reporter_id: "A", target_type: "listing", target_id: "GONE" });
  check("REP-04 report on a deleted target is flagged", store["reports/A_listing_GONE"].target_missing === true, "");

  check("REP-05 non-admin can't moderate", (await moderate("A", { action: "dismiss", report: { type: "listing", id: "LB" } })).code === "permission-denied", "");
  check("REP-06 ban needs a reason", (await moderate("ADMIN", { action: "ban_listing", listingId: "LB" })).code === "invalid-argument", "");
  check("REP-07 can't ban a listing that's mid-deal", (await moderate("ADMIN", { action: "ban_listing", listingId: "LB_busy", reason: "x" })).code === "failed-precondition", "");

  pushes = [];
  let out = await moderate("ADMIN", { action: "ban_listing", listingId: "LB", reason: "ของปลอม", report: { type: "listing", id: "LB" } });
  check("REP-08 ban listing: banned with reason, its report resolved, others untouched",
    out.ok && store["listings/LB"].status === "banned" && store["listings/LB"].ban_reason === "ของปลอม" &&
    store["reports/A_listing_LB"].status === "resolved" && store["reports/A_listing_LB"].resolution.action === "ban_listing" &&
    store["reports/A_chat_R"].status === "open", JSON.stringify(out));
  check("REP-09 owner told why, reporter told it was reviewed",
    pushes.some((p) => p.token === "tB" && p.notification.body.includes("ของปลอม")) &&
    pushes.some((p) => p.token === "tA" && p.data.type === "report_reviewed"), JSON.stringify(pushes.map((p) => p.token)));
  const log = Object.entries(store).find(([k, v]) => k.startsWith("admin_actions/") && v.action === "ban_listing");
  check("REP-10 action logged with the reports it closed", log && log[1].reports_closed.includes("A_listing_LB") && log[1].admin_id === "ADMIN", "");

  out = await moderate("ADMIN", { action: "unban_listing", listingId: "LB" });
  check("REP-11 unban listing clears status and reason", store["listings/LB"].status === "active" && store["listings/LB"].ban_reason === undefined, JSON.stringify(out));

  pushes = [];
  out = await moderate("ADMIN", { action: "ban_user", userId: "B", reason: "คุกคาม", days: 7, report: { type: "chat", id: "R" } });
  const b = store["users/B"];
  check("REP-12 7-day ban sets status, reason and end time",
    b.status === "banned" && b.ban_reason === "คุกคาม" && b.banned_until.toMillis() === NOW + 7 * 864e5, JSON.stringify(b));
  check("REP-13 banning a user closes every open report about them",
    store["reports/A_chat_R"].status === "resolved" && store["reports/C_user_B"].status === "resolved" && out.reportsClosed === 2, JSON.stringify(out));
  check("REP-14 banned user and both reporters notified",
    ["tA", "tB", "tC"].every((t) => pushes.some((p) => p.token === t)), JSON.stringify(pushes.map((p) => p.token)));

  out = await moderate("ADMIN", { action: "ban_user", userId: "A", reason: "x", days: null });
  check("REP-15 permanent ban has no end time", store["users/A"].status === "banned" && store["users/A"].banned_until === undefined, JSON.stringify(store["users/A"]));
  out = await moderate("ADMIN", { action: "unban_user", userId: "A" });
  check("REP-16 unban clears every ban field",
    store["users/A"].status === "active" && store["users/A"].ban_reason === undefined && store["users/A"].banned_at === undefined, JSON.stringify(store["users/A"]));
  check("REP-17 admin can't be banned, nor ban themselves",
    (await moderate("ADMIN", { action: "ban_user", userId: "ADMIN", reason: "x" })).code === "invalid-argument", "");
  check("REP-18 bad duration rejected", (await moderate("ADMIN", { action: "ban_user", userId: "C", reason: "x", days: 0 })).code === "invalid-argument", "");

  seed();
  await report("A_user_C", { reporter_id: "A", target_type: "user", target_id: "C" });
  out = await moderate("ADMIN", { action: "dismiss", report: { type: "user", id: "C" }, note: "ไม่พบความผิด" });
  check("REP-19 dismiss closes the report without touching the user",
    store["reports/A_user_C"].status === "dismissed" && store["users/C"].status === undefined && out.reportsClosed === 1, JSON.stringify(out));

  seed();
  authUsers = { C: { emailVerified: false } };
  out = await moderate("ADMIN", { action: "verify_email", userId: "C" });
  const vlog = Object.values(store).find((v) => v.action === "verify_email");
  check("REP-20 verify_email marks Auth + user doc verified and logs it",
    out.ok && authUsers.C.emailVerified === true && store["users/C"].is_email_verified === true && vlog && vlog.target_user_id === "C",
    JSON.stringify(out));
  check("REP-21 verify_email for an unknown account fails", (await moderate("ADMIN", { action: "verify_email", userId: "NOPE" })).code === "not-found", "");
  check("REP-22 only admins can verify emails", (await moderate("A", { action: "verify_email", userId: "C" })).code === "permission-denied", "");

  seed();
  deleted = []; activeTrades = { C: 2 };
  out = await moderate("ADMIN", { action: "delete_account", userId: "C", note: "ขอทางอีเมล" });
  check("REP-23 delete_account refuses while a trade is in progress", out.code === "failed-precondition" && deleted.length === 0, JSON.stringify(out));
  activeTrades = {};
  out = await moderate("ADMIN", { action: "delete_account", userId: "C", note: "ขอทางอีเมล" });
  const dlog = Object.values(store).find((v) => v.action === "delete_account");
  check("REP-24 delete_account deletes the user and logs who asked",
    out.ok && deleted.join() === "C" && dlog && dlog.target_user_id === "C" && dlog.note === "ขอทางอีเมล", JSON.stringify(out));
  check("REP-25 only admins can delete accounts", (await moderate("A", { action: "delete_account", userId: "C" })).code === "permission-denied" && deleted.length === 1, "");
  check("REP-26 an admin can't delete itself here", (await moderate("ADMIN", { action: "delete_account", userId: "ADMIN" })).code === "invalid-argument", "");
  store["users/C"] = { ...store["users/C"], status: "deleted" };
  check("REP-27 an already deleted account is refused", (await moderate("ADMIN", { action: "delete_account", userId: "C" })).code === "failed-precondition" && deleted.length === 1, "");

  // ---- AI flags: delete a listing / mark a flagged one as checked
  seed();
  store["listings/LF"] = {
    owner_id: "B", status: "active", title: "บุหรี่ไฟฟ้า", thumbnail_url: "t1", images: [{ url: "p1" }, "p2"],
    ai_review: { verdict: "suspicious", reason: "เห็นบุหรี่ไฟฟ้า", fingerprint: "f" },
  };
  store["offers/O1"] = { target_listing_id: "LF", status: "pending" };
  store["offers/O2"] = { offered_listing_id: "LF", status: "pending" };
  store["offers/O3"] = { target_listing_id: "LF", status: "accepted" };
  await report("A_listing_LF", { reporter_id: "A", target_type: "listing", target_id: "LF" });
  check("REP-28 delete needs a reason", (await moderate("ADMIN", { action: "delete_listing", listingId: "LF" })).code === "invalid-argument", "");
  check("REP-29 can't delete a listing that's mid-deal",
    (await moderate("ADMIN", { action: "delete_listing", listingId: "LB_busy", reason: "x" })).code === "failed-precondition" && "listings/LB_busy" in store, "");
  check("REP-30 non-admin can't delete", (await moderate("A", { action: "delete_listing", listingId: "LF", reason: "x" })).code === "permission-denied", "");
  pushes = []; cancelled = []; filesDeleted = [];
  out = await moderate("ADMIN", { action: "delete_listing", listingId: "LF", reason: "ของต้องห้าม", report: { type: "listing", id: "LF" } });
  check("REP-31 delete listing: gone with its photos, pending offers cancelled, accepted one untouched",
    out.ok && !("listings/LF" in store) && filesDeleted.join() === "t1,p1,p2" &&
    cancelled.map((c) => c[0]).sort().join() === "O1,O2" && "offers/O3" in store, JSON.stringify({ out, filesDeleted, cancelled }));
  check("REP-32 owner told why, its report resolved, action logged",
    pushes.some((p) => p.token === "tB" && p.data.type === "listing_deleted" && p.notification.body.includes("ของต้องห้าม")) &&
    store["reports/A_listing_LF"].status === "resolved" &&
    Object.values(store).some((v) => v.action === "delete_listing" && v.listing_id === "LF"), "");

  store["listings/LG"] = { owner_id: "B", status: "active", title: "x", ai_review: { verdict: "unclear", reason: "รูปไม่ชัด", fingerprint: "g" } };
  store["listings/LN"] = { owner_id: "B", status: "active", title: "y" };
  check("REP-33 non-admin can't clear an AI flag", (await moderate("A", { action: "clear_ai_review", listingId: "LG" })).code === "permission-denied", "");
  check("REP-34 can't clear a listing that was never scanned", (await moderate("ADMIN", { action: "clear_ai_review", listingId: "LN" })).code === "failed-precondition", "");
  out = await moderate("ADMIN", { action: "clear_ai_review", listingId: "LG" });
  const g = store["listings/LG"].ai_review;
  check("REP-35 clear AI flag: normal, keeps what the AI said and who checked",
    out.ok && g.verdict === "normal" && g.previous_verdict === "unclear" && g.reason === "รูปไม่ชัด" &&
    g.fingerprint === "g" && g.cleared_by === "ADMIN" && store["listings/LG"].status === "active", JSON.stringify(g));

  console.log(fail ? fail + " FAILED" : "ALL PASSED");
  process.exit(fail ? 1 : 0);
})();
