/**
 * Push preferences from Settings, stored on users/{uid} as
 * notification_prefs: { offers: bool, matches: bool }. A missing map or key
 * means "on", so users who never opened Settings keep getting pushes.
 * Report results and account notices ignore these and always send.
 *
 * @param {object|undefined} userData users/{uid} document data
 * @param {"offers"|"matches"} kind
 * @returns {boolean}
 */
function wantsPush(userData, kind) {
  const prefs = userData && userData.notification_prefs;
  return !(prefs && prefs[kind] === false);
}

module.exports = { wantsPush };
