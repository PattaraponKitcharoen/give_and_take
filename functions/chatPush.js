/**
 * Push for new chat messages: someone sent you a message. Only people's own
 * text messages; system messages (offer accepted, ...) already come with
 * their own pushes or show in the app. Respects the "Chat messages" switch
 * in Settings (notification_prefs.chats) and the user's language.
 */
const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const logger = require("firebase-functions/logger");
const admin = require("firebase-admin");
const { FieldValue } = require("firebase-admin/firestore");
const { wantsPush } = require("./notificationPrefs");
const { langOf, WORDS } = require("./i18n");

const db = () => admin.firestore();
const MAX_BODY = 150;

/** The FCM message for one recipient, or null when nothing should go out. */
function buildChatPush({ recipient, senderName, content, roomId }) {
  if (!recipient || !recipient.fcm_token) return null;
  if (recipient.status === "deleted") return null;
  if (!wantsPush(recipient, "chats")) return null;
  const lang = langOf(recipient);
  const text = String(content || "").trim();
  if (!text) return null;
  return {
    token: recipient.fcm_token,
    notification: {
      title: senderName || WORDS.user[lang],
      body: text.length > MAX_BODY ? `${text.slice(0, MAX_BODY - 1)}…` : text,
    },
    data: { type: "chat_message", room_id: roomId },
    android: {
      // One notification per chat on the phone: a newer message replaces it.
      notification: { channelId: "give_and_take_channel", tag: `chat_${roomId}` },
    },
    apns: { payload: { aps: { "thread-id": `chat_${roomId}` } } },
  };
}

async function onChatMessage(roomId, msg) {
  if (!msg || msg.type !== "text") return 0;
  const senderId = msg.sender_id;
  if (!senderId || senderId === "system") return 0;
  const room = await db().collection("chat_rooms").doc(roomId).get();
  if (!room.exists) return 0;
  const members = (room.data().members || []).filter((m) => m && m !== senderId);
  if (members.length === 0) return 0;
  const sender = await db().collection("users").doc(senderId).get();
  const senderName = sender.exists ? sender.data().name || "" : "";
  let sent = 0;
  for (const uid of members) {
    const ref = db().collection("users").doc(uid);
    const snap = await ref.get();
    const message = buildChatPush({
      recipient: snap.exists ? snap.data() : null,
      senderName, content: msg.content, roomId,
    });
    if (!message) continue;
    try {
      await admin.messaging().send(message);
      sent++;
    } catch (e) {
      logger.error(`chatPush: push to ${uid} failed: ${e.message}`);
      if (e.code === "messaging/registration-token-not-registered" ||
          e.code === "messaging/invalid-registration-token") {
        await ref.update({ fcm_token: FieldValue.delete() });
      }
    }
  }
  return sent;
}

exports.onChatMessageCreated = onDocumentCreated(
  "chat_rooms/{roomId}/messages/{messageId}",
  async (event) => {
    const snap = event.data;
    if (!snap) return;
    await onChatMessage(event.params.roomId, snap.data());
  }
);

exports._internal = { buildChatPush, onChatMessage };
