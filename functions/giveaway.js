/**
 * Giveaway mode ("ให้ฟรี"): a listing with type "giveaway" is given away
 * for free instead of traded. People ask for it with a short reason, the
 * owner picks one of them, and the handover then runs through the normal
 * deal flow (transaction + 6-digit codes, confirmHandoverOtp,
 * cancelAcceptedTrade), with no coins and no second listing.
 *
 * A request is stored as an offer with kind "request", a reason, and an
 * empty offered_listing_id. Requests are created here rather than by the
 * app, so the per-person limit and the no-duplicates check can't be
 * skipped (firestore.rules refuses client-created requests).
 */
const admin = require("firebase-admin");
const { FieldValue } = require("firebase-admin/firestore");
const { onCall, HttpsError } = require("firebase-functions/v2/https");
const logger = require("firebase-functions/logger");
const crypto = require("crypto");
const { withLocalizedErrors } = require("./i18n");
const { assertNotBanned } = require("./moderation");

/** Open requests one person may have at a time. */
const MAX_PENDING_REQUESTS = 3;
const REASON_MIN = 5;
const REASON_MAX = 300;

const isOpen = (status) => status === "pending" || status === "accepted";

/**
 * Asks for a giveaway item. Creates the request, its chat room and the
 * request card message in one transaction, and returns the room id.
 *
 *   httpsCallable('requestGiveaway').call({listingId, reason})
 */
exports.requestGiveaway = onCall(withLocalizedErrors(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "กรุณาล็อกอินก่อนทำรายการ");
  }
  const callerId = request.auth.uid;
  await assertNotBanned(callerId);

  const listingId = request.data && request.data.listingId;
  const rawReason = request.data && request.data.reason;
  if (!listingId || typeof listingId !== "string") {
    throw new HttpsError("invalid-argument", "ต้องระบุ listingId");
  }
  const reason = typeof rawReason === "string" ? rawReason.trim() : "";
  if (reason.length < REASON_MIN) {
    throw new HttpsError("invalid-argument", "กรุณาเขียนเหตุผลที่อยากได้ของชิ้นนี้");
  }
  if (reason.length > REASON_MAX) {
    throw new HttpsError("invalid-argument", "เหตุผลยาวเกินไป");
  }

  const db = admin.firestore();
  return db.runTransaction(async (transaction) => {
    const listingRef = db.collection("listings").doc(listingId);
    const mineQuery = db.collection("offers")
      .where("sender_id", "==", callerId)
      .where("kind", "==", "request");
    const [listingSnap, mineSnap] = await Promise.all([
      transaction.get(listingRef),
      transaction.get(mineQuery),
    ]);

    if (!listingSnap.exists) {
      throw new HttpsError("not-found", "ไม่พบข้อมูลสิ่งของ");
    }
    const listing = listingSnap.data();
    if (listing.type !== "giveaway") {
      throw new HttpsError("failed-precondition", "ของชิ้นนี้ไม่ได้ให้ฟรี");
    }
    if (listing.status !== "active") {
      throw new HttpsError("failed-precondition", "ของชิ้นนี้ไม่พร้อมให้แล้ว");
    }
    const ownerId = listing.owner_id;
    if (!ownerId || ownerId === callerId) {
      throw new HttpsError("failed-precondition", "ขอรับของของตัวเองไม่ได้");
    }

    const mine = mineSnap.docs.map((d) => d.data());
    if (mine.some((o) => o.target_listing_id === listingId && isOpen(o.status))) {
      throw new HttpsError("already-exists", "คุณขอรับของชิ้นนี้ไปแล้ว");
    }
    if (mine.filter((o) => o.status === "pending").length >= MAX_PENDING_REQUESTS) {
      throw new HttpsError(
        "resource-exhausted",
        `ขอรับได้พร้อมกันสูงสุด ${MAX_PENDING_REQUESTS} ชิ้น`
      );
    }

    const offerRef = db.collection("offers").doc();
    transaction.set(offerRef, {
      kind: "request",
      reason,
      sender_id: callerId,
      target_user_id: ownerId,
      target_listing_id: listingId,
      offered_listing_id: "",
      coin_offset: 0,
      status: "pending",
      last_offer_by: callerId,
      members: [callerId, ownerId],
      created_at: FieldValue.serverTimestamp(),
      updated_at: FieldValue.serverTimestamp(),
    });

    const roomRef = db.collection("chat_rooms").doc();
    transaction.set(roomRef, {
      members: [callerId, ownerId],
      active_offer_id: offerRef.id,
      last_message_text: "ขอรับของฟรี",
      last_message_type: "system_request",
      last_sender_id: callerId,
      read_by: [callerId],
      read_timestamps: { [callerId]: FieldValue.serverTimestamp() },
      updated_at: FieldValue.serverTimestamp(),
      created_at: FieldValue.serverTimestamp(),
    });

    // The request card. Not a "text" message, so chatPush stays quiet —
    // the owner already gets the new_request push from onNewOfferCreated.
    transaction.set(roomRef.collection("messages").doc(), {
      sender_id: callerId,
      content: reason,
      timestamp: FieldValue.serverTimestamp(),
      type: "system_request",
      offer_data: {
        target_item: {
          listing_id: listingId,
          owner_id: ownerId,
          title: listing.title || "",
          thumbnail_url: listing.thumbnail_url || "",
          type: "giveaway",
          status: listing.status,
        },
      },
    });

    return { roomId: roomRef.id, offerId: offerRef.id };
  });
}));

