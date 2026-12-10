// Tests storage.rules against the Firebase Rules test API (no emulator,
// nothing uploaded; needs a logged-in Firebase CLI):
//   node functions/test/storageRules.test.js
const fs = require("fs");
const os = require("os");
const path = require("path");
const { execSync } = require("child_process");

const PROJECT = "give-and-take-4d7d2";
const BUCKET = "give-and-take-4d7d2.firebasestorage.app";
const source = fs.readFileSync(path.join(__dirname, "..", "..", "storage.rules"), "utf8");
const A = "userA", B = "userB";
const MB = 1024 * 1024;

const cases = [];
const add = (name, expectation, uid, method, file, upload) => {
  const request = { auth: uid ? { uid } : null, path: `/b/${BUCKET}/o/${file}`, method };
  if (upload) request.resource = { name: file, bucket: BUCKET, size: upload.size, contentType: upload.contentType };
  cases.push({ name, tc: { expectation, request } });
};
const ALLOW = "ALLOW", DENY = "DENY";
const jpg = { size: 2 * MB, contentType: "image/jpeg" };

for (const dir of ["listing_images", "profile_images"]) {
  add(`${dir}: upload own photo`, ALLOW, A, "create", `${dir}/${A}_1700000000000_1.jpg`, jpg);
  add(`${dir}: upload under someone else's uid`, DENY, A, "create", `${dir}/${B}_1700000000000_1.jpg`, jpg);
  add(`${dir}: uid without the separator`, DENY, A, "create", `${dir}/${A}x_1.jpg`, jpg);
  add(`${dir}: signed out upload`, DENY, null, "create", `${dir}/${A}_1.jpg`, jpg);
  add(`${dir}: not an image`, DENY, A, "create", `${dir}/${A}_1.jpg`, { size: MB, contentType: "application/pdf" });
  add(`${dir}: 10 MB or more`, DENY, A, "create", `${dir}/${A}_1.jpg`, { size: 10 * MB, contentType: "image/jpeg" });
  add(`${dir}: overwrite an existing photo`, DENY, A, "update", `${dir}/${A}_1.jpg`, jpg);
  add(`${dir}: delete a photo`, DENY, A, "delete", `${dir}/${A}_1.jpg`);
  add(`${dir}: signed-in user views a photo`, ALLOW, B, "get", `${dir}/${A}_1.jpg`);
  add(`${dir}: signed out views a photo`, DENY, null, "get", `${dir}/${A}_1.jpg`);
  add(`${dir}: list the folder`, DENY, A, "list", `${dir}/x`);
}
add("other path: upload", DENY, A, "create", `misc/${A}_1.jpg`, jpg);
add("other path: read", DENY, A, "get", `misc/${A}_1.jpg`);

const token = () => {
  execSync("firebase projects:list", { stdio: "ignore" }); // refreshes the CLI token
  return JSON.parse(fs.readFileSync(path.join(os.homedir(), ".config/configstore/firebase-tools.json"), "utf8")).tokens.access_token;
};

(async () => {
  const res = await fetch(`https://firebaserules.googleapis.com/v1/projects/${PROJECT}:test`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token()}`, "Content-Type": "application/json" },
    body: JSON.stringify({ source: { files: [{ name: "storage.rules", content: source }] }, testSuite: { testCases: cases.map((c) => c.tc) } }),
  });
  const json = await res.json();
  if (!json.testResults) { console.log(JSON.stringify(json).slice(0, 2000)); process.exit(2); }
  let failed = 0;
  json.testResults.forEach((r, i) => {
    const ok = r.state === "SUCCESS";
    if (!ok) failed++;
    console.log((ok ? "PASS  " : "FAIL  ") + cases[i].tc.expectation.padEnd(5) + " " + cases[i].name +
      (ok ? "" : "   <-- " + (r.debugMessages || []).join(" ") + JSON.stringify(r.errorPosition || "")));
  });
  console.log(failed ? `${failed} of ${cases.length} FAILED` : `ALL ${cases.length} PASSED`);
  process.exit(failed ? 1 : 0);
})().catch((e) => { console.error(e); process.exit(2); });
