/**
 * The app speaks Thai (default) and English; users pick one in Settings and
 * it is saved as users/{uid}.language. Push notifications and the errors
 * callable functions return use it.
 */
const admin = require("firebase-admin");
const { HttpsError } = require("firebase-functions/v2/https");

/** "en" or "th" for a users/{uid} document's data. */
function langOf(userData) {
  return userData && userData.language === "en" ? "en" : "th";
}

const PUSH = {
  new_offer: {
    th: (p) => ({ title: "มีข้อเสนอใหม่! 🎉", body: `${p.sender} ยื่นข้อเสนอแลกเปลี่ยนสำหรับ "${p.item}" ของคุณ` }),
    en: (p) => ({ title: "New offer! 🎉", body: `${p.sender} made an offer on your "${p.item}"` }),
  },
  new_request: {
    th: (p) => ({ title: "มีคนขอรับของของคุณ", body: `${p.sender} อยากได้ "${p.item}" ที่คุณให้ฟรี` }),
    en: (p) => ({ title: "Someone wants your item", body: `${p.sender} asked for your free "${p.item}"` }),
  },
  new_match: {
    th: (p) => ({ title: "เจอคู่แลกแล้ว!", body: `มีคนมี "${p.want}" ที่คุณอยากได้ และเขาก็อยากได้ของของคุณ` }),
    en: (p) => ({ title: "Match found!", body: `Someone has the "${p.want}" you want, and they want something of yours` }),
  },
  listing_banned: {
    th: (p) => ({ title: "ประกาศของคุณถูกระงับ", body: `"${p.item || "ประกาศ"}" ถูกระงับ: ${p.reason}` }),
    en: (p) => ({ title: "Your listing was suspended", body: `"${p.item || "Listing"}" was suspended: ${p.reason}` }),
  },
  listing_deleted: {
    th: (p) => ({ title: "ประกาศของคุณถูกลบ", body: `"${p.item || "ประกาศ"}" ถูกผู้ดูแลระบบลบ: ${p.reason}` }),
    en: (p) => ({ title: "Your listing was removed", body: `"${p.item || "Listing"}" was removed by an admin: ${p.reason}` }),
  },
  account_banned: {
    th: (p) => ({ title: "บัญชีของคุณถูกระงับ", body: `${p.days === null ? "ระงับถาวร" : `ระงับ ${p.days} วัน`}: ${p.reason}` }),
    en: (p) => ({ title: "Your account was suspended", body: `${p.days === null ? "Permanently" : `For ${p.days} days`}: ${p.reason}` }),
  },
  report_reviewed: {
    th: () => ({ title: "เราตรวจสอบรายงานของคุณแล้ว", body: "ขอบคุณที่ช่วยให้ Give & Take ปลอดภัยขึ้น" }),
    en: () => ({ title: "We reviewed your report", body: "Thanks for helping keep Give & Take safe" }),
  },
};

/** Fallback names used inside push texts. */
const WORDS = {
  user: { th: "ผู้ใช้งาน", en: "Someone" },
  yourItem: { th: "สิ่งของของคุณ", en: "item" },
};

/** { title, body } of push `kind` in `lang`. */
function pushText(kind, lang, params = {}) {
  const t = PUSH[kind];
  return (t[lang] || t.th)(params);
}

