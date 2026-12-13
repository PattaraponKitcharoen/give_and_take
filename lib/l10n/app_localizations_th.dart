// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get about => 'เกี่ยวกับ';

  @override
  String get aboutThisItem => 'รายละเอียดสิ่งของ';

  @override
  String get academicLevelHint => 'เลือกชั้นปีหรือระดับการศึกษา';

  @override
  String get academicLevelLabel => 'ชั้นปี';

  @override
  String get acceptAndCreate => 'ยอมรับและสร้างบัญชี';

  @override
  String get acceptOffer => 'ยอมรับข้อเสนอ';

  @override
  String get acceptOfferFailed =>
      'เกิดข้อผิดพลาดในการรับข้อเสนอ กรุณาลองใหม่อีกครั้ง';

  @override
  String get acceptTermsFirst => 'กรุณายอมรับเงื่อนไขและข้อตกลงการใช้งาน';

  @override
  String get account => 'บัญชี';

  @override
  String get accountBannedPermanent =>
      'บัญชีนี้ถูกระงับการใช้งานถาวร หากคิดว่าเป็นความผิดพลาด กรุณาติดต่อผู้ดูแลระบบ';

  @override
  String get accountDeleted => 'ลบบัญชีเรียบร้อยแล้ว';

  @override
  String get accountNotCreatedTerms =>
      'ยังไม่ได้สร้างบัญชี ต้องยอมรับข้อตกลงก่อนจึงจะใช้งานได้';

  @override
  String get accountSuspended => 'บัญชีของคุณถูกระงับ';

  @override
  String get activeNegotiations => 'ดีลที่กำลังคุย';

  @override
  String get activeTradesBlockDelete =>
      'คุณยังมีการแลกที่ตกลงแล้วแต่ยังไม่เสร็จ กรุณาส่งมอบหรือยกเลิกให้เรียบร้อยก่อนลบบัญชี';

  @override
  String activeTradesBlockDeleteCount(int count) {
    return 'คุณยังมีการแลกที่ตกลงแล้วแต่ยังไม่เสร็จ $count รายการ กรุณาส่งมอบหรือยกเลิกให้เรียบร้อยก่อนลบบัญชี';
  }

  @override
  String get add => 'เพิ่ม';

  @override
  String get addCoins => 'แถมคอยน์';

  @override
  String get addFailedRetry => 'เพิ่มไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get addItem => 'ลงของ';

  @override
  String get addItemPhoto => 'เพิ่มรูปสินค้า';

  @override
  String get addPhotoFirst => 'กรุณาเพิ่มรูปสินค้าอย่างน้อย 1 รูป';

  @override
  String get addPhotoForAi => 'เพิ่มรูปเพื่อให้ AI ช่วยกรอกข้อมูล';

  @override
  String get addWishEmpty => 'เพิ่มสิ่งที่อยากได้ แล้วระบบจะหาคู่แลกให้';

  @override
  String get aiEstimateFailed => 'ผู้ช่วย AI ประเมินไม่สำเร็จ กรุณาลองใหม่';

  @override
  String get aiFilled => 'AI กรอกข้อมูลให้แล้ว ตรวจสอบและแก้ไขได้ก่อนโพสต์';

  @override
  String get aiHelpFill => 'ให้ AI ช่วยกรอกข้อมูลและประเมินมูลค่า';

  @override
  String get aiNoEstimate => 'AI ประเมินมูลค่าไม่ได้';

  @override
  String aiSuggests(int coins, int min, int max) {
    return 'AI แนะนำ $coins คอยน์ (ช่วง $min–$max)';
  }

  @override
  String get aiWorking => 'AI กำลังดูรูปและประเมินมูลค่า… อาจใช้เวลาสักครู่';

  @override
  String get allChatsRead => 'อ่านครบทุกแชตแล้ว';

  @override
  String get allNotificationsRead => 'อ่านการแจ้งเตือนทั้งหมดแล้ว';

  @override
  String get alreadyReviewed => 'คุณได้รีวิวดีลนี้แล้ว';

  @override
  String get alwaysSentNote =>
      'ผลการรายงานและการแจ้งเตือนเกี่ยวกับบัญชีจะส่งถึงคุณเสมอ';

  @override
  String get and => ' และ ';

  @override
  String get andTheyWant => '\nและเขาก็อยากได้ ';

  @override
  String get androidNotifPath =>
      'เปิดได้ที่ การตั้งค่าเครื่อง › แอป › Give & Take › การแจ้งเตือน';

  @override
  String appVersion(String version) {
    return 'Give & Take · เวอร์ชัน $version';
  }

  @override
  String get appleUserFallback => 'ผู้ใช้ Apple';

  @override
  String get approxLocationNote =>
      'คนอื่นจะเห็นเป็นระยะโดยประมาณ (~1 กม.) ไม่เห็นตำแหน่งจริง';

  @override
  String get askCoins => 'ขอคอยน์เพิ่ม';

  @override
  String get balanceTrade => 'ปรับสมดุลการแลก';

  @override
  String get bannedByAdmin => 'ถูกระงับโดยผู้ดูแลระบบ';

  @override
  String get bannerGiveawayChip => 'ให้ฟรี';

  @override
  String get bannerGiveawayHeadline =>
      'พื้นที่แห่งการให้\nของที่คุณไม่ใช้ อาจเป็นของที่ใครกำลังตามหา';

  @override
  String get bannerMatchChip => 'แมตช์';

  @override
  String get bannerMatchHeadline =>
      'แลกตามความต้องการ\nบอกสิ่งที่อยากได้ เราหาคู่แลกให้';

  @override
  String get bannerStudentChip => 'นักศึกษา';

  @override
  String get bannerStudentHeadline =>
      'ตลาดนักศึกษา\nแลกเปลี่ยนกับเพื่อนนักศึกษาเท่านั้น';

  @override
  String get bioHint => 'เล่าเกี่ยวกับตัวคุณ หรือของที่อยากแลก';

  @override
  String get bioLabel => 'แนะนำตัว';

  @override
  String get camera => 'กล้อง';

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get cancelDeal => 'ยกเลิกดีลนี้';

  @override
  String get cancelTradeFailed =>
      'ยกเลิกการแลกเปลี่ยนไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';

  @override
  String get cannotAcceptOffer => 'ไม่สามารถรับข้อเสนอนี้ได้';

  @override
  String get catBooks => 'หนังสือ & เครื่องเขียน';

  @override
  String get catFashion => 'แฟชั่น & เครื่องแต่งกาย';

  @override
  String get catGames => 'เกม & ของเล่น';

  @override
  String get catGeneral => 'ทั่วไป';

  @override
  String get catHealth => 'สุขภาพ & ความงาม';

  @override
  String get catHome => 'ของใช้ในบ้าน & เฟอร์นิเจอร์';

  @override
  String get catIt => 'อุปกรณ์ไอที & แก็ดเจ็ต';

  @override
  String get catMusic => 'ดนตรี & ศิลปะ';

  @override
  String get catOther => 'อื่นๆ';

  @override
  String get catPets => 'อุปกรณ์สัตว์เลี้ยง';

  @override
  String get catSports => 'กีฬา & กิจกรรมกลางแจ้ง';

  @override
  String get catVehicles => 'ยานพาหนะ & อะไหล่';

  @override
  String get catWishlist => 'รายการโปรด';

  @override
  String get categories => 'หมวดหมู่';

  @override
  String get category => 'หมวดหมู่';

  @override
  String get changePassword => 'เปลี่ยนรหัสผ่าน';

  @override
  String get changePasswordSubtitle => 'ส่งลิงก์ตั้งรหัสใหม่ไปที่อีเมล';

  @override
  String get changedMindReason => 'เปลี่ยนใจไม่แลกแล้ว';

  @override
  String get chat => 'ห้องแชต';

  @override
  String get chatGone => 'ไม่พบห้องแชตนี้ อาจถูกลบไปแล้ว';

  @override
  String get chatNotFound => 'ห้องแชต (ไม่พบข้อมูล)';

  @override
  String get chatPartner => 'คู่สนทนา';

  @override
  String get chatRead => 'อ่านแล้ว';

  @override
  String get chooseCategories => 'เลือกหมวดหมู่';

  @override
  String get chooseCategory => 'เลือกหมวดหมู่';

  @override
  String get chooseCategoryFirst => 'กรุณาเลือกหมวดหมู่';

  @override
  String get chooseConditionFirst => 'กรุณาเลือกสภาพสินค้า';

  @override
  String get chooseManyCategories => 'เลือกได้มากกว่า 1 หมวด';

  @override
  String get close => 'ปิด';

  @override
  String get closeSearch => 'ปิดการค้นหา';

  @override
  String get coinEntry => 'รายการคอยน์';

  @override
  String get coinEscrowLock => 'กันคอยน์เข้ากองกลาง';

  @override
  String get coinHistory => 'ประวัติคอยน์';

  @override
  String get coinReceived => 'ได้รับคอยน์';

  @override
  String get coinRefund => 'คืนคอยน์';

  @override
  String get coinValue => 'มูลค่าคอยน์';

  @override
  String coinsCount(String n) {
    return '$n คอยน์';
  }

  @override
  String get coinsUnit => 'คอยน์';

  @override
  String get condGood => 'มือสองสภาพดี';

  @override
  String get condLikeNew => 'มือสองสภาพนางฟ้า';

  @override
  String get condNew => 'มือหนึ่ง';

  @override
  String get condWorn => 'มือสองเสียหายเล็กน้อย';

  @override
  String get condition => 'สภาพ';

  @override
  String get conditionTip =>
      'การระบุสภาพตามจริงจะช่วยให้การแลกเปลี่ยนเป็นไปอย่างราบรื่น';

  @override
  String get conditionUnknown => 'ไม่ระบุสภาพ';

  @override
  String get confidenceHigh => 'มั่นใจสูง';

  @override
  String get confidenceLow => 'มั่นใจต่ำ ควรตรวจสอบ';

  @override
  String get confidenceMedium => 'มั่นใจปานกลาง';

  @override
  String get confirm => 'ยืนยัน';

  @override
  String get confirmAppleDelete => 'ยืนยันด้วย Apple และลบบัญชี';

  @override
  String get confirmGoogleDelete => 'ยืนยันด้วย Google และลบบัญชี';

  @override
  String get confirmPasswordLabel => 'ยืนยันรหัสผ่าน';

  @override
  String get confirmStartChat => 'ยืนยันและเริ่มแชต';

  @override
  String get contactTeam => 'ติดต่อทีมงาน';

  @override
  String get continueWithApple => 'ดำเนินการต่อด้วย Apple';

  @override
  String get continueWithGoogle => 'ดำเนินการต่อด้วย Google';

  @override
  String get counter => 'ต่อรอง';

  @override
  String get counterOfferFailed => 'ยื่นข้อเสนอต่อรองไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get counterOfferSubtitle => 'ปรับเปลี่ยนข้อเสนอของคุณ';

  @override
  String get counterOfferTitle => 'ต่อรองข้อเสนอ';

  @override
  String get counterSent => 'ส่งข้อเสนอต่อรองเรียบร้อยแล้ว';

  @override
  String get cover => 'ปก';

  @override
  String get coverPhoto => 'รูปหน้าปก';

  @override
  String get createAccount => 'สร้างบัญชี';

  @override
  String get createAccountSubtitle => 'เข้าร่วมตลาดแลกของ แลกสิ่งที่คุณมี';

  @override
  String get createOfferFailed => 'สร้างข้อเสนอไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get cropPhoto => 'ครอปรูปภาพ';

  @override
  String get cropProfilePhoto => 'ครอบตัดรูปโปรไฟล์';

  @override
  String get currentLocation => 'ตำแหน่งปัจจุบัน';

  @override
  String get currentPassword => 'รหัสผ่านปัจจุบัน';

  @override
  String daysAgo(int n) {
    return '$n วันที่แล้ว';
  }

  @override
  String get dealAgreed => 'ตกลงแลกเปลี่ยนแล้ว';

  @override
  String get dealStatusInvalid => 'สถานะดีลไม่ถูกต้อง';

  @override
  String get dealUpdated => 'มีการอัปเดตใหม่ในดีลนี้';

  @override
  String get decline => 'ไม่ยอมรับ';

  @override
  String get defaultUserName => 'ผู้ใช้งาน';

  @override
  String get delCoins => 'คอยน์คงเหลือทั้งหมด';

  @override
  String get delListings => 'ประกาศที่ยังไม่ได้แลก พร้อมรูปภาพ';

  @override
  String get delOffers =>
      'ข้อเสนอที่ยังรอตอบ (ระบบจะยกเลิกและแจ้งอีกฝ่ายในแชต)';

  @override
  String get delPersonal =>
      'ข้อมูลส่วนตัว: ชื่อ อีเมล เบอร์โทร รูปโปรไฟล์ และข้อมูลแนะนำตัว';

  @override
  String get delWants => 'สิ่งที่อยากได้ และคู่แลกที่ระบบจับให้';

  @override
  String get delete => 'ลบ';

  @override
  String get deleteAccount => 'ลบบัญชี';

  @override
  String get deleteAccountFailed => 'ลบบัญชีไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';

  @override
  String get deleteChat => 'ลบแชต';

  @override
  String get deleteChatFailed => 'ไม่สามารถลบห้องสนทนานี้ได้';

  @override
  String get deleteChatMessage =>
      'ข้อความทั้งหมดในห้องนี้จะหายไป และกู้คืนไม่ได้';

  @override
  String get deleteChatTitle => 'ลบห้องแชตนี้?';

  @override
  String get deleteConfirmWord => 'ลบบัญชี';

  @override
  String get deleteDraft => 'ลบแบบร่าง';

  @override
  String get deleteDraftMessage =>
      'แบบร่างและรูปในแบบร่างนี้จะถูกลบออกจากเครื่อง';

  @override
  String get deleteDraftTitle => 'ลบแบบร่างนี้?';

  @override
  String get deleteFailedRetry => 'ลบไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get deleteIrreversible => 'การลบบัญชีย้อนกลับไม่ได้';

  @override
  String get deleteItem => 'ลบสิ่งของ';

  @override
  String get deleteItemMessage =>
      'ข้อเสนอที่เกี่ยวข้องทั้งหมดจะถูกยกเลิกด้วย และกู้คืนไม่ได้';

  @override
  String get deleteItemTitle => 'ลบสิ่งของชิ้นนี้?';

  @override
  String get deleteNotes =>
      'ถ้ามีการแลกที่ตกลงแล้วแต่ยังไม่ส่งมอบ ต้องส่งมอบหรือยกเลิกให้เรียบร้อยก่อน\nหากสมัครใหม่ด้วยอีเมลเดิม จะไม่ได้รับคอยน์เริ่มต้นอีก';

  @override
  String get deletePermanently => 'ลบบัญชีถาวร';

  @override
  String get deletedItem => 'สิ่งของที่ถูกลบแล้ว';

  @override
  String get deletedShort => 'ถูกลบไปแล้ว';

  @override
  String get describeItemHint =>
      'อธิบายสิ่งของของคุณ เช่น แบรนด์, อายุการใช้งาน, ตำหนิ...';

  @override
  String get details => 'รายละเอียด';

  @override
  String get deviceNotifications => 'การแจ้งเตือนของเครื่อง';

  @override
  String get directTradeNoCoins =>
      'ใช้สิ่งของแลกเปลี่ยนกันโดยตรง ไม่มีการใช้คอยน์';

  @override
  String get discard => 'ลบทิ้ง';

  @override
  String get discardChanges => 'ไม่บันทึกการแก้ไข';

  @override
  String get displayNameLabel => 'ชื่อที่แสดง';

  @override
  String distanceKm(String km) {
    return '~$km กม.';
  }

  @override
  String get distanceUnder1 => '< 1 กม.';

  @override
  String get done => 'ตกลง';

  @override
  String get draft => 'แบบร่าง';

  @override
  String get draftSaveFailed => 'บันทึกแบบร่างไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get draftSaved => 'บันทึกแบบร่างแล้ว ดูได้ที่ ประกาศของฉัน > แบบร่าง';

  @override
  String draftWithCount(int n) {
    return 'แบบร่าง ($n)';
  }

  @override
  String get editItem => 'แก้ไขสิ่งของ';

  @override
  String get editProfile => 'แก้ไขโปรไฟล์';

  @override
  String get editProfileSubtitle => 'ชื่อ รูป แนะนำตัว เบอร์โทร';

  @override
  String get email => 'อีเมล';

  @override
  String get emailAddress => 'อีเมล';

  @override
  String get emailHint => 'email@example.com';

  @override
  String get emailInUse => 'อีเมลนี้ถูกใช้งานในระบบแล้ว';

  @override
  String get emailLabel => 'อีเมล';

  @override
  String get emailTooOften => 'ส่งอีเมลบ่อยเกินไป กรุณารอสักครู่';

  @override
  String get emailUsesOtherMethod =>
      'อีเมลนี้สมัครไว้ด้วยวิธีอื่น กรุณาเข้าสู่ระบบด้วยวิธีที่เคยใช้';

  @override
  String get enterOtherCode => 'กรอกรหัสของอีกฝ่าย';

  @override
  String errorNewline(String detail) {
    return 'เกิดข้อผิดพลาด:\n$detail';
  }

  @override
  String errorWithDetail(String detail) {
    return 'เกิดข้อผิดพลาด: $detail';
  }

  @override
  String errorWithDetailShort(String detail) {
    return 'เกิดข้อผิดพลาด: $detail';
  }

  @override
  String get escrowNotFound => 'ไม่พบข้อมูลสัญญากองกลาง';

  @override
  String get estimatedValue => 'มูลค่าประเมิน';

  @override
  String get estimatedValueCoins => 'ราคาประเมิน (คอยน์)';

  @override
  String get estimatedValueHint =>
      'ช่วยให้ผู้อื่นคำนวณการใช้คอยน์เพื่อชดเชยส่วนต่างได้';

  @override
  String get facDentistry => 'ทันตแพทยศาสตร์';

  @override
  String get facEngineering => 'วิศวกรรมศาสตร์';

  @override
  String get facLiberalArts => 'ศิลปศาสตร์';

  @override
  String get facManagement => 'วิทยาการจัดการ';

  @override
  String get facMedicine => 'แพทยศาสตร์';

  @override
  String get facNaturalResources => 'ทรัพยากรธรรมชาติ';

  @override
  String get facNursing => 'พยาบาลศาสตร์';

  @override
  String get facPharmacy => 'เภสัชศาสตร์';

  @override
  String get facScience => 'วิทยาศาสตร์';

  @override
  String get facultyHint => 'เลือกคณะของคุณ';

  @override
  String get facultyLabel => 'คณะ';

  @override
  String get faq => 'คำถามที่พบบ่อย';

  @override
  String get faq1A =>
      'คอยน์เสมือนในแอป ไม่ใช่เงินจริง ใช้ชดเชยส่วนต่างเวลามูลค่าของสองฝั่งไม่เท่ากัน';

  @override
  String get faq1Q => 'คอยน์คืออะไร';

  @override
  String get faq2A =>
      'ถ้ายกเลิกก่อนยืนยันการรับของ คอยน์ที่กันไว้จะคืนให้เจ้าของเดิมเต็มจำนวน';

  @override
  String get faq2Q => 'ถ้ายกเลิกดีลกลางทาง คอยน์จะเป็นยังไง';

  @override
  String get faq3A =>
      'ของที่อยู่ระหว่างแลกเปลี่ยนจะถูกล็อกไว้จนกว่าดีลจะจบหรือถูกยกเลิก';

  @override
  String get faq3Q => 'ทำไมแก้ไขหรือลบของบางชิ้นไม่ได้';

  @override
  String get faq4A =>
      'ระบุคณะและชั้นปีในหน้าแก้ไขโปรไฟล์ แล้วจะเห็นตลาดนักศึกษาและได้ป้ายหมวกบนโปรไฟล์';

  @override
  String get faq4Q => 'ป้ายนักศึกษาได้มายังไง';

  @override
  String get favoriteSaveFailed =>
      'บันทึกรายการโปรดไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';

  @override
  String get fetchError => 'เกิดข้อผิดพลาดในการดึงข้อมูล';

  @override
  String get fillAllFields => 'กรุณากรอกข้อมูลให้ครบทุกช่อง';

  @override
  String get fillAllInfo => 'กรุณากรอกข้อมูลให้ครบถ้วน';

  @override
  String get fillEmailPassword => 'กรุณากรอกอีเมลและรหัสผ่านให้ครบถ้วน';

  @override
  String get filterAccepted => 'ตอบรับ';

  @override
  String get filterActiveTrades => 'กำลังแลก';

  @override
  String get filterAll => 'ทั้งหมด';

  @override
  String get filterCancelled => 'ยกเลิก';

  @override
  String get filterCompleted => 'สำเร็จแล้ว';

  @override
  String get filterPending => 'รอตอบ';

  @override
  String get filterRejected => 'ปฏิเสธ';

  @override
  String get filterUnread => 'ยังไม่อ่าน';

  @override
  String get firstLoginTermsIntro =>
      'นี่เป็นการเข้าใช้งานครั้งแรกของบัญชีนี้ กรุณาอ่านข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัวให้จบ ก่อนกดยอมรับเพื่อสร้างบัญชี';

  @override
  String forItem(String item) {
    return 'สำหรับสิ่งของ: $item';
  }

  @override
  String get forgotPassword => 'ลืมรหัสผ่าน?';

  @override
  String foundMatches(int n) {
    return 'เจอ $n แมตช์';
  }

  @override
  String get free => 'ฟรี';

  @override
  String fromReviews(int n) {
    return 'จาก $n รีวิว';
  }

  @override
  String get fullNameHint => 'ชื่อของคุณ';

  @override
  String get fullNameLabel => 'ชื่อ';

  @override
  String get gallery => 'คลังภาพ';

  @override
  String get getStarted => 'เริ่มเลย';

  @override
  String get giveCoins => 'แถมคอยน์';

  @override
  String get giveToThisPerson => 'ให้คนนี้';

  @override
  String get giveawayChosen => 'ได้รับเลือกแล้ว นัดรับของได้เลย';

  @override
  String get giveawayHandedOver => 'ส่งมอบสำเร็จ';

  @override
  String get giveawayItems => 'ของให้ฟรี';

  @override
  String get giveawayPostHint =>
      'ไม่ต้องใช้คอยน์ คนที่อยากได้จะส่งคำขอพร้อมเหตุผล แล้วคุณเลือกเองว่าจะให้ใคร';

  @override
  String get giveawayRequest => 'คำขอรับของฟรี';

  @override
  String get giveawayTag => 'ขอรับฟรี';

  @override
  String get giveawayValueNote => 'ของชิ้นนี้ให้ฟรี';

  @override
  String get gotIt => 'เข้าใจแล้ว';

  @override
  String get gpsOff => 'กรุณาเปิดบริการตำแหน่ง (GPS) ในเครื่องของคุณ';

  @override
  String get handoverMessage => 'ขอรหัส 6 หลักจากอีกฝ่ายตอนได้รับของแล้ว';

  @override
  String get handoverTitle => 'ยืนยันการรับของ';

  @override
  String get haveAccount => 'มีบัญชีอยู่แล้ว? ';

  @override
  String get help => 'ช่วยเหลือ';

  @override
  String get hiddenWhileBanned => 'ซ่อนไว้ระหว่างที่บัญชีของคุณถูกระงับ';

  @override
  String hoursAgo(int n) {
    return '$n ชม.ที่แล้ว';
  }

  @override
  String get howToUse => 'วิธีใช้งาน';

  @override
  String get howToUseSubtitle => 'ดูหน้าแนะนำและทัวร์แต่ละหน้าอีกครั้ง';

  @override
  String get iAgreeTo => 'ฉันยอมรับ';

  @override
  String get inTradeLocked => 'อยู่ระหว่างแลกเปลี่ยน แก้ไขหรือลบไม่ได้';

  @override
  String get inTradeNow => 'กำลังแลกเปลี่ยนอยู่';

  @override
  String get invalidEmail => 'รูปแบบอีเมลไม่ถูกต้อง';

  @override
  String get itemDeleted => 'สิ่งของถูกลบไปแล้ว';

  @override
  String get itemDeletedOffersCancelled =>
      'ลบสิ่งของและยกเลิกข้อเสนอที่เกี่ยวข้องเรียบร้อย';

  @override
  String get itemDetails => 'รายละเอียดสิ่งของ';

  @override
  String get itemForItem => 'แลกของต่อของ';

  @override
  String get itemInTradeMessage =>
      'คุณมีข้อเสนอกับสินค้าชิ้นนี้ที่ยังไม่จบ ดูความคืบหน้าได้ในห้องแชต';

  @override
  String get itemInTradeTitle => 'สินค้านี้กำลังแลกเปลี่ยนอยู่';

  @override
  String get itemName => 'ชื่อสิ่งของ';

  @override
  String get itemUnavailable => 'สิ่งของนี้ไม่พร้อมแลก';

  @override
  String itemsCount(int n) {
    return '$n ชิ้น';
  }

  @override
  String get itemsOnly => 'แลกของเท่านั้น';

  @override
  String get justNow => 'เมื่อสักครู่';

  @override
  String get keepAsDraftMessage =>
      'ของชิ้นนี้ยังไม่ได้โพสต์ เก็บเป็นแบบร่างไว้แล้วกลับมาโพสต์ทีหลังได้ หรือจะลบทิ้งก็ได้';

  @override
  String get keepAsDraftTitle => 'เก็บเป็นแบบร่างไว้ไหม?';

  @override
  String get keepEditing => 'แก้ต่อ';

  @override
  String get keptChats =>
      'แชต รีวิว และประวัติการแลกที่อีกฝ่ายยังต้องใช้ โดยจะแสดงชื่อคุณเป็น \"ผู้ใช้ที่ลบบัญชีแล้ว\"';

  @override
  String get language => 'ภาษา';

  @override
  String lastEdited(String date) {
    return 'แก้ไขล่าสุด $date';
  }

  @override
  String get later => 'ไว้ทีหลัง';

  @override
  String get loadError => 'เกิดข้อผิดพลาดในการโหลดข้อมูล';

  @override
  String get loadFailedRetry => 'โหลดข้อมูลไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get loadingDeal => 'กำลังโหลดข้อมูลดีล…';

  @override
  String get locationDenied =>
      'ไม่สามารถอัปเดตได้เนื่องจากคุณปฏิเสธการเข้าถึงตำแหน่ง';

  @override
  String get locationDeniedForever =>
      'การเข้าถึงตำแหน่งถูกปฏิเสธถาวร กรุณาไปเปิดในการตั้งค่าของเครื่อง';

  @override
  String get locationFailed => 'หาตำแหน่งไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get locationFailedCheckGps =>
      'หาตำแหน่งไม่สำเร็จ ตรวจสอบว่าเปิด GPS และอนุญาตการเข้าถึงตำแหน่ง';

  @override
  String get login => 'เข้าสู่ระบบ';

  @override
  String get loginFailed => 'เกิดข้อผิดพลาดในการเข้าสู่ระบบ';

  @override
  String get logout => 'ออกจากระบบ';

  @override
  String get logoutConfirmMessage =>
      'ออกจากบัญชีนี้บนเครื่องนี้ เข้าสู่ระบบใหม่ได้ทุกเมื่อ';

  @override
  String get logoutConfirmTitle => 'ออกจากระบบ?';

  @override
  String get makeOffer => 'ยื่นข้อเสนอ';

  @override
  String get makeOfferSubtitle => 'เสนอการแลกที่ยุติธรรมสำหรับสิ่งของนี้';

  @override
  String get manageReview => 'จัดการคะแนน/รีวิว';

  @override
  String get markAllRead => 'อ่านทั้งหมด';

  @override
  String get matchesFound => 'แมตช์ที่เจอ';

  @override
  String get matchesYourWish => 'ตรงกับที่คุณอยากได้ ';

  @override
  String get matchingOn => 'กำลังหาคู่แลกให้อยู่';

  @override
  String get matchingOnHint =>
      'เจอคนที่มีของที่คุณอยากได้ และอยากได้ของของคุณเมื่อไหร่ จะแจ้งเตือนทันที';

  @override
  String get matchingPaused => 'หยุดหาไว้ชั่วคราว';

  @override
  String get matchingPausedEmpty =>
      'ระบบหยุดหาไว้อยู่ เปิดสวิตช์ด้านบนเพื่อหาต่อ';

  @override
  String get matchingPausedHint => 'เปิดอีกครั้งเมื่อต้องการให้ระบบหาคู่แลกต่อ';

  @override
  String get messages => 'ข้อความ';

  @override
  String minutesAgo(int n) {
    return '$n นาทีที่แล้ว';
  }

  @override
  String get moveToCurrentLocation => 'ย้ายมาที่\nตำแหน่งปัจจุบัน';

  @override
  String get myItem => 'ของฉัน';

  @override
  String get myListings => 'ประกาศของฉัน';

  @override
  String get myWishes => 'สิ่งที่ฉันอยากได้';

  @override
  String get navChat => 'แชต';

  @override
  String get navHome => 'หน้าหลัก';

  @override
  String get navMine => 'ประกาศของฉัน';

  @override
  String get navProfile => 'โปรไฟล์';

  @override
  String get needLocationFirst => 'ต้องเปิดตำแหน่งก่อน';

  @override
  String get negotiation => 'เจรจาแลกเปลี่ยน';

  @override
  String get newBadge => 'ใหม่';

  @override
  String newMatches(int n) {
    return '$n แมตช์ใหม่';
  }

  @override
  String get next => 'ถัดไป';

  @override
  String get noAccountForEmail => 'ไม่พบบัญชีผู้ใช้ที่ใช้อีเมลนี้';

  @override
  String get noAccountYet => 'ยังไม่มีบัญชี? ';

  @override
  String get noActiveDeals => 'ไม่มีดีลที่กำลังคุยอยู่';

  @override
  String get noActiveDealsHint =>
      'ยื่นข้อเสนอกับของที่สนใจ แล้วห้องแชตจะขึ้นที่นี่';

  @override
  String get noActiveListings => 'ไม่มีของที่กำลังประกาศ';

  @override
  String get noActiveListingsHint => 'ของที่ลงไว้และยังรอคนมาแลกจะอยู่ตรงนี้';

  @override
  String get noActiveListingsMine => 'คุณยังไม่มีสิ่งของที่กำลังลงประกาศอยู่';

  @override
  String get noBioYet => 'คุณยังไม่ได้เพิ่มไบโอ';

  @override
  String get noChatSearchHint => 'ลองค้นด้วยชื่อคน ชื่อของ หรือข้อความ';

  @override
  String get noChatSearchResults => 'ไม่พบแชตที่ค้นหา';

  @override
  String get noChats => 'ยังไม่มีแชต';

  @override
  String get noChatsHint =>
      'เมื่อคุณยื่นข้อเสนอ หรือมีคนสนใจของของคุณ ห้องแชตจะขึ้นที่นี่';

  @override
  String get noCoinHistory => 'ยังไม่มีประวัติคอยน์';

  @override
  String get noCoinHistoryHint =>
      'คอยน์ที่ได้รับหรือใช้ไปตอนแลกของจะแสดงที่นี่';

  @override
  String get noCoinsInOffer => 'ไม่มีการใช้คอยน์ในข้อเสนอนี้';

  @override
  String get noCompletedDeals => 'ยังไม่มีดีลที่แลกสำเร็จ';

  @override
  String get noCompletedDealsHint =>
      'ดีลที่ส่งมอบของกันเรียบร้อยแล้วจะอยู่ตรงนี้';

  @override
  String get noDraftFound => 'ไม่พบแบบร่างที่ค้นหา';

  @override
  String noDraftNamed(String query) {
    return 'ไม่มีแบบร่างที่ชื่อตรงกับ \"$query\"';
  }

  @override
  String get noDrafts => 'ยังไม่มีแบบร่าง';

  @override
  String get noDraftsHint =>
      'ตอนลงของแล้วกดย้อนกลับ เลือก \"บันทึกแบบร่าง\" ของจะถูกเก็บไว้ที่นี่';

  @override
  String noEmailApp(String email) {
    return 'ไม่พบแอปอีเมล ส่งมาที่ $email ได้เลย';
  }

  @override
  String get noGiveawayItems =>
      'ยังไม่มีของให้ฟรีในตอนนี้ ลองลงของที่ไม่ใช้แล้วให้คนอื่นดูไหม';

  @override
  String get noGoogleCredential => 'ไม่ได้รับข้อมูลยืนยันตัวตนจาก Google';

  @override
  String get noInProgress => 'ยังไม่มีของที่กำลังแลก';

  @override
  String get noInProgressHint =>
      'เมื่อตอบรับข้อเสนอแล้ว ของชิ้นนั้นจะย้ายมาอยู่ตรงนี้';

  @override
  String get noInternet =>
      'ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้ กรุณาตรวจสอบการเชื่อมต่อ';

  @override
  String noItemNamed(String query) {
    return 'ไม่มีของที่ชื่อตรงกับ \"$query\"';
  }

  @override
  String get noItemsInCategory => 'ไม่พบของในหมวดนี้';

  @override
  String get noItemsInCategoryHint => 'ลองเลือกหมวดอื่น หรือปรับตัวกรอง';

  @override
  String get noItemsInSystem => 'ไม่พบสิ่งของในระบบ';

  @override
  String get noItemsToTrade => 'คุณยังไม่มีสิ่งของให้แลก';

  @override
  String get noItemsYet => 'ยังไม่มีของให้แลกตอนนี้';

  @override
  String get noItemsYetHint =>
      'เริ่มเป็นคนแรก ลงของที่ไม่ได้ใช้แล้วให้คนอื่นเห็น';

  @override
  String get noListingsYet => 'ยังไม่มีของที่ลงไว้';

  @override
  String get noListingsYetHint =>
      'ลงของที่ไม่ได้ใช้แล้ว เพื่อแลกกับของที่คุณอยากได้';

  @override
  String get noMatchYet =>
      'ยังไม่เจอคู่แลก ระบบจะหาต่อเบื้องหลังและแจ้งเตือนเมื่อเจอ\nอย่าลืมลงประกาศของที่อยากเอามาแลกด้วยนะ';

  @override
  String get noNotifications => 'ยังไม่มีการแจ้งเตือน';

  @override
  String get noNotificationsHint =>
      'ข้อเสนอใหม่ การตอบรับ และความคืบหน้าของดีลจะแจ้งที่นี่';

  @override
  String get noPermission => 'คุณไม่มีสิทธิ์ทำรายการนี้';

  @override
  String noResultsFor(String query) {
    return 'ไม่พบผลลัพธ์สำหรับ \"$query\"';
  }

  @override
  String get noReviewsYet => 'ยังไม่มีรีวิว';

  @override
  String get noSearchItems => 'ไม่พบของที่ค้นหา';

  @override
  String get noStudentItems =>
      'ยังไม่มีสิ่งของจากนักศึกษาที่ยืนยันตัวตนในขณะนี้';

  @override
  String get noTradeHistory => 'ยังไม่มีประวัติการแลกเปลี่ยน';

  @override
  String get noTradeHistoryMine => 'คุณยังไม่มีประวัติการแลกเปลี่ยน';

  @override
  String get noUnreadMessages => 'ไม่มีข้อความใหม่ที่ยังไม่ได้อ่าน';

  @override
  String get notAllowedAcceptOffer => 'คุณไม่มีสิทธิ์ตอบรับข้อเสนอนี้';

  @override
  String get notAllowedConfirmDeal => 'คุณไม่มีสิทธิ์ยืนยันดีลนี้';

  @override
  String get notSpecified => 'ยังไม่ได้ระบุ';

  @override
  String get notVerified => 'ยังไม่ยืนยัน';

  @override
  String get nothingToSave => 'ยังไม่มีข้อมูลให้บันทึก';

  @override
  String get notiCounterOffer => 'มีการต่อรอง';

  @override
  String get notiDealCancelled => 'ดีลถูกยกเลิก';

  @override
  String get notiOfferPending => 'ข้อเสนอรอตอบ';

  @override
  String get notiOfferRejected => 'ข้อเสนอถูกปฏิเสธ';

  @override
  String get notiReview => 'ดู';

  @override
  String get notiReviewOffer => 'ดูข้อเสนอ';

  @override
  String get notiSystemUpdate => 'อัปเดตจากระบบ';

  @override
  String get notiTradeAccepted => 'ตกลงแลกแล้ว!';

  @override
  String get notiView => 'ดู';

  @override
  String get notiViewDetails => 'ดูรายละเอียด';

  @override
  String get notifNotAsked => 'ยังไม่ได้อนุญาต แตะเพื่อเปิด';

  @override
  String get notifOffTap => 'ปิดอยู่ แตะเพื่อไปเปิด';

  @override
  String get notifOn => 'เปิดอยู่';

  @override
  String get notifications => 'การแจ้งเตือน';

  @override
  String get notifyChatsSubtitle => 'เมื่อมีคนส่งข้อความหาคุณ';

  @override
  String get notifyChatsTitle => 'ข้อความแชต';

  @override
  String get notifyMatchesSubtitle => 'เมื่อระบบเจอคนที่อยากแลกกับคุณ';

  @override
  String get notifyMatchesTitle => 'เจอคู่แลก (Match)';

  @override
  String get notifyOffersSubtitle => 'เมื่อมีคนยื่นข้อเสนอขอแลกของของคุณ';

  @override
  String get notifyOffersTitle => 'ข้อเสนอใหม่';

  @override
  String get offerAcceptedDone => 'ตกลงรับข้อเสนอเรียบร้อยแล้ว!';

  @override
  String get offerCancelled => 'ถูกยกเลิกแล้ว';

  @override
  String get offerDeclined => 'ถูกปฏิเสธ';

  @override
  String get offerItemForItemNoCoins => 'แลกของต่อของ (ไม่มีการเพิ่มคอยน์)';

  @override
  String get offerNotFound => 'ไม่พบข้อมูลข้อเสนอที่เกี่ยวข้อง';

  @override
  String get offerRejectedDone => 'ปฏิเสธข้อเสนอเรียบร้อยแล้ว';

  @override
  String offerTheyAsk(int amount) {
    return 'อีกฝ่ายขอรับเพิ่ม $amount คอยน์';
  }

  @override
  String offerTheyPay(int amount) {
    return 'อีกฝ่ายเสนอจ่ายเพิ่ม $amount คอยน์';
  }

  @override
  String get offerWithdrawn => 'ยกเลิกข้อเสนอเรียบร้อยแล้ว';

  @override
  String offerYouAsk(int amount) {
    return 'คุณขอรับเพิ่ม $amount คอยน์';
  }

  @override
  String offerYouPay(int amount) {
    return 'คุณเสนอจ่ายเพิ่ม $amount คอยน์';
  }

  @override
  String get ok => 'เข้าใจแล้ว';

  @override
  String get openSourceLicenses => 'สัญญาอนุญาตโอเพนซอร์ส';

  @override
  String get openWebFailed => 'เปิดหน้าเว็บไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get optOther => 'อื่นๆ';

  @override
  String get orContinueWith => 'หรือดำเนินการต่อด้วย';

  @override
  String get orContinueWithCaps => 'หรือดำเนินการต่อด้วย';

  @override
  String get otpConfirmFailed => 'ยืนยันรหัสไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';

  @override
  String get otpDealDone => 'ยืนยันรหัสสำเร็จ ดีลจบสมบูรณ์';

  @override
  String get otpWaitOther => 'ยืนยันรหัสสำเร็จ รออีกฝ่ายยืนยัน';

  @override
  String get ownItemMessage =>
      'ยื่นข้อเสนอให้ของที่ตัวเองลงไว้ไม่ได้ ลองดูของชิ้นอื่นที่น่าสนใจได้เลย';

  @override
  String get ownItemTitle => 'นี่คือของของคุณ';

  @override
  String get ownerItem => 'ของเจ้าของโปรไฟล์';

  @override
  String get partnerItem => 'ของคู่เทรด';

  @override
  String get partnerNotFound => 'ไม่พบคู่สัญญาในดีลนี้';

  @override
  String get password => 'รหัสผ่าน';

  @override
  String get passwordLabel => 'รหัสผ่าน';

  @override
  String passwordResetSentTo(String email) {
    return 'ส่งลิงก์ตั้งรหัสผ่านใหม่ไปที่ $email แล้ว';
  }

  @override
  String get passwordsDontMatch => 'รหัสผ่านและการยืนยันรหัสผ่านไม่ตรงกัน';

  @override
  String get phoneLabel => 'เบอร์โทรศัพท์';

  @override
  String get photoFromCamera => 'ถ่ายจากกล้อง';

  @override
  String photoLimitHint(int max) {
    return 'อัปโหลดได้สูงสุด $max รูป · กดค้างที่รูปเพื่อลากจัดเรียง · รูปแรกจะเป็นรูปหน้าปก';
  }

  @override
  String get photoPickFailed => 'ไม่สามารถเลือกรูปภาพได้';

  @override
  String get photos => 'รูปภาพ';

  @override
  String get pickFromGallery => 'เลือกจากคลังภาพ';

  @override
  String get pickYourItemFirst => 'กรุณาเลือกสิ่งของของคุณก่อนยื่นข้อเสนอ';

  @override
  String get pickupLocation => 'จุดรับของ';

  @override
  String pickupMoved(String place) {
    return 'ย้ายจุดรับของเป็น $place แล้ว กดบันทึกเพื่อยืนยัน';
  }

  @override
  String get pickupNotSet => 'ยังไม่ได้ระบุจุดรับของ';

  @override
  String get pleaseLogIn => 'กรุณาล็อกอิน';

  @override
  String get pleaseSignIn => 'กรุณาล็อกอินก่อนทำรายการ';

  @override
  String get postFirstItem => 'ลงของชิ้นแรก';

  @override
  String get postItem => 'ลงของ';

  @override
  String get postItemButton => 'โพสต์สิ่งของ';

  @override
  String get postMode => 'รูปแบบ';

  @override
  String get postModeGiveaway => 'ให้ฟรี';

  @override
  String get postModeTrade => 'แลกเปลี่ยน';

  @override
  String postedDaysAgo(int days) {
    return 'โพสต์เมื่อ $days วันที่แล้ว';
  }

  @override
  String get postedRecently => 'โพสต์เมื่อไม่นานมานี้';

  @override
  String get postedSuccess => 'โพสต์สิ่งของสำเร็จ!';

  @override
  String get postedToday => 'โพสต์วันนี้';

  @override
  String get privacyPolicy => 'นโยบายความเป็นส่วนตัว';

  @override
  String get privacySafety => 'ความเป็นส่วนตัวและความปลอดภัย';

  @override
  String get privateChat => 'ห้องแชตส่วนตัว';

  @override
  String get profile => 'โปรไฟล์';

  @override
  String get profilePhotoUpdated => 'อัปเดตรูปโปรไฟล์เรียบร้อย';

  @override
  String get profilePhotoUploadFailed =>
      'อัปโหลดรูปโปรไฟล์ไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get profileSaved => 'บันทึกโปรไฟล์เรียบร้อย';

  @override
  String get profileUpdateFailed => 'บันทึกโปรไฟล์ไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get rateTradeMessage => 'ความประทับใจต่อคู่แลกเปลี่ยนในดีลนี้';

  @override
  String get rateTradeTitle => 'ให้คะแนนการแลกเปลี่ยน';

  @override
  String get reEstimate => 'ประเมินใหม่';

  @override
  String get readDoneAccept => 'อ่านจบแล้ว กดยอมรับเพื่อสร้างบัญชี';

  @override
  String get readDoneClose => 'อ่านจบแล้ว กดปิดได้เลย';

  @override
  String get readTermsFirst =>
      'กรุณากดเข้าไปอ่านข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัวให้จบก่อนกดยอมรับ';

  @override
  String get reason => 'เหตุผล';

  @override
  String reasonWithText(String reason) {
    return 'เหตุผล: $reason';
  }

  @override
  String reauthFailed(String code) {
    return 'ยืนยันตัวตนไม่สำเร็จ ($code)';
  }

  @override
  String get reauthTimeout => 'การยืนยันตัวตนหมดเวลา กรุณาลองใหม่อีกครั้ง';

  @override
  String get receiverNotFound => 'ไม่พบบัญชีผู้รับคอยน์';

  @override
  String get reject => 'ปฏิเสธ';

  @override
  String get rejectOfferFailed => 'ปฏิเสธข้อเสนอไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get repFake => 'ของปลอม / ละเมิดลิขสิทธิ์';

  @override
  String get repFakeAccount => 'บัญชีปลอม / แอบอ้างเป็นคนอื่น';

  @override
  String get repHarassment => 'คุกคาม / ใช้คำหยาบ';

  @override
  String get repIllegal => 'ของผิดกฎหมายหรือต้องห้าม';

  @override
  String get repInappropriate => 'ส่งเนื้อหาไม่เหมาะสม';

  @override
  String get repMismatch => 'รูปหรือรายละเอียดไม่ตรงกับของจริง';

  @override
  String get repNoShow => 'ไม่มาตามนัดหรือเบี้ยวดีล';

  @override
  String get repOffApp => 'ชวนโอนเงินหรือทำธุรกรรมนอกแอป';

  @override
  String get repScamListing => 'หลอกลวง / ชวนโอนเงินนอกแอป';

  @override
  String get repScamUser => 'โกง / หลอกลวง';

  @override
  String get repSpam => 'สแปม';

  @override
  String get repSpamListing => 'สแปม / ลงซ้ำ';

  @override
  String get reportAlreadyBody =>
      'ทีมงานกำลังตรวจสอบ จะแจ้งให้ทราบเมื่อตรวจสอบเสร็จ';

  @override
  String get reportAlreadyTitle => 'คุณรายงานไปแล้ว';

  @override
  String get reportAnonymous => 'ผู้ถูกรายงานจะไม่รู้ว่าใครเป็นคนรายงาน';

  @override
  String get reportChatTitle => 'รายงานแชตนี้';

  @override
  String get reportDetailHint => 'รายละเอียดเพิ่มเติม (ไม่บังคับ)';

  @override
  String get reportListingTitle => 'รายงานประกาศนี้';

  @override
  String get reportOwner => 'รายงานผู้ลงประกาศ';

  @override
  String get reportSendFailed => 'ส่งรายงานไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get reportSentBody =>
      'ขอบคุณที่ช่วยให้ Give & Take ปลอดภัยขึ้น ทีมงานจะตรวจสอบและแจ้งให้ทราบ';

  @override
  String get reportSentTitle => 'ส่งรายงานแล้ว';

  @override
  String get reportUserTitle => 'รายงานผู้ใช้นี้';

  @override
  String get reportWhat => 'ต้องการรายงานอะไร';

  @override
  String get requestFailed => 'ส่งคำขอไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get requestItem => 'ขอรับ';

  @override
  String get requestLimitNote => 'ขอรับได้พร้อมกันสูงสุด 3 ชิ้น';

  @override
  String get requestNotChosen => 'ไม่ได้รับเลือก';

  @override
  String get requestReason => 'เหตุผล';

  @override
  String get requestReasonHint => 'เช่น กำลังหาอยู่พอดี เอาไปใช้เรียน';

  @override
  String get requestReasonTooShort => 'เขียนเหตุผลอย่างน้อย 5 ตัวอักษร';

  @override
  String get requestSentMessage =>
      'คุณขอรับของชิ้นนี้แล้ว รอเจ้าของพิจารณาได้ในแชต';

  @override
  String get requestSentTitle => 'ส่งคำขอแล้ว';

  @override
  String get requestSheetSubtitle =>
      'บอกเจ้าของหน่อยว่าอยากได้เพราะอะไร เจ้าของจะอ่านก่อนเลือกผู้รับ';

  @override
  String get requestSheetTitle => 'ขอรับของชิ้นนี้';

  @override
  String get requested => 'ส่งคำขอแล้ว';

  @override
  String rescanWait(int minutes) {
    return 'ระบบหาคู่ให้อัตโนมัติอยู่แล้ว ค้นหาซ้ำได้อีกครั้งในอีก $minutes นาที';
  }

  @override
  String get resendVerifyEmail => 'ส่งอีเมลยืนยันอีกครั้ง';

  @override
  String get resetEmailFailed => 'ไม่สามารถส่งอีเมลรีเซ็ตรหัสผ่านได้';

  @override
  String resetLinkSent(String email) {
    return 'ส่งลิงก์รีเซ็ตรหัสผ่านไปที่ $email แล้ว กรุณาตรวจสอบอีเมล';
  }

  @override
  String get resetPassword => 'รีเซ็ตรหัสผ่าน';

  @override
  String get resetPasswordMessage =>
      'กรอกอีเมลที่ใช้สมัคร เราจะส่งลิงก์ตั้งรหัสผ่านใหม่ไปให้';

  @override
  String get reviewHint => 'เขียนรีวิวสั้นๆ (ไม่บังคับ)';

  @override
  String get reviewSendFailed => 'ส่งรีวิวไม่สำเร็จ กรุณาลองใหม่อีกครั้ง';

  @override
  String get reviewSent => 'ส่งรีวิวสำเร็จ ขอบคุณสำหรับความคิดเห็นของคุณ';

  @override
  String get reviewsAfterTrade => 'รีวิวจะขึ้นหลังแลกของสำเร็จ';

  @override
  String get save => 'บันทึก';

  @override
  String get saveChanges => 'บันทึกการแก้ไข';

  @override
  String get saveDraft => 'บันทึกแบบร่าง';

  @override
  String get saveDraftChangesMessage =>
      'ถ้าไม่บันทึก แบบร่างจะกลับไปเป็นเหมือนก่อนแก้';

  @override
  String get saveDraftChangesTitle => 'บันทึกการแก้ไขแบบร่างไหม?';

  @override
  String get saveDraftShort => 'บันทึกร่าง';

  @override
  String get saveFailedRetry => 'บันทึกไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get savedSuccess => 'บันทึกข้อมูลเรียบร้อย';

  @override
  String get scrollToEndToAccept => 'เลื่อนอ่านให้จบก่อนกดยอมรับ';

  @override
  String get scrollToEndToClose => 'เลื่อนอ่านให้จบก่อนปิด';

  @override
  String get search => 'ค้นหา';

  @override
  String get searchConversations => 'ค้นหาแชต...';

  @override
  String get searchFailedRetry => 'ค้นหาไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get searchFieldLabel => 'ค้นหาจากชื่อหรือรายละเอียด';

  @override
  String get searchHint => 'ค้นหาจากชื่อ หมวดหมู่ หรือรายละเอียดของสิ่งของ';

  @override
  String get searchItems => 'ค้นหาสิ่งของ...';

  @override
  String get searchMyItems => 'ค้นหาในประกาศของฉัน';

  @override
  String get searching => 'กำลังหา…';

  @override
  String get seeAll => 'ดูทั้งหมด';

  @override
  String get sendCounterOffer => 'ส่งข้อเสนอต่อรอง';

  @override
  String get sendEmailFailed => 'ส่งอีเมลไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get sendMessageFailed => 'ส่งข้อความไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get sendReport => 'ส่งรายงาน';

  @override
  String get sendRequest => 'ส่งคำขอ';

  @override
  String get sendResetLink => 'ส่งลิงก์รีเซ็ต';

  @override
  String get sending => 'กำลังส่ง...';

  @override
  String get sendingOffer => 'กำลังส่งข้อเสนอ...';

  @override
  String get serverUnreachable =>
      'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้ กรุณาลองใหม่อีกครั้ง';

  @override
  String get settings => 'ตั้งค่า';

  @override
  String signInWithFailed(String provider, String code) {
    return 'เข้าสู่ระบบด้วย $provider ไม่สำเร็จ ($code)';
  }

  @override
  String get signUp => 'สมัครสมาชิก';

  @override
  String get signUpFailed => 'เกิดข้อผิดพลาดในการสมัครสมาชิก';

  @override
  String get signUpWithApple => 'สมัครด้วย Apple';

  @override
  String get signUpWithGoogle => 'สมัครด้วย Google';

  @override
  String get skipAll => 'ข้ามทั้งหมด';

  @override
  String get skipForNow => 'ข้ามไปก่อน';

  @override
  String get skipGuide => 'ข้ามคู่มือ';

  @override
  String get somethingWrong => 'เกิดข้อผิดพลาด';

  @override
  String get sortBy => 'จัดเรียงตาม';

  @override
  String get sortNearest => 'ใกล้ฉันที่สุด';

  @override
  String get sortNewest => 'โพสต์ล่าสุด';

  @override
  String get sortValueAsc => 'ราคาประเมิน: น้อยไปมาก';

  @override
  String get sortValueDesc => 'ราคาประเมิน: มากไปน้อย';

  @override
  String get startConversation => 'เริ่มการสนทนาได้เลย';

  @override
  String get startTour => 'เริ่มทัวร์แนะนำ';

  @override
  String get statusActive => 'กำลังประกาศ';

  @override
  String get statusBanned => 'ถูกระงับ';

  @override
  String get statusDraft => 'แบบร่าง';

  @override
  String get statusInProgress => 'กำลังแลก';

  @override
  String get studentDialogMessage =>
      'บอกคณะและชั้นปีของคุณ เพื่อปลดล็อกตลาดนักศึกษา';

  @override
  String get studentDialogTitle => 'ยืนยันสถานะนักศึกษา';

  @override
  String get studentItems => 'สินค้าจากนักศึกษา';

  @override
  String get studentStatus => 'สถานะนักศึกษา';

  @override
  String get studentVerified => 'ยืนยันตัวตนนักศึกษาแล้ว';

  @override
  String get submitRating => 'ส่งคะแนน';

  @override
  String successfulTrades(int n) {
    return 'แลกสำเร็จ $n ครั้ง';
  }

  @override
  String get supportSubject => 'Give & Take: สอบถาม/แจ้งปัญหา';

  @override
  String get suspendedExplain =>
      'ระหว่างนี้คุณจะลงของ ยื่นข้อเสนอ หรือส่งข้อความไม่ได้ ประกาศของคุณถูกซ่อนไว้และจะกลับมาเมื่อพ้นการระงับ\nหากคิดว่าเป็นความผิดพลาด กรุณาติดต่อผู้ดูแลระบบ';

  @override
  String get suspendedPermanent => 'ระงับถาวร';

  @override
  String suspendedUntil(String date) {
    return 'ใช้งานได้อีกครั้งหลัง $date';
  }

  @override
  String get switchModeBlocked =>
      'ยังมีข้อเสนอหรือคำขอรับค้างอยู่ ปฏิเสธหรือจัดการให้หมดก่อน จึงจะเปลี่ยนรูปแบบได้';

  @override
  String get sysAccountDeleted => 'อีกฝ่ายลบบัญชีแล้ว ข้อเสนอนี้ถูกยกเลิก';

  @override
  String sysCounterAsk(String name, String amount) {
    return '$name เสนอต่อรอง: ขอรับเพิ่ม $amount คอยน์';
  }

  @override
  String sysCounterPay(String name, String amount) {
    return '$name เสนอต่อรอง: ยินดีจ่ายเพิ่ม $amount คอยน์';
  }

  @override
  String sysGiveawayChosen(String name) {
    return '$name ตกลงให้ของชิ้นนี้แล้ว นัดส่งของกันได้เลย';
  }

  @override
  String get sysGiveawayTaken => 'เจ้าของเลือกผู้รับคนอื่นแล้ว ขอบคุณที่สนใจนะ';

  @override
  String get sysItemDeleted => 'สิ่งของในข้อเสนอนี้ถูกลบออกจากระบบแล้ว';

  @override
  String get sysNewOffer => 'ยื่นข้อเสนอแลกเปลี่ยนสิ่งของใหม่';

  @override
  String get sysNewRequest => 'ขอรับของฟรี';

  @override
  String sysOfferAccepted(String name) {
    return '$name ได้ตกลงรับข้อเสนอแลกเปลี่ยนแล้ว';
  }

  @override
  String sysOfferCancelled(String name) {
    return '$name ได้ยกเลิกข้อเสนอนี้แล้ว';
  }

  @override
  String sysOfferDeclined(String name) {
    return '$name ได้ปฏิเสธข้อเสนอนี้แล้ว';
  }

  @override
  String sysTradeCancelled(String name) {
    return '$name ได้ยกเลิกการแลกเปลี่ยน ระบบคืนสิ่งของและคอยน์เรียบร้อยแล้ว';
  }

  @override
  String get tabActive => 'กำลังประกาศ';

  @override
  String get tabReviews => 'รีวิว';

  @override
  String get tabTraded => 'แลกแล้ว';

  @override
  String get tagline => 'แลกเปลี่ยนสิ่งที่คุณมี กับสิ่งที่คุณต้องการ';

  @override
  String get takePhoto => 'ถ่ายรูป';

  @override
  String get tapToAddPhoto => 'แตะเพื่ออัปโหลดหรือถ่ายรูป';

  @override
  String get tapToSendVerifyEmail => 'คลิกที่นี่เพื่อส่งอีเมลยืนยันตัวตน';

  @override
  String get tapToUseLocation => 'แตะเพื่อใช้ตำแหน่งของคุณ';

  @override
  String get tellUsWhatYouWant => 'บอกเราว่าอยากได้อะไร';

  @override
  String get termsBeforeAccount => 'ข้อตกลงก่อนสร้างบัญชี';

  @override
  String get termsOfService => 'ข้อตกลงการใช้งาน';

  @override
  String get termsOfUse => 'ข้อกำหนดการใช้งาน';

  @override
  String get theirs => 'ของเขา';

  @override
  String get tip1Body =>
      'เลือกที่ที่มีคนพลุกพล่าน เช่น หน้าคณะ โรงอาหาร หรือร้านกาแฟ และนัดตอนกลางวัน';

  @override
  String get tip1Title => 'นัดเจอในที่สาธารณะ';

  @override
  String get tip2Body => 'ดูสภาพและลองใช้งานให้ครบก่อนบอกรหัสยืนยันการรับของ';

  @override
  String get tip2Title => 'ตรวจของก่อนยืนยัน';

  @override
  String get tip3Body =>
      'บอกรหัสให้อีกฝ่ายเมื่อได้รับของถูกต้องแล้วเท่านั้น คอยน์จะโอนเมื่อยืนยันรหัส';

  @override
  String get tip3Title => 'รหัส 6 หลักคือการยืนยันว่าได้ของแล้ว';

  @override
  String get tip4Body =>
      'ข้อความในแชตใช้เป็นหลักฐานได้ ถ้ามีปัญหาทีมงานจะตรวจสอบจากแชต';

  @override
  String get tip4Title => 'คุยกันในแชตของแอป';

  @override
  String get tip5Body =>
      'กดเมนูในหน้าประกาศหรือในแชตเพื่อรายงาน ผู้ถูกรายงานจะไม่รู้ว่าใครรายงาน';

  @override
  String get tip5Title => 'เจออะไรแปลกๆ ให้รายงาน';

  @override
  String get tipHandoverBody =>
      'คอยน์ส่วนต่าง (ถ้ามี) ถูกพักไว้ที่กองกลางแล้ว ตอนเจอกัน ตรวจของให้เรียบร้อย บอกรหัสของคุณให้อีกฝ่าย แล้วกรอกรหัสของอีกฝ่าย ยืนยันครบทั้งสองฝั่งดีลจึงจะจบ ถ้ายกเลิกก่อนนั้น คอยน์จะคืนเต็มจำนวน';

  @override
  String get tipHandoverTitle => 'ตกลงกันแล้ว ต่อไปคือนัดเจอ';

  @override
  String get tipOfferCoinsBody =>
      'ถ้าของของคุณมีมูลค่าน้อยกว่า เลือก \"แถมคอยน์\" เพื่อจ่ายส่วนต่าง ถ้ามากกว่า เลือก \"ขอคอยน์เพิ่ม\" ถ้าพอๆ กัน เลือก \"แลกของเท่านั้น\"';

  @override
  String get tipOfferCoinsTitle => 'เลือกแบบไหนดี';

  @override
  String get tooManyAttempts => 'ลองหลายครั้งเกินไป กรุณารอสักครู่แล้วลองใหม่';

  @override
  String get tooManyLogins => 'พยายามเข้าสู่ระบบบ่อยเกินไป กรุณาลองใหม่ภายหลัง';

  @override
  String get tourChatsFiltersBody =>
      'ยังไม่อ่าน: มีข้อความใหม่\nกำลังแลก: ดีลที่ยังคุยอยู่\nสำเร็จแล้ว: ดีลที่จบแล้ว';

  @override
  String get tourChatsFiltersTitle => 'แยกห้องแชต';

  @override
  String get tourChatsRoomBody =>
      'กดเพื่อเข้าไปคุย ในห้องมีการ์ดข้อเสนอ\nให้ตอบรับ ต่อรอง หรือปฏิเสธ\nปัดไปทางซ้ายเพื่อลบห้อง';

  @override
  String get tourChatsRoomTitle => 'ห้องแชตของดีล';

  @override
  String get tourDone => 'เสร็จแล้ว';

  @override
  String get tourHomeCategoriesBody =>
      'กดเพื่อกรองตามหมวด เลือกได้หลายหมวด\n\"รายการโปรด\" คือของที่คุณกดหัวใจไว้\nกด \"ดูทั้งหมด\" เพื่อดูทุกหมวด';

  @override
  String get tourHomeCategoriesTitle => 'หมวดหมู่';

  @override
  String get tourHomeItemBody =>
      'ตัวเลขบนรูปคือมูลค่า (คอยน์) และระยะทาง\nกดการ์ดเพื่อดูรายละเอียดและยื่นข้อเสนอ\nกดหัวใจเพื่อเก็บไว้ดูทีหลัง';

  @override
  String get tourHomeItemTitle => 'ประกาศ';

  @override
  String get tourHomeSearchBody =>
      'พิมพ์ชื่อของที่อยากได้ เพื่อค้นหาจากทุกประกาศ';

  @override
  String get tourHomeSearchTitle => 'ค้นหาสิ่งของ';

  @override
  String get tourHomeSortBody =>
      'เรียงตามโพสต์ล่าสุด หรือใกล้ฉันที่สุด\nหรือราคาประเมิน น้อยไปมาก / มากไปน้อย';

  @override
  String get tourHomeSortTitle => 'จัดเรียง';

  @override
  String get tourItemMoreBody =>
      'ประกาศหรือผู้ใช้ดูไม่ปลอดภัย?\nรายงานได้ที่นี่ เราจะไม่บอกว่าใครรายงาน';

  @override
  String get tourItemMoreTitle => 'แจ้งปัญหา';

  @override
  String get tourItemOfferBody =>
      'เลือกของของคุณไปแลก\nปรับส่วนต่างด้วยคอยน์ได้\nแล้วระบบจะเปิดห้องแชตกับเจ้าของให้';

  @override
  String get tourItemOfferTitle => 'ยื่นข้อเสนอ';

  @override
  String get tourItemValueBody =>
      'มูลค่าเป็นคอยน์ ลองเทียบกับของของคุณ\nเพื่อดูว่าต้องแถมหรือขอคอยน์เพิ่มไหม';

  @override
  String get tourItemValueTitle => 'มูลค่าของชิ้นนี้';

  @override
  String get tourListingsFiltersBody =>
      'กำลังประกาศ: คนอื่นเห็นและยื่นข้อเสนอได้\nกำลังแลก: ตกลงดีลแล้ว รอส่งมอบ\nแบบร่าง: บันทึกไว้ ยังไม่ได้โพสต์';

  @override
  String get tourListingsFiltersTitle => 'แยกตามสถานะ';

  @override
  String get tourListingsItemBody =>
      'กดที่การ์ดเพื่อแก้ไขรูป รายละเอียด\nมูลค่า หรือลบประกาศ';

  @override
  String get tourListingsItemTitle => 'แก้ไขประกาศ';

  @override
  String get tourNavAddBody =>
      'กด + เพื่อลงของที่อยากแลก\nถ่ายรูปแล้วให้ AI ช่วยกรอกได้เลย';

  @override
  String get tourNavAddTitle => 'ลงของ';

  @override
  String get tourPostAiBody =>
      'เพิ่มรูปแล้วกดที่นี่\nAI จะกรอกชื่อ รายละเอียด หมวดหมู่ สภาพ\nและประเมินมูลค่าให้ แก้ต่อเองได้ทุกช่อง';

  @override
  String get tourPostAiTitle => 'ให้ AI ช่วยกรอก';

  @override
  String get tourPostPhotosBody =>
      'เพิ่มได้สูงสุด 6 รูป จากกล้องหรืออัลบั้ม\nกดค้างแล้วลากเพื่อสลับลำดับ\nรูปแรกคือรูปหน้าปก';

  @override
  String get tourPostPhotosTitle => 'รูปสิ่งของ';

  @override
  String get tourPostValueBody =>
      'ประมาณ 1 คอยน์ต่อ 1 บาทของราคามือสอง\nใช้เทียบว่าการแลกยุติธรรมไหม';

  @override
  String get tourPostValueTitle => 'มูลค่า (คอยน์)';

  @override
  String get tourProfileCoinsBody =>
      'ใช้จ่ายส่วนต่างตอนแลก\nกดเพื่อดูประวัติคอยน์เข้า-ออก';

  @override
  String get tourProfileCoinsTitle => 'คอยน์ของคุณ';

  @override
  String get tourProfileRatingBody =>
      'หลังแลกเสร็จ ทั้งสองฝ่ายรีวิวกันได้\nคะแนนดีทำให้คนอยากแลกกับคุณ';

  @override
  String get tourProfileRatingTitle => 'คะแนนรีวิว';

  @override
  String get tourProfileSettingsBody =>
      'แก้โปรไฟล์ เปลี่ยนภาษา ตั้งการแจ้งเตือน\nดูคู่มือนี้อีกครั้ง และติดต่อทีมงาน';

  @override
  String get tourProfileSettingsTitle => 'ตั้งค่า';

  @override
  String get trade => 'การแลกเปลี่ยน';

  @override
  String get tradeByWishes => 'แลกตามความต้องการ';

  @override
  String get tradeCancelledDone => 'ยกเลิกการแลกเปลี่ยนสำเร็จ';

  @override
  String get tradeCompleted => 'แลกเปลี่ยนสำเร็จสมบูรณ์';

  @override
  String get tradeItemFallback => 'สิ่งของแลกเปลี่ยน';

  @override
  String get tradeLoadFailed => 'ไม่สามารถโหลดข้อมูลการแลกเปลี่ยนได้';

  @override
  String get tradeOffer => 'ข้อเสนอแลกเปลี่ยน';

  @override
  String get tradeOnly => 'แลกของอย่างเดียว';

  @override
  String get tradeSafely => 'แลกเปลี่ยนอย่างปลอดภัย';

  @override
  String get tradeSafelySubtitle => 'คำแนะนำและคำถามที่พบบ่อย';

  @override
  String get tradedDone => 'แลกไปแล้ว';

  @override
  String tradedWith(String name) {
    return 'แลกกับ $name';
  }

  @override
  String tradesCount(int n) {
    return 'แลก $n ครั้ง';
  }

  @override
  String get trading => 'กำลังแลกเปลี่ยน';

  @override
  String get tryAgain => 'ลองอีกครั้ง';

  @override
  String get typeMessage => 'พิมพ์ข้อความ...';

  @override
  String typeToConfirm(String word) {
    return 'พิมพ์ \"$word\" เพื่อยืนยัน';
  }

  @override
  String get unnamed => 'ไม่ระบุชื่อ';

  @override
  String get untitledDraft => 'ยังไม่ได้ตั้งชื่อ';

  @override
  String get untitledItem => 'ไม่มีชื่อสิ่งของ';

  @override
  String get untitledListing => 'ไม่มีชื่อสินค้า';

  @override
  String get update => 'อัปเดต';

  @override
  String get useLocation => 'ใช้ตำแหน่ง';

  @override
  String get userNoBio => 'ผู้ใช้นี้ยังไม่ได้เพิ่มไบโอ';

  @override
  String get userNoItems => 'ผู้ใช้นี้ยังไม่มีสิ่งของ';

  @override
  String get userNotFound => 'ไม่พบข้อมูลผู้ใช้';

  @override
  String get valueMustBeNumber => 'กรุณากรอกราคาประเมินเป็นตัวเลข';

  @override
  String get verified => 'ยืนยันแล้ว';

  @override
  String get verifyEmailResent => 'ส่งอีเมลยืนยันใหม่อีกครั้งแล้ว';

  @override
  String get verifyEmailSentCheckInbox =>
      'ส่งอีเมลยืนยันแล้ว กรุณาตรวจสอบกล่องจดหมาย';

  @override
  String get verifyEmailTitle => 'ยืนยันอีเมลของคุณ';

  @override
  String get verifyEmailToOffer =>
      'คุณต้องยืนยันอีเมลก่อนจึงจะสามารถยื่นข้อเสนอได้ กรุณาตรวจสอบกล่องจดหมายของคุณ';

  @override
  String get verifyEmailToPost =>
      'คุณต้องยืนยันอีเมลก่อนจึงจะสามารถลงประกาศสิ่งของได้ กรุณาตรวจสอบกล่องจดหมายของคุณ';

  @override
  String verifyLinkSentTo(String email) {
    return 'ส่งลิงก์ไปยัง $email แล้ว กรุณาเช็กอีเมลของคุณ';
  }

  @override
  String viewAndOffer(String name) {
    return '$name · ดูของและยื่นข้อเสนอ';
  }

  @override
  String get viewMatches => 'ดูแมตช์';

  @override
  String get violatedTerms => 'ละเมิดข้อกำหนดการใช้งาน';

  @override
  String get waitingForOther => 'รออีกฝ่ายพิจารณาข้อเสนอ...';

  @override
  String get waitingOwnerDecision => 'รอเจ้าของพิจารณา...';

  @override
  String get walletEntryDefault => 'ทำรายการ';

  @override
  String get walletEscrowHold => 'หักคอยน์เข้ากองกลางสำหรับข้อเสนอแลกเปลี่ยน';

  @override
  String get walletEscrowReceived => 'ได้รับคอยน์จากกองกลาง (แลกเปลี่ยนสำเร็จ)';

  @override
  String get walletEscrowRefund => 'คืนคอยน์จากกองกลาง (ยกเลิกการแลกเปลี่ยน)';

  @override
  String wantLimit(int max) {
    return 'เพิ่มได้สูงสุด $max รายการ ลบอันเก่าก่อนนะ';
  }

  @override
  String get wantTooLong => 'พิมพ์ได้ไม่เกิน 120 ตัวอักษร';

  @override
  String get weakPassword => 'รหัสผ่านอ่อนเกินไป (ต้อง 6 ตัวอักษรขึ้นไป)';

  @override
  String get welcomeMeetBody =>
      'เมื่อตกลงกัน คอยน์จะพักไว้ที่กองกลางก่อน\nตอนเจอกันให้แลกรหัส 6 หลักกัน\nดีลจึงจะจบ และคอยน์ถึงมือผู้รับ';

  @override
  String get welcomeMeetTitle => 'นัดเจอ แล้วยืนยันด้วยรหัส';

  @override
  String get welcomeOfferBody =>
      'เลือกของของคุณไปแลกกับของที่ชอบ\nถ้ามูลค่าไม่เท่ากัน แถมหรือขอคอยน์เพิ่มได้\nหรือบอกสิ่งที่อยากได้ ให้ระบบหาคู่แลกให้';

  @override
  String get welcomeOfferTitle => 'ยื่นข้อเสนอแลก';

  @override
  String get welcomePostBody =>
      'ถ่ายรูปของที่ไม่ได้ใช้แล้ว\nให้ AI ช่วยกรอกข้อมูล\nและประเมินมูลค่าเป็นคอยน์';

  @override
  String get welcomePostTitle => 'ลงของที่ไม่ได้ใช้';

  @override
  String get whatDoYouWant => 'อยากได้อะไร';

  @override
  String get willBeDeleted => 'สิ่งที่จะถูกลบ';

  @override
  String get willBeKept => 'สิ่งที่ยังเก็บไว้';

  @override
  String get wishExamples =>
      'เช่น \"หูฟังบลูทูธ ใช้ออกกำลังกาย\" หรือ \"หนังสือเตรียมสอบ TOEIC\"';

  @override
  String get wishInputHint => 'หูฟังบลูทูธ ใช้ออกกำลังกาย';

  @override
  String get wishSheetHint =>
      'พิมพ์สั้นๆ ว่าเป็นของอะไร ใส่รุ่นหรือการใช้งานได้ ระบบจะหาของที่ใกล้เคียงให้';

  @override
  String get withdrawOffer => 'ยกเลิกข้อเสนอ';

  @override
  String get withdrawOfferFailed => 'ยกเลิกข้อเสนอไม่สำเร็จ ลองใหม่อีกครั้ง';

  @override
  String get withdrawRequest => 'ยกเลิกคำขอ';

  @override
  String get wrongCode => 'รหัสยืนยันไม่ถูกต้อง';

  @override
  String get wrongEmailOrPassword => 'อีเมลหรือรหัสผ่านไม่ถูกต้อง';

  @override
  String get wrongGoogleAccount =>
      'กรุณาเลือกบัญชี Google เดียวกับที่ใช้เข้าสู่ระบบอยู่';

  @override
  String get wrongPassword => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get year1 => 'ชั้นปีที่ 1';

  @override
  String get year2 => 'ชั้นปีที่ 2';

  @override
  String get year3 => 'ชั้นปีที่ 3';

  @override
  String get year4 => 'ชั้นปีที่ 4';

  @override
  String get year5 => 'ชั้นปีที่ 5+';

  @override
  String get yearMaster => 'ปริญญาโท';

  @override
  String get yearPhd => 'ปริญญาเอก';

  @override
  String get yesterday => 'เมื่อวาน';

  @override
  String get youChoseThisPerson => 'คุณเลือกให้คนนี้แล้ว นัดส่งของได้เลย';

  @override
  String get yourCodeForOther => 'รหัสของคุณ (ให้อีกฝ่ายกรอก)';

  @override
  String get yourLocation => 'ตำแหน่งของคุณ';

  @override
  String get yourLocationNote =>
      'คนอื่นเห็นแค่ระยะทางโดยประมาณ (~1 กม.) ไม่เห็นตำแหน่งจริง';

  @override
  String get yourName => 'ชื่อผู้ใช้งาน';

  @override
  String get yourOfferItem => 'ของที่คุณจะแลก';

  @override
  String get yours => 'ของคุณ';
}
