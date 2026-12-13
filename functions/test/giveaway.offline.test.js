// Offline test of the giveaway Cloud Functions (request / owner picks / handover / cancel) against an in-memory fake Firestore.
// Run from the project root:  node functions/test/giveaway.offline.test.js
const Module = require("module");
const path = require("path");
class HttpsError extends Error { constructor(code, msg) { super(msg); this.code = code; } }
let store = {};
let auto = 0;
const ref = (p) => ({
  path: p, id: p.split("/").pop(),
  collection: (n) => col(p + "/" + n),
  get: async () => ({ exists: p in store, data: () => store[p] }),
});
const query = (p, filters = []) => ({
  isQuery: true,
  where: (f, op, v) => query(p, [...filters, [f, op, v]]),
  limit: () => query(p, filters),
  get: async () => { const docs = query(p, filters).run(); return { empty: docs.length === 0, docs }; },
  run: () => Object.keys(store)
    .filter((k) => k.startsWith(p + "/") && k.split("/").length === p.split("/").length + 1)
    .filter((k) => filters.every(([f, op, v]) => (op === "==" ? store[k][f] === v : (store[k][f] || []).includes(v))))
    .map((k) => ({ ref: ref(k), data: () => store[k] })),
});
const col = (p) => ({ doc: (id) => ref(p + "/" + (id || "auto" + (++auto))), where: (...a) => query(p).where(...a) });
const db = {
  collection: (n) => col(n),
  batch: () => {
    const writes = [];
    return {
      update: (r, d) => writes.push(() => { store[r.path] = { ...store[r.path], ...d }; }),
      commit: async () => writes.forEach((w) => w()),
    };
  },
  runTransaction: async (fn) => {
    const writes = [];
    const tx = {
      get: async (r) => {
        if (r.isQuery) { const docs = r.run(); return { empty: docs.length === 0, docs }; }
        return { exists: r.path in store, data: () => store[r.path], ref: r, id: r.id };
      },
      set: (r, d) => writes.push(() => { store[r.path] = { ...d }; }),
      update: (r, d) => writes.push(() => { if (!(r.path in store)) throw new Error("missing " + r.path); store[r.path] = { ...store[r.path], ...d }; }),
    };
    const out = await fn(tx);
    writes.forEach((w) => w());
    return out;
  },
};
const adminMock = { initializeApp() {}, firestore: Object.assign(() => db, { FieldValue: { serverTimestamp: () => "TS", delete: () => "DEL" } }), messaging: () => ({}) };
let genaiReply = "{}";
let genaiCalls = [];
class FakeGenAI {
  constructor() {
    this.interactions = { create: async (req) => { genaiCalls.push(req); if (genaiReply instanceof Error) throw genaiReply; return { output_text: genaiReply }; } };
  }
}
const orig = Module._load;
Module._load = function (req, ...a) {
  if (req === "firebase-admin") return adminMock;
  if (req === "firebase-admin/firestore") return adminMock.firestore;
  if (req === "firebase-functions") return {};
  if (req === "firebase-functions/v2") return { setGlobalOptions() {} };
  // onCall(handler) or onCall(options, handler)
  if (req === "firebase-functions/v2/https") return { onCall: (a, b) => b || a, HttpsError };
  if (req === "firebase-functions/params") return { defineSecret: () => ({ value: () => "test-key" }) };
  if (req === "@google/genai") return { GoogleGenAI: FakeGenAI };
  if (req === "firebase-functions/v2/firestore") return { onDocumentCreated: (_p, f) => f, onDocumentWritten: (_p, f) => f, onDocumentUpdated: (_p, f) => f };
  if (req === "firebase-functions/v2/scheduler") return { onSchedule: (_o, f) => f };
  if (req === "firebase-functions/logger") return { error() {}, warn() {}, info() {} };
  return orig.call(this, req, ...a);
};
const fns = require(path.resolve(process.argv[2] || path.join(__dirname, "..", "index.js")));
const seed = (over = {}) => {
  store = {
    "users/A": { name: "Owner", coins_balance: 100 }, "users/B": { name: "B", coins_balance: 100 },
    "users/C": { name: "C", coins_balance: 100 }, "users/D": { name: "D", coins_balance: 100 },
    "listings/G": { owner_id: "A", status: "active", type: "giveaway", title: "Fan", thumbnail_url: "u" },
    "listings/T": { owner_id: "A", status: "active", type: "item", title: "Lamp" },
  };
  for (const [k, v] of Object.entries(over)) store[k] = { ...store[k], ...v };
};
const fn = async (name, uid, data) => {
  try { return { ok: true, out: await fns[name]({ auth: uid ? { uid } : null, data }) }; } catch (e) { return { ok: false, code: e.code, msg: e.message }; }
};
const req = (uid, listingId = "G", reason = "ใช้เรียนหนังสือ") => fn("requestGiveaway", uid, { listingId, reason });
const docs = (prefix) => Object.entries(store).filter(([k]) => k.startsWith(prefix));
let fail = 0;
const check = (name, ok, got = "") => { if (!ok) fail++; console.log((ok ? "PASS" : "FAIL") + "  " + name + (got ? "  -> " + got : "")); };