// Errors from the user-facing callables, Thai -> English.
const ERRORS_EN = {
  "กรุณาล็อกอินก่อนทำรายการ": "Please sign in first",
  "กรุณาล็อกอินก่อนใช้งาน": "Please sign in first",
  "กรุณาเข้าสู่ระบบ": "Please sign in",
  "ต้องระบุ userId": "userId is required",
  "ต้องระบุ offerId": "offerId is required",
  "ต้องระบุ listingId": "listingId is required",
  "กรุณาเขียนเหตุผลที่อยากได้ของชิ้นนี้": "Please write why you'd like this item",
  "เหตุผลยาวเกินไป": "Your reason is too long",
  "ของชิ้นนี้ไม่ได้ให้ฟรี": "This item isn't a giveaway",
  "ของชิ้นนี้ไม่พร้อมให้แล้ว": "This item is no longer available",
  "ขอรับของของตัวเองไม่ได้": "You can't request your own item",
  "คุณขอรับของชิ้นนี้ไปแล้ว": "You've already requested this item",
  "ข้อเสนอนี้ไม่ใช่คำขอรับของฟรี": "This isn't a giveaway request",
  "ข้อเสนอนี้เป็นคำขอรับของฟรี": "This is a giveaway request",
  "ต้องระบุ transactionId": "transactionId is required",
  "ต้องระบุ revieweeId": "revieweeId is required",
  "ต้องระบุ listingId": "listingId is required",
  "ต้องระบุรหัสยืนยัน": "Please enter the code",
  "ไม่พบผู้ใช้": "User not found",
  "ไม่พบผู้ใช้งานเป้าหมาย": "User not found",
  "ไม่พบบัญชีผู้ใช้": "Account not found",
  "ไม่พบข้อมูลผู้ใช้งาน": "User not found",
  "ไม่พบข้อมูลสัญญากองกลาง": "Escrow record not found",
  "ไม่พบข้อมูลข้อเสนอที่เกี่ยวข้อง": "The related offer wasn't found",
  "ไม่พบข้อมูลข้อเสนอ": "Offer not found",
  "ไม่พบข้อมูลธุรกรรม": "Trade not found",
  "ไม่พบข้อมูลสิ่งของ": "Item not found",
  "ไม่พบข้อมูลสิ่งของที่นำมาแลก": "The offered item wasn't found",
  "ไม่พบประกาศ": "Listing not found",
  "ไม่พบบัญชีผู้รับคอยน์": "The Coin receiver's account wasn't found",
  "ไม่พบบัญชีผู้จ่ายคอยน์": "The Coin payer's account wasn't found",
  "ไม่พบคู่สัญญาในดีลนี้": "The other person in this deal wasn't found",
  "ไม่สามารถให้คะแนนตัวเองได้": "You can't rate yourself",
  "คุณไม่มีสิทธิ์รีวิวดีลนี้": "You can't review this deal",
  "คะแนนต้องอยู่ระหว่าง 1-5": "The rating must be 1 to 5",
  "ไฟล์รูปใหญ่เกินไป": "That photo is too large",
  "รูปแบบไฟล์รูปไม่ถูกต้อง": "That photo format isn't supported",
  "กรุณาเพิ่มรูปสิ่งของอย่างน้อย 1 รูป": "Please add at least 1 photo",
  "กรุณายืนยันอีเมลก่อนใช้งานผู้ช่วย AI": "Please verify your email before using the AI assistant",
  "เกิดข้อผิดพลาดในการส่งรีวิว": "Couldn't send the review",
  "เกิดข้อผิดพลาดในการรับข้อเสนอ": "Couldn't accept the offer",
  "เกิดข้อผิดพลาดในการยืนยันรหัส": "Couldn't confirm the code",
  "เกิดข้อผิดพลาดในการยกเลิกการแลกเปลี่ยน": "Couldn't cancel the trade",
  "ส่วนต่างคอยน์ไม่ถูกต้อง": "The Coin difference isn't valid",
  "ยอดคอยน์ของฝั่งที่ต้องจ่ายไม่เพียงพอ": "Not enough Coins on the paying side",
  "สถานะไม่ใช่กำลังดำเนินการ": "This deal isn't in progress",
  "สถานะดีลไม่ถูกต้อง": "This deal is not in the right state",
  "รหัสยืนยันไม่ถูกต้อง": "Wrong code",
  "บัญชีนี้ถูกลบไปแล้ว": "This account was deleted",
  "บัญชีของคุณถูกระงับการใช้งาน": "Your account is suspended",
};

/** English text of a Thai error message; unknown messages stay as they are. */
function errorEn(message) {
  if (ERRORS_EN[message]) return ERRORS_EN[message];
  const m = /^ส่งรูปได้สูงสุด (\d+) รูป$/.exec(message);
  if (m) return `Up to ${m[1]} photos`;
  const r = /^ขอรับได้พร้อมกันสูงสุด (\d+) ชิ้น$/.exec(message);
  if (r) return `You can have up to ${r[1]} open requests at a time`;
  return message;
}

/** The caller's language, read only when an error needs it. */
async function callerLang(uid) {
  if (!uid) return "th";
  try {
    const snap = await admin.firestore().collection("users").doc(uid).get();
    return langOf(snap.data());
  } catch (_) {
    return "th";
  }
}

/**
 * Wraps an onCall handler so its HttpsErrors reach English-speaking users
 * in English. Codes and details are unchanged.
 */
function withLocalizedErrors(handler) {
  return async (request) => {
    try {
      return await handler(request);
    } catch (e) {
      if (e instanceof HttpsError && typeof e.message === "string") {
        const lang = await callerLang(request.auth && request.auth.uid);
        if (lang === "en") {
          const en = errorEn(e.message);
          if (en !== e.message) throw new HttpsError(e.code, en, e.details);
        }
      }
      throw e;
    }
  };
}

module.exports = { langOf, pushText, WORDS, errorEn, withLocalizedErrors, callerLang };
