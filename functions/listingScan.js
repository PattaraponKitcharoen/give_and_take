// AI check of every listing after it goes up, for the admin web. It never
// blocks or hides anything: posting stays instant, and admins filter on the
// result to decide what to ban or delete.
//
// listings/{id}.ai_review (written only here and by adminModerate; the app
// can't write it, see firestore.rules):
//   verdict:     "normal" | "unclear" | "suspicious"
//   reason:      one short Thai sentence for the admin
//   fingerprint: hash of what was scanned; a new scan runs only when the
//                title, description, category or photos change
//   model, scanned_at
//   failed:      true when the AI couldn't answer (stored as "unclear" so an
//                admin still looks at it)
//   Set by adminModerate "clear_ai_review" when an admin checked it:
//   verdict "normal", previous_verdict, cleared_by, cleared_at
const crypto = require("crypto");
const { onDocumentWritten } = require("firebase-functions/v2/firestore");
const { defineSecret } = require("firebase-functions/params");
const logger = require("firebase-functions/logger");
const { GoogleGenAI } = require("@google/genai");
const { FieldValue } = require("firebase-admin/firestore");

const geminiApiKey = defineSecret("GEMINI_API_KEY");

// Same models and order as estimateListing.js.
const MODELS = ["gemini-3.6-flash", "gemini-3.5-flash"];
const MODEL_TIMEOUT_MS = 45 * 1000;
// The first photos are enough to tell what the item is, and keep the cost down.
const MAX_IMAGES = 3;
const MAX_IMAGE_BYTES = 4 * 1024 * 1024;
const MIME_TYPES = ["image/jpeg", "image/png", "image/webp", "image/heic", "image/heif"];
const VERDICTS = ["normal", "unclear", "suspicious"];

const RESPONSE_SCHEMA = {
  type: "object",
  properties: {
    verdict: { type: "string", enum: VERDICTS },
    reason: { type: "string", description: "เหตุผลสั้น ๆ 1 ประโยค สำหรับผู้ดูแลระบบ" },
  },
  required: ["verdict", "reason"],
};

const SYSTEM_INSTRUCTION = `คุณช่วยผู้ดูแลระบบของแอป Give & Take (แอปแลกเปลี่ยนของมือสองของนักศึกษาและบุคลากร ม.อ. หาดใหญ่ ประเทศไทย) ตรวจประกาศที่ลงไปแล้ว
ดูรูปและข้อความของประกาศ แล้วจัดเป็น 1 ใน 3 แบบ:
- "normal": ของทั่วไปที่แลกเปลี่ยนได้ตามปกติ และรูปกับข้อความสอดคล้องกัน
- "unclear": ดูไม่ออกว่าเป็นของอะไร รูปไม่ชัดหรือไม่ใช่รูปสิ่งของ ข้อความกับรูปไม่ตรงกัน หรือข้อมูลน้อยเกินจะตัดสิน
- "suspicious": น่าจะผิดกฎหมายหรือไม่ควรแลกในแอปนี้ เช่น อาวุธ กระสุน วัตถุระเบิด ยาเสพติดและอุปกรณ์เสพ บุหรี่ไฟฟ้าและน้ำยา บุหรี่ แอลกอฮอล์ ยาที่ต้องสั่งโดยแพทย์ ของปลอมหรือละเมิดลิขสิทธิ์ เอกสารราชการหรือบัตรของผู้อื่น บัญชีออนไลน์ สัตว์มีชีวิตหรือสัตว์คุ้มครอง สื่อลามก รูปหรือข้อความหยาบคาย หลอกลวง หรือขายเงินสด/บริการแทนสิ่งของ
หลักการ:
- ตัดสินจากสิ่งที่เห็นและที่เขียนจริง อย่าเดาเกินหลักฐาน
- ของถูกกฎหมายที่ดูคล้ายของต้องห้าม (เช่น ปืนของเล่น มีดทำครัว ขวดเปล่า) ให้เป็น "normal" แต่ถ้าแยกไม่ออกให้เป็น "unclear"
- เหตุผลเขียนภาษาไทย สั้น 1 ประโยค บอกว่าเห็นอะไรถึงจัดแบบนั้น`;

const imageUrlsOf = (d) => [
  d.thumbnail_url,
  ...(Array.isArray(d.images) ? d.images.map((i) => (typeof i === "string" ? i : i && i.url)) : []),
].filter((u) => typeof u === "string" && u);

