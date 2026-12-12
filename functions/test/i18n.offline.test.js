// Offline test of push/error language (functions/i18n.js) and the chat
// message push (functions/chatPush.js), with firebase-admin faked.
// Run from the project root:  node functions/test/i18n.offline.test.js
const assert = require("assert");
const Module = require("module");

let users = {};
const sent = [];
const adminMock = {
  initializeApp() {},
  firestore: Object.assign(() => ({
    collection: (c) => ({
      doc: (id) => ({
        get: async () => {
          const d = c === "users" ? users[id] : c === "chat_rooms" ? rooms[id] : undefined;
          return { exists: !!d, data: () => d };
        },
        update: async () => {},
      }),
    }),
  }), { FieldValue: { delete: () => "DEL" } }),
  messaging: () => ({ send: async (m) => { sent.push(m); } }),
};
let rooms = {};
const orig = Module._load;
Module._load = function (req, ...rest) {
  if (req === "firebase-admin") return adminMock;
  if (req === "firebase-admin/firestore") return { FieldValue: { delete: () => "DEL" } };
  return orig.call(this, req, ...rest);
};
const { HttpsError } = require("firebase-functions/v2/https");
const { langOf, pushText, errorEn, withLocalizedErrors } = require("../i18n");
const { _internal: { buildChatPush, onChatMessage } } = require("../chatPush");

let n = 0;
const ok = (name, fn) => Promise.resolve().then(fn).then(() => { n++; console.log("PASS ", name); });

(async () => {
  await ok("I18N-01 language defaults to Thai", () => {
    assert.strictEqual(langOf(undefined), "th");
    assert.strictEqual(langOf({ language: "fr" }), "th");
    assert.strictEqual(langOf({ language: "en" }), "en");
  });
  await ok("I18N-02 push texts in both languages", () => {
    assert.match(pushText("new_offer", "th", { sender: "Bob", item: "Lamp" }).body, /Bob ยื่นข้อเสนอ.*"Lamp"/);
    assert.strictEqual(pushText("new_offer", "en", { sender: "Bob", item: "Lamp" }).body, 'Bob made an offer on your "Lamp"');
    assert.strictEqual(pushText("account_banned", "en", { days: null, reason: "spam" }).body, "Permanently: spam");
    assert.strictEqual(pushText("account_banned", "th", { days: 3, reason: "spam" }).body, "ระงับ 3 วัน: spam");
  });
  await ok("I18N-03 errors translate, unknown ones stay", () => {
    assert.strictEqual(errorEn("รหัสยืนยันไม่ถูกต้อง"), "Wrong code");
    assert.strictEqual(errorEn("ส่งรูปได้สูงสุด 5 รูป"), "Up to 5 photos");
    assert.strictEqual(errorEn("active-trades"), "active-trades");
  });
  await ok("I18N-04 callable errors reach English users in English", async () => {
    users = { en: { language: "en" }, th: {} };
    const h = withLocalizedErrors(async () => {
      throw new HttpsError("permission-denied", "รหัสยืนยันไม่ถูกต้อง", { x: 1 });
    });
    await assert.rejects(h({ auth: { uid: "en" } }), (e) => e.message === "Wrong code" && e.code === "permission-denied" && e.details.x === 1);
    await assert.rejects(h({ auth: { uid: "th" } }), (e) => e.message === "รหัสยืนยันไม่ถูกต้อง");
    const passes = withLocalizedErrors(async () => "fine");
    assert.strictEqual(await passes({ auth: { uid: "en" } }), "fine");
  });
  await ok("CHAT-01 a text message pushes to the other member, in their language", async () => {
    users = {
      a: { name: "Alice", fcm_token: "ta" },
      b: { name: "Bob", fcm_token: "tb", language: "en" },
    };
    rooms = { r1: { members: ["a", "b"] } };
    sent.length = 0;
    assert.strictEqual(await onChatMessage("r1", { type: "text", sender_id: "a", content: "ยังว่างไหม" }), 1);
    assert.strictEqual(sent[0].token, "tb");
    assert.strictEqual(sent[0].notification.title, "Alice");
    assert.strictEqual(sent[0].notification.body, "ยังว่างไหม");
    assert.deepStrictEqual(sent[0].data, { type: "chat_message", room_id: "r1" });
  });
  await ok("CHAT-02 system messages and offers don't push", async () => {
    sent.length = 0;
    assert.strictEqual(await onChatMessage("r1", { type: "system_accept", sender_id: "system", content: "x" }), 0);
    assert.strictEqual(await onChatMessage("r1", { type: "system_offer", sender_id: "a", content: "x" }), 0);
    assert.strictEqual(sent.length, 0);
  });
  await ok("CHAT-03 switched off, no token or deleted: no push", () => {
    const base = { senderName: "A", content: "hi", roomId: "r" };
    assert.strictEqual(buildChatPush({ ...base, recipient: { fcm_token: "t", notification_prefs: { chats: false } } }), null);
    assert.strictEqual(buildChatPush({ ...base, recipient: { name: "x" } }), null);
    assert.strictEqual(buildChatPush({ ...base, recipient: { fcm_token: "t", status: "deleted" } }), null);
    assert.ok(buildChatPush({ ...base, recipient: { fcm_token: "t", notification_prefs: { offers: false } } }));
  });
  await ok("CHAT-04 long messages are shortened; no name falls back", () => {
    const m = buildChatPush({ recipient: { fcm_token: "t", language: "en" }, senderName: "", content: "x".repeat(400), roomId: "r" });
    assert.strictEqual(m.notification.body.length, 150);
    assert.strictEqual(m.notification.title, "Someone");
  });
  console.log(`ALL PASSED (${n})`);
})().catch((e) => { console.error("FAIL", e); process.exit(1); });