(async () => {
  let r;
  // ---------------------------------------------------------------- request
  seed();
  r = await req("B");
  const offer = docs("offers/")[0];
  const room = docs("chat_rooms/").find(([k]) => k.split("/").length === 2);
  const msg = docs("chat_rooms/").find(([k]) => k.includes("/messages/"));
  check("REQ-01 request creates offer + room + card",
    r.ok && offer && offer[1].kind === "request" && offer[1].reason === "ใช้เรียนหนังสือ" &&
    offer[1].offered_listing_id === "" && offer[1].target_user_id === "A" && offer[1].status === "pending" &&
    room && room[1].active_offer_id === offer[0].split("/")[1] && r.out.roomId === room[0].split("/")[1] &&
    msg && msg[1].type === "system_request" && msg[1].offer_data.target_item.listing_id === "G", JSON.stringify(r));
  r = await req("B");
  check("REQ-02 same person can't request twice", r.code === "already-exists", r.code);
  seed(); r = await req("B", "G", "  ok ");
  check("REQ-03 reason too short", r.code === "invalid-argument", r.code);
  seed(); r = await req("B", "G", "x".repeat(301));
  check("REQ-04 reason too long", r.code === "invalid-argument", r.code);
  seed(); r = await req("A");
  check("REQ-05 owner can't request own item", r.code === "failed-precondition", r.code);
  seed(); r = await req("B", "T");
  check("REQ-06 can't request a trade item", r.code === "failed-precondition", r.code);
  seed({ "listings/G": { status: "in_progress" } }); r = await req("B");
  check("REQ-07 can't request an item already being given", r.code === "failed-precondition", r.code);
  seed(); r = await req(null);
  check("REQ-08 must be signed in", r.code === "unauthenticated", r.code);
  seed({ "users/B": { status: "banned" } }); r = await req("B");
  check("REQ-09 banned user refused", r.code === "permission-denied", r.code);
  seed(); r = await req("B", "NOPE");
  check("REQ-10 missing listing", r.code === "not-found", r.code);
  // limit of 3 open requests
  seed({
    "offers/x1": { kind: "request", sender_id: "B", target_listing_id: "L1", status: "pending" },
    "offers/x2": { kind: "request", sender_id: "B", target_listing_id: "L2", status: "pending" },
    "offers/x3": { kind: "request", sender_id: "B", target_listing_id: "L3", status: "pending" },
  });
  r = await req("B");
  check("REQ-11 4th open request refused", r.code === "resource-exhausted", r.code);
  store["offers/x3"].status = "rejected";
  r = await req("B");
  check("REQ-12 closed requests don't count toward the limit", r.ok, r.code);
  seed({ "offers/x1": { kind: "request", sender_id: "B", target_listing_id: "G", status: "rejected" } });
  r = await req("B");
  check("REQ-13 can ask again after being declined", r.ok, r.code);

  // ---------------------------------------------------------------- owner picks
  seed();
  const rb = await req("B"); const rc = await req("C"); const rd = await req("D");
  const offerOf = (roomId) => store["chat_rooms/" + roomId].active_offer_id;
  const ob = offerOf(rb.out.roomId), oc = offerOf(rc.out.roomId), od = offerOf(rd.out.roomId);
  store["offers/" + od].status = "rejected"; // D was already declined
  r = await fn("acceptGiveawayRequest", "B", { offerId: ob, roomId: rb.out.roomId });
  check("PICK-01 requester can't pick themselves", r.code === "permission-denied", r.code);
  r = await fn("acceptGiveawayRequest", "A", { offerId: ob, roomId: rb.out.roomId });
  const tx = docs("transactions/")[0];
  const msgsIn = (roomId) => docs("chat_rooms/" + roomId + "/messages/").map(([, v]) => v);
  check("PICK-02 owner picks B: deal opened, listing in progress",
    r.ok && store["offers/" + ob].status === "accepted" && store["listings/G"].status === "in_progress" &&
    tx && tx[1].escrow_coins === 0 && tx[1].listings.length === 1 && tx[1].members.includes("A") && tx[1].members.includes("B") &&
    Object.keys(tx[1].verification_codes).length === 2, JSON.stringify(r));
  check("PICK-03 other open request closed with a message",
    store["offers/" + oc].status === "rejected" && msgsIn(rc.out.roomId).some((m) => m.type === "system_reject"));
  check("PICK-04 already-declined request left alone", !msgsIn(rd.out.roomId).some((m) => m.type === "system_reject"));
  check("PICK-05 B's chat gets the 'chosen' message", msgsIn(rb.out.roomId).some((m) => m.type === "system_accept"));
  r = await fn("acceptGiveawayRequest", "A", { offerId: ob, roomId: rb.out.roomId });
  check("PICK-06 can't pick twice", r.code === "failed-precondition", r.code);
  seed({ "offers/O1": { sender_id: "B", target_user_id: "A", target_listing_id: "T", offered_listing_id: "LB", coin_offset: 0, status: "pending", last_offer_by: "B" } });
  r = await fn("acceptGiveawayRequest", "A", { offerId: "O1" });
  check("PICK-07 trade offers aren't accepted here", r.code === "failed-precondition", r.code);
  seed(); const re = await req("B");
  r = await fn("acceptTradeOffer", "A", { offerId: offerOf(re.out.roomId), roomId: re.out.roomId });
  check("PICK-08 acceptTradeOffer refuses giveaway requests", !r.ok && r.code === "failed-precondition" && store["listings/G"].status === "active", r.code);

  // ---------------------------------------------------------------- handover / cancel
  const openDeal = async () => {
    seed(); const x = await req("B"); const id = offerOf(x.out.roomId);
    await fn("acceptGiveawayRequest", "A", { offerId: id, roomId: x.out.roomId });
    return id;
  };
  let id = await openDeal();
  const codeOf = (uid) => docs("transactions/")[0][1].verification_codes[uid];
  r = await fn("confirmHandoverOtp", "A", { offerId: id, inputOtp: codeOf("B") });
  check("OTP-01 owner enters receiver's code: giveaway completed",
    r.ok && store["listings/G"].status === "completed" && store["offers/" + id].status === "completed" &&
    docs("transactions/")[0][1].status === "completed" && store["users/A"].coins_balance === 100 && store["users/B"].coins_balance === 100, JSON.stringify(r));
  id = await openDeal();
  r = await fn("confirmHandoverOtp", "B", { offerId: id, inputOtp: "000000" });
  check("OTP-02 wrong code refused", r.code === "invalid-argument", r.code);
  r = await fn("cancelAcceptedTrade", "A", { offerId: id, reason: "x" });
  check("CAN-01 cancelling the deal reopens the item",
    r.ok && store["listings/G"].status === "active" && store["offers/" + id].status === "cancelled", JSON.stringify(r));

  console.log(fail ? fail + " FAILED" : "ALL PASSED");
  process.exit(fail ? 1 : 0);
})();
