// Deletes a listing's photos from Storage once nothing shows them any more:
// when the listing is deleted (by its owner in the app, an admin or account
// deletion) or when an edit drops some of its photos. The app can't delete
// Storage files itself (storage.rules), so before this the files stayed
// forever.
//
// Kept on purpose:
// - photos of a traded or mid-deal listing: reviews and trade history show
//   them (reviews.*_item.thumbnail_url);
// - photos of a listing with an open report: the report's evidence copy
//   points at them. scripts/cleanupOrphanPhotos.js sweeps those up after
//   the report is closed.
const { onDocumentWritten } = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");
const admin = require("firebase-admin");
const { storagePathOf, deletePaths } = require("./account")._internal;

const db = () => admin.firestore();

/** Storage paths of a listing's photos (thumbnail + images, either format). */
function photoPaths(d) {
  if (!d) return [];
  const urls = [d.thumbnail_url, ...(Array.isArray(d.images) ? d.images : [])]
    .map((u) => (u && typeof u === "object" ? u.url : u));
  return [...new Set(urls.map(storagePathOf).filter(Boolean))];
}

/** Paths in `before` that `after` no longer uses; [] when they must stay. */
function photosToDelete(before, after) {
  if (!before) return [];
  // Traded or in a deal: history still shows them.
  const keep = (d) => d && (d.status === "completed" || d.status === "in_progress");
  if (keep(before) || keep(after)) return [];
  const still = new Set(photoPaths(after));
  return photoPaths(before).filter((p) => !still.has(p));
}

exports.onListingWrittenCleanPhotos = onDocumentWritten("listings/{listingId}", async (event) => {
  const before = event.data.before.exists ? event.data.before.data() : null;
  const after = event.data.after.exists ? event.data.after.data() : null;
  const gone = photosToDelete(before, after);
  if (!gone.length) return;

  const listingId = event.params.listingId;
  const open = await db().collection("reports")
    .where("target_type", "==", "listing").where("target_id", "==", listingId)
    .where("status", "==", "open").limit(1).get();
  if (!open.empty) {
    logger.info(`listingPhotos ${listingId}: open report, keeping ${gone.length} photos`);
    return;
  }
  await deletePaths(gone);
  logger.info(`listingPhotos ${listingId}: deleted ${gone.length} photos`);
});

exports._internal = { photoPaths, photosToDelete };