/**
 * The owner gives the item to one requester: opens the handover deal
 * (transaction with two 6-digit codes, no coins), puts the listing in
 * progress, and closes every other open request on it with a polite
 * system message in its chat.
 *
 *   httpsCallable('acceptGiveawayRequest').call({offerId, roomId})
 */
exports.acceptGiveawayRequest = onCall(withLocalizedErrors(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "กรุณาล็อกอินก่อนทำรายการ");
  }
  const callerId = request.auth.uid;
  await assertNotBanned(callerId);

  const offerId = request.data && request.data.offerId;
  const roomId = request.data && request.data.roomId;
  if (!offerId || typeof offerId !== "string") {
    throw new HttpsError("invalid-argument", "ต้องระบุ offerId");
  }

  const db = admin.firestore();
  try {
    return await db.runTransaction(async (transaction) => {
      const offerRef = db.collection("offers").doc(offerId);
      const offerSnap = await transaction.get(offerRef);
      if (!offerSnap.exists) {
        throw new HttpsError("not-found", "ไม่พบข้อมูลข้อเสนอ");
      }
      const offer = offerSnap.data();
      if (offer.kind !== "request") {
        throw new HttpsError("failed-precondition", "ข้อเสนอนี้ไม่ใช่คำขอรับของฟรี");
      }
      if (offer.status !== "pending") {
        throw new HttpsError("failed-precondition", "ข้อเสนอนี้ถูกดำเนินการไปแล้ว");
      }

      const listingId = offer.target_listing_id;
      const listingRef = db.collection("listings").doc(listingId);
      const othersQuery = db.collection("offers")
        .where("target_listing_id", "==", listingId)
        .where("kind", "==", "request");
      const [listingSnap, othersSnap, callerSnap] = await Promise.all([
        transaction.get(listingRef),
        transaction.get(othersQuery),
        transaction.get(db.collection("users").doc(callerId)),
      ]);

      if (!listingSnap.exists) {
        throw new HttpsError("not-found", "ไม่พบข้อมูลสิ่งของ");
      }
      const listing = listingSnap.data();
      // Only the item's real owner may choose, and the request must name
      // them (the request doc is server-written, but check anyway).
      if (listing.owner_id !== callerId || offer.target_user_id !== callerId) {
        throw new HttpsError("permission-denied", "คุณไม่มีสิทธิ์ตอบรับข้อเสนอนี้");
      }
      if (listing.type !== "giveaway" || listing.status !== "active") {
        throw new HttpsError(
          "failed-precondition",
          "สิ่งของในข้อเสนอนี้ไม่พร้อมแลกเปลี่ยนแล้ว"
        );
      }

      const others = othersSnap.docs.filter(
        (d) => d.ref.id !== offerId && d.data().status === "pending"
      );
      // Each other request's chat room, to tell them the item has gone.
      const roomSnaps = await Promise.all(others.map((d) =>
        transaction.get(db.collection("chat_rooms")
          .where("active_offer_id", "==", d.ref.id)
          .limit(1))
      ));

      const callerName = callerSnap.exists
        ? callerSnap.data().name || "ผู้ใช้งาน"
        : "ผู้ใช้งาน";
      const requesterId = offer.sender_id;

      // --- Writes ---
      const code1 = crypto.randomInt(100000, 1000000).toString();
      let code2 = crypto.randomInt(100000, 1000000).toString();
      while (code2 === code1) {
        code2 = crypto.randomInt(100000, 1000000).toString();
      }
      const txRef = db.collection("transactions").doc();
      transaction.set(txRef, {
        transaction_id: txRef.id,
        offer_id: offerId,
        kind: "giveaway",
        listings: [listingId],
        members: [requesterId, callerId],
        escrow_coins: 0,
        status: "in_progress",
        cancel_reason: "",
        verification_codes: { [requesterId]: code1, [callerId]: code2 },
        confirmed_by_user_ids: [],
        created_at: FieldValue.serverTimestamp(),
        updated_at: FieldValue.serverTimestamp(),
      });

      transaction.update(offerRef, {
        status: "accepted",
        updated_at: FieldValue.serverTimestamp(),
      });
      transaction.update(listingRef, { status: "in_progress" });

      if (roomId) {
        const roomRef = db.collection("chat_rooms").doc(roomId);
        transaction.update(roomRef, {
          last_message_type: "system_accept",
          updated_at: FieldValue.serverTimestamp(),
        });
        transaction.set(roomRef.collection("messages").doc(), {
          sender_id: "system",
          content: `${callerName} ตกลงให้ของชิ้นนี้แล้ว นัดส่งของกันได้เลย`,
          timestamp: FieldValue.serverTimestamp(),
          type: "system_accept",
        });
      }

      others.forEach((d, i) => {
        transaction.update(d.ref, {
          status: "rejected",
          updated_at: FieldValue.serverTimestamp(),
        });
        const room = roomSnaps[i];
        if (room && !room.empty) {
          const otherRoomRef = room.docs[0].ref;
          transaction.update(otherRoomRef, {
            last_message_type: "system_reject",
            updated_at: FieldValue.serverTimestamp(),
          });
          transaction.set(otherRoomRef.collection("messages").doc(), {
            sender_id: "system",
            content: "เจ้าของเลือกผู้รับคนอื่นแล้ว ขอบคุณที่สนใจนะ",
            timestamp: FieldValue.serverTimestamp(),
            type: "system_reject",
          });
        }
      });

      return { success: true, transactionId: txRef.id };
    });
  } catch (error) {
    if (error instanceof HttpsError) throw error;
    logger.error(`acceptGiveawayRequest failed for offer ${offerId}: ${error.message}`);
    throw new HttpsError("internal", "เกิดข้อผิดพลาดในการรับข้อเสนอ");
  }
}));
