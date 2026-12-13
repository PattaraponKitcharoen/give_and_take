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
  if ((r = m(r'^(.+) ได้ยกเลิกการแลกเปลี่ยน ระบบได้ทำการคืนสิ่งของและ(?:เหรียญ|คอยน์)เรียบร้อยแล้ว$')) !=
      null) {
    return t.sysTradeCancelled(r!.group(1)!);
  }
  if ((r = m(r'^(.+) ตกลงให้ของชิ้นนี้แล้ว นัดส่งของกันได้เลย$')) != null) {
    return t.sysGiveawayChosen(r!.group(1)!);
  }
  return switch (content) {
    'สิ่งของในข้อเสนอนี้ถูกลบออกจากระบบแล้ว' => t.sysItemDeleted,
    'อีกฝ่ายลบบัญชีแล้ว ข้อเสนอนี้ถูกยกเลิก' => t.sysAccountDeleted,
    'ยื่นข้อเสนอแลกเปลี่ยนสิ่งของใหม่' => t.sysNewOffer,
    'ขอรับของฟรี' => t.sysNewRequest,
    'เจ้าของเลือกผู้รับคนอื่นแล้ว ขอบคุณที่สนใจนะ' => t.sysGiveawayTaken,
    _ => content,
  };
}

/// Coin history descriptions are stored in Thai (old ones say เหรียญ,
/// newer ones คอยน์). Shows the known ones in the reader's language.
String walletText(AppLocalizations t, String description) {
  final d = description.replaceAll('เหรียญ', 'คอยน์');
  return switch (d) {
    'หักคอยน์เข้ากองกลางสำหรับข้อเสนอแลกเปลี่ยน' => t.walletEscrowHold,
    'ได้รับคอยน์จากระบบกองกลาง (แลกเปลี่ยนสำเร็จ)' => t.walletEscrowReceived,
    'คืนคอยน์จากระบบกองกลาง (ยกเลิกการแลกเปลี่ยน)' => t.walletEscrowRefund,
    _ => d,
  };
}