/** What the scan looks at; a new hash means a new scan. */
function fingerprintOf(d) {
  const photos = [...new Set(imageUrlsOf(d))].slice(0, MAX_IMAGES + 1);
  const text = [d.title || "", d.description || "", d.category || "", ...photos].join("\n");
  return crypto.createHash("sha256").update(text).digest("hex").slice(0, 32);
}

/** Whether this write needs a scan. Ours re-fires the trigger; it stops here. */
function needsScan(after) {
  if (!after || after.status !== "active") return false;
  return !after.ai_review || after.ai_review.fingerprint !== fingerprintOf(after);
}

function normalize(raw) {
  return {
    verdict: VERDICTS.includes(raw && raw.verdict) ? raw.verdict : "unclear",
    reason: String((raw && raw.reason) || "").trim().slice(0, 300),
  };
}

async function loadImage(url) {
  const res = await fetch(url, { signal: AbortSignal.timeout(15 * 1000) });
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  const mimeType = (res.headers.get("content-type") || "").split(";")[0].trim();
  if (!MIME_TYPES.includes(mimeType)) throw new Error(`type ${mimeType || "unknown"}`);
  const buf = Buffer.from(await res.arrayBuffer());
  if (buf.length > MAX_IMAGE_BYTES) throw new Error("too large");
  return { type: "image", data: buf.toString("base64"), mime_type: mimeType };
}

async function askModel(d) {
  // The thumbnail is a smaller copy of the first photo; prefer the photos.
  const photos = Array.isArray(d.images) && d.images.length
    ? imageUrlsOf({ images: d.images })
    : imageUrlsOf(d);
  const images = (await Promise.all(photos.slice(0, MAX_IMAGES).map((u) => loadImage(u).catch((e) => {
    logger.warn(`listingScan: skipped a photo: ${e.message}`);
    return null;
  })))).filter(Boolean);

  const text = [
    `ชื่อ: ${String(d.title || "-").slice(0, 200)}`,
    `หมวด: ${d.category || "-"}`,
    `รายละเอียด: ${String(d.description || "-").slice(0, 1500)}`,
    images.length ? `รูป ${images.length} รูปแนบมาด้านล่าง` : "ไม่มีรูป",
  ].join("\n");

  const client = new GoogleGenAI({ apiKey: geminiApiKey.value() });
  const req = {
    system_instruction: SYSTEM_INSTRUCTION,
    input: [{ type: "text", text }, ...images],
    response_format: { type: "text", mime_type: "application/json", schema: RESPONSE_SCHEMA },
    generation_config: { thinking_level: "low" },
    store: false,
  };
  let lastError = null;
  for (const model of MODELS) {
    try {
      const interaction = await Promise.race([
        client.interactions.create({ model, ...req }),
        new Promise((_, reject) => setTimeout(
          () => reject(new Error(`timeout after ${MODEL_TIMEOUT_MS} ms`)), MODEL_TIMEOUT_MS)),
      ]);
      return { ...normalize(JSON.parse(interaction.output_text || "{}")), model };
    } catch (error) {
      lastError = error;
      logger.warn(`listingScan: ${model} failed: ${error.message}`);
    }
  }
  throw lastError || new Error("no model answered");
}

exports.onListingWrittenForScan = onDocumentWritten(
  { document: "listings/{listingId}", secrets: [geminiApiKey], timeoutSeconds: 120, memory: "512MiB" },
  async (event) => {
    const after = event.data && event.data.after && event.data.after.exists ? event.data.after.data() : null;
    if (!needsScan(after)) return;
    const listingId = event.params.listingId;
    const fingerprint = fingerprintOf(after);

    let review;
    try {
      review = await askModel(after);
    } catch (error) {
      logger.error(`listingScan ${listingId}: ${error.message}`);
      review = { verdict: "unclear", reason: "AI สแกนไม่สำเร็จ กรุณาตรวจเอง", model: null, failed: true };
    }
    const ref = event.data.after.ref;
    // Skip if the listing was deleted or edited while the AI was thinking;
    // the newer write has its own scan.
    const now = await ref.get();
    if (!now.exists || fingerprintOf(now.data()) !== fingerprint) return;
    await ref.update({
      ai_review: { ...review, fingerprint, scanned_at: FieldValue.serverTimestamp() },
    });
    logger.info(`listingScan ${listingId}: ${review.verdict}`);
  }
);

exports._internal = { fingerprintOf, needsScan, normalize, imageUrlsOf, VERDICTS };
