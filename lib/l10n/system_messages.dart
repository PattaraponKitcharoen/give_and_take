import 'l10n.dart';

/// Chat messages written by the app or Cloud Functions ("X declined this
/// offer", ...) are stored in Thai. This shows one in the reader's language,
/// old messages included. Anything it doesn't recognise (people's own
/// messages) comes back unchanged.
String chatText(AppLocalizations t, String content) {
  RegExpMatch? m(String pattern) => RegExp(pattern).firstMatch(content);
  RegExpMatch? r;
  if ((r = m(r'^(.+) เสนอต่อรอง: ยินดีจ่ายเพิ่ม (\d+) Coins$')) != null) {
    return t.sysCounterPay(r!.group(1)!, r.group(2)!);
  }
  if ((r = m(r'^(.+) เสนอต่อรอง: ขอรับเงินเพิ่ม (\d+) Coins$')) != null) {
    return t.sysCounterAsk(r!.group(1)!, r.group(2)!);
  }
  if ((r = m(r'^(.+) ได้ยกเลิกข้อเสนอนี้แล้ว$')) != null) {
    return t.sysOfferCancelled(r!.group(1)!);
  }
  if ((r = m(r'^(.+) ได้ปฏิเสธข้อเสนอนี้แล้ว$')) != null) {
    return t.sysOfferDeclined(r!.group(1)!);
  }
  if ((r = m(r'^(.+) ได้ตกลงรับข้อเสนอแลกเปลี่ยนแล้ว$')) != null) {
    return t.sysOfferAccepted(r!.group(1)!);
  }
  if ((r = m(r'^(.+) ได้ยกเลิกการแลกเปลี่ยน ระบบได้ทำการคืนสิ่งของและเหรียญเรียบร้อยแล้ว$')) !=
      null) {
    return t.sysTradeCancelled(r!.group(1)!);
  }
  return switch (content) {
    'สิ่งของในข้อเสนอนี้ถูกลบออกจากระบบแล้ว' => t.sysItemDeleted,
    'อีกฝ่ายลบบัญชีแล้ว ข้อเสนอนี้ถูกยกเลิก' => t.sysAccountDeleted,
    'ยื่นข้อเสนอแลกเปลี่ยนสิ่งของใหม่' => t.sysNewOffer,
    _ => content,
  };
}
