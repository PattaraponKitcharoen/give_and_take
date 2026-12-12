// Offline test of the Settings push switches (functions/notificationPrefs.js).
// Run from the project root:  node functions/test/notificationPrefs.offline.test.js
const assert = require("assert");
const { wantsPush } = require("../notificationPrefs");

assert.strictEqual(wantsPush(undefined, "offers"), true, "no user doc: send");
assert.strictEqual(wantsPush({}, "offers"), true, "never opened Settings: send");
assert.strictEqual(wantsPush({ notification_prefs: {} }, "matches"), true, "key missing: send");
assert.strictEqual(wantsPush({ notification_prefs: { offers: true } }, "offers"), true);
assert.strictEqual(wantsPush({ notification_prefs: { offers: false } }, "offers"), false, "turned off");
assert.strictEqual(wantsPush({ notification_prefs: { offers: false } }, "matches"), true, "other kind unaffected");
assert.strictEqual(wantsPush({ notification_prefs: { matches: false } }, "matches"), false);
console.log("notificationPrefs: 7 checks passed");
