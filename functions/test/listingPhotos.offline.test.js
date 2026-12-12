// Offline test of listing photo cleanup (functions/listingPhotos.js): fake Firestore, fake Storage.
// Run from the project root:  node functions/test/listingPhotos.offline.test.js
const Module = require("module");
const path = require("path");

let reports = [];
let deleted = [];
const fakeDb = {
  collection: () => {
    const q = (filters) => ({
      where: (f, _op, v) => q([...filters, [f, v]]),
      limit: () => q(filters),
      get: async () => {
        const docs = reports.filter((r) => filters.every(([f, v]) => r[f] === v));
        return { empty: docs.length === 0, size: docs.length };
      },
    });
    return q([]);
  },
};
const orig = Module._load;
Module._load = function (req, ...a) {
  if (req === "firebase-functions/v2/firestore") return { onDocumentWritten: (_d, f) => f };
  if (req === "firebase-functions/logger") return { error() {}, warn() {}, info() {} };
  if (req === "firebase-admin") return { firestore: () => fakeDb };
  if (req === "./account") {
    return { _internal: {
      storagePathOf: (u) => { const m = /\/o\/([^?]+)/.exec(u || ""); return m && u.includes("firebasestorage.googleapis.com") ? decodeURIComponent(m[1]) : null; },
      deletePaths: async (paths) => { deleted.push(...paths); },
    } };
  }
  return orig.call(this, req, ...a);
};
const m = require(path.join(__dirname, "..", "listingPhotos.js"));

const url = (p) => `https://firebasestorage.googleapis.com/v0/b/demo.appspot.com/o/${encodeURIComponent(p)}?alt=media&token=t`;
const listing = (photos, extra = {}) => ({
  owner_id: "A", status: "active", title: "x",
  thumbnail_url: photos.length ? url(photos[0]) : "",
  images: photos.map((p) => ({ url: url(p), isCamera: false })),
  ...extra,
});
const write = (before, after, id = "L1") => m.onListingWrittenCleanPhotos({
  params: { listingId: id },
  data: {
    before: { exists: !!before, data: () => before },
    after: { exists: !!after, data: () => after },
  },
});
let fail = 0;
const check = (name, ok, detail) => { if (!ok) fail++; console.log((ok ? "PASS" : "FAIL") + "  " + name + (ok ? "" : "   <-- " + detail)); };

(async () => {
  const three = ["listing_images/a1.jpg", "listing_images/a2.jpg", "listing_images/a3.jpg"];

  deleted = [];
  await write(listing(three), null);
  check("PHO-01 owner deletes a listing: every photo goes", deleted.sort().join() === three.join(), JSON.stringify(deleted));

  deleted = [];
  await write(listing(three), listing(["listing_images/a1.jpg", "listing_images/a3.jpg", "listing_images/n4.jpg"]));
  check("PHO-02 an edit that drops a photo deletes only that photo", deleted.join() === "listing_images/a2.jpg", JSON.stringify(deleted));

  deleted = [];
  await write(listing(three), listing(["listing_images/a3.jpg", "listing_images/a1.jpg", "listing_images/a2.jpg"]));
  check("PHO-03 reordering (new cover) deletes nothing", deleted.length === 0, JSON.stringify(deleted));

  deleted = [];
  await write(listing(three), listing(three, { title: "new", estimated_coins: 50 }));
  check("PHO-04 editing text only deletes nothing", deleted.length === 0, "");

  deleted = [];
  await write(null, listing(three));
  check("PHO-05 a new listing deletes nothing", deleted.length === 0, "");

  deleted = [];
  await write(listing(three), listing([]));
  check("PHO-06 removing all photos deletes them all", deleted.length === 3, JSON.stringify(deleted));

  deleted = [];
  const old = { status: "active", thumbnail_url: url("listing_images/o1.jpg"), images: [url("listing_images/o1.jpg"), url("listing_images/o2.jpg")] };
  await write(old, null);
  check("PHO-07 old-format listing (plain URL strings) is cleaned too", deleted.sort().join() === "listing_images/o1.jpg,listing_images/o2.jpg", JSON.stringify(deleted));

  deleted = [];
  await write(listing(three, { status: "completed" }), listing(["listing_images/a1.jpg"], { status: "completed" }));
  await write(listing(three, { status: "in_progress" }), null);
  await write(listing(three), listing(["listing_images/a1.jpg"], { status: "in_progress" }));
  check("PHO-08 traded or mid-deal listings keep their photos (history shows them)", deleted.length === 0, JSON.stringify(deleted));

  deleted = [];
  await write(listing(three, { status: "banned" }), null);
  check("PHO-09 a banned listing deleted by its owner loses its photos", deleted.length === 3, "");

  deleted = [];
  reports = [{ target_type: "listing", target_id: "L9", status: "open" }];
  await write(listing(three), null, "L9");
  check("PHO-10 an open report keeps the photos as evidence", deleted.length === 0, JSON.stringify(deleted));
  reports = [{ target_type: "listing", target_id: "L9", status: "resolved" }, { target_type: "listing", target_id: "OTHER", status: "open" }];
  await write(listing(three), null, "L9");
  check("PHO-11 closed reports, or reports on other listings, don't block it", deleted.length === 3, JSON.stringify(deleted));
  reports = [];

  deleted = [];
  await write({ status: "active", thumbnail_url: "https://example.com/x.jpg", images: [{ url: "" }, null] }, null);
  check("PHO-12 non-Storage or empty URLs are ignored", deleted.length === 0, JSON.stringify(deleted));

  console.log(fail ? fail + " FAILED" : "ALL PASSED");
  process.exit(fail ? 1 : 0);
})();
