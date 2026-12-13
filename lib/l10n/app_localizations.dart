import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_th.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('th')
  ];

  /// No description provided for @about.
  ///
  /// In th, this message translates to:
  /// **'เกี่ยวกับ'**
  String get about;

  /// No description provided for @aboutThisItem.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียดสิ่งของ'**
  String get aboutThisItem;

  /// No description provided for @academicLevelHint.
  ///
  /// In th, this message translates to:
  /// **'เลือกชั้นปีหรือระดับการศึกษา'**
  String get academicLevelHint;

  /// No description provided for @academicLevelLabel.
  ///
  /// In th, this message translates to:
  /// **'ชั้นปี'**
  String get academicLevelLabel;

  /// No description provided for @acceptAndCreate.
  ///
  /// In th, this message translates to:
  /// **'ยอมรับและสร้างบัญชี'**
  String get acceptAndCreate;

  /// No description provided for @acceptOffer.
  ///
  /// In th, this message translates to:
  /// **'ยอมรับข้อเสนอ'**
  String get acceptOffer;

  /// No description provided for @acceptOfferFailed.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาดในการรับข้อเสนอ กรุณาลองใหม่อีกครั้ง'**
  String get acceptOfferFailed;

  /// No description provided for @acceptTermsFirst.
  ///
  /// In th, this message translates to:
  /// **'กรุณายอมรับเงื่อนไขและข้อตกลงการใช้งาน'**
  String get acceptTermsFirst;

  /// No description provided for @account.
  ///
  /// In th, this message translates to:
  /// **'บัญชี'**
  String get account;

  /// No description provided for @accountBannedPermanent.
  ///
  /// In th, this message translates to:
  /// **'บัญชีนี้ถูกระงับการใช้งานถาวร หากคิดว่าเป็นความผิดพลาด กรุณาติดต่อผู้ดูแลระบบ'**
  String get accountBannedPermanent;

  /// No description provided for @accountDeleted.
  ///
  /// In th, this message translates to:
  /// **'ลบบัญชีเรียบร้อยแล้ว'**
  String get accountDeleted;

  /// No description provided for @accountNotCreatedTerms.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้สร้างบัญชี ต้องยอมรับข้อตกลงก่อนจึงจะใช้งานได้'**
  String get accountNotCreatedTerms;

  /// No description provided for @accountSuspended.
  ///
  /// In th, this message translates to:
  /// **'บัญชีของคุณถูกระงับ'**
  String get accountSuspended;

  /// No description provided for @activeNegotiations.
  ///
  /// In th, this message translates to:
  /// **'ดีลที่กำลังคุย'**
  String get activeNegotiations;

  /// No description provided for @activeTradesBlockDelete.
  ///
  /// In th, this message translates to:
  /// **'คุณยังมีการแลกที่ตกลงแล้วแต่ยังไม่เสร็จ กรุณาส่งมอบหรือยกเลิกให้เรียบร้อยก่อนลบบัญชี'**
  String get activeTradesBlockDelete;

  /// No description provided for @activeTradesBlockDeleteCount.
  ///
  /// In th, this message translates to:
  /// **'คุณยังมีการแลกที่ตกลงแล้วแต่ยังไม่เสร็จ {count} รายการ กรุณาส่งมอบหรือยกเลิกให้เรียบร้อยก่อนลบบัญชี'**
  String activeTradesBlockDeleteCount(int count);

  /// No description provided for @add.
  ///
  /// In th, this message translates to:
  /// **'เพิ่ม'**
  String get add;

  /// No description provided for @addCoins.
  ///
  /// In th, this message translates to:
  /// **'แถมคอยน์'**
  String get addCoins;

  /// No description provided for @addFailedRetry.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get addFailedRetry;

  /// No description provided for @addItem.
  ///
  /// In th, this message translates to:
  /// **'ลงของ'**
  String get addItem;

  /// No description provided for @addItemPhoto.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มรูปสินค้า'**
  String get addItemPhoto;

  /// No description provided for @addPhotoFirst.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเพิ่มรูปสินค้าอย่างน้อย 1 รูป'**
  String get addPhotoFirst;

  /// No description provided for @addPhotoForAi.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มรูปเพื่อให้ AI ช่วยกรอกข้อมูล'**
  String get addPhotoForAi;

  /// No description provided for @addWishEmpty.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มสิ่งที่อยากได้ แล้วระบบจะหาคู่แลกให้'**
  String get addWishEmpty;

  /// No description provided for @aiEstimateFailed.
  ///
  /// In th, this message translates to:
  /// **'ผู้ช่วย AI ประเมินไม่สำเร็จ กรุณาลองใหม่'**
  String get aiEstimateFailed;

  /// No description provided for @aiFilled.
  ///
  /// In th, this message translates to:
  /// **'AI กรอกข้อมูลให้แล้ว ตรวจสอบและแก้ไขได้ก่อนโพสต์'**
  String get aiFilled;

  /// No description provided for @aiHelpFill.
  ///
  /// In th, this message translates to:
  /// **'ให้ AI ช่วยกรอกข้อมูลและประเมินมูลค่า'**
  String get aiHelpFill;

  /// No description provided for @aiNoEstimate.
  ///
  /// In th, this message translates to:
  /// **'AI ประเมินมูลค่าไม่ได้'**
  String get aiNoEstimate;

  /// No description provided for @aiSuggests.
  ///
  /// In th, this message translates to:
  /// **'AI แนะนำ {coins} คอยน์ (ช่วง {min}–{max})'**
  String aiSuggests(int coins, int min, int max);

  /// No description provided for @aiWorking.
  ///
  /// In th, this message translates to:
  /// **'AI กำลังดูรูปและประเมินมูลค่า… อาจใช้เวลาสักครู่'**
  String get aiWorking;

  /// No description provided for @allChatsRead.
  ///
  /// In th, this message translates to:
  /// **'อ่านครบทุกแชตแล้ว'**
  String get allChatsRead;

  /// No description provided for @allNotificationsRead.
  ///
  /// In th, this message translates to:
  /// **'อ่านการแจ้งเตือนทั้งหมดแล้ว'**
  String get allNotificationsRead;

  /// No description provided for @alreadyReviewed.
  ///
  /// In th, this message translates to:
  /// **'คุณได้รีวิวดีลนี้แล้ว'**
  String get alreadyReviewed;

  /// No description provided for @alwaysSentNote.
  ///
  /// In th, this message translates to:
  /// **'ผลการรายงานและการแจ้งเตือนเกี่ยวกับบัญชีจะส่งถึงคุณเสมอ'**
  String get alwaysSentNote;

  /// No description provided for @and.
  ///
  /// In th, this message translates to:
  /// **' และ '**
  String get and;

  /// No description provided for @andTheyWant.
  ///
  /// In th, this message translates to:
  /// **'\nและเขาก็อยากได้ '**
  String get andTheyWant;

  /// No description provided for @androidNotifPath.
  ///
  /// In th, this message translates to:
  /// **'เปิดได้ที่ การตั้งค่าเครื่อง › แอป › Give & Take › การแจ้งเตือน'**
  String get androidNotifPath;

  /// No description provided for @appVersion.
  ///
  /// In th, this message translates to:
  /// **'Give & Take · เวอร์ชัน {version}'**
  String appVersion(String version);

  /// No description provided for @appleUserFallback.
  ///
  /// In th, this message translates to:
  /// **'ผู้ใช้ Apple'**
  String get appleUserFallback;

  /// No description provided for @approxLocationNote.
  ///
  /// In th, this message translates to:
  /// **'คนอื่นจะเห็นเป็นระยะโดยประมาณ (~1 กม.) ไม่เห็นตำแหน่งจริง'**
  String get approxLocationNote;

  /// No description provided for @askCoins.
  ///
  /// In th, this message translates to:
  /// **'ขอคอยน์เพิ่ม'**
  String get askCoins;

  /// No description provided for @balanceTrade.
  ///
  /// In th, this message translates to:
  /// **'ปรับสมดุลการแลก'**
  String get balanceTrade;

  /// No description provided for @bannedByAdmin.
  ///
  /// In th, this message translates to:
  /// **'ถูกระงับโดยผู้ดูแลระบบ'**
  String get bannedByAdmin;

  /// No description provided for @bannerGiveawayChip.
  ///
  /// In th, this message translates to:
  /// **'ให้ฟรี'**
  String get bannerGiveawayChip;

  /// No description provided for @bannerGiveawayHeadline.
  ///
  /// In th, this message translates to:
  /// **'พื้นที่แห่งการให้\nของที่คุณไม่ใช้ อาจเป็นของที่ใครกำลังตามหา'**
  String get bannerGiveawayHeadline;

  /// No description provided for @bannerMatchChip.
  ///
  /// In th, this message translates to:
  /// **'แมตช์'**
  String get bannerMatchChip;

  /// No description provided for @bannerMatchHeadline.
  ///
  /// In th, this message translates to:
  /// **'แลกตามความต้องการ\nบอกสิ่งที่อยากได้ เราหาคู่แลกให้'**
  String get bannerMatchHeadline;

  /// No description provided for @bannerStudentChip.
  ///
  /// In th, this message translates to:
  /// **'นักศึกษา'**
  String get bannerStudentChip;

  /// No description provided for @bannerStudentHeadline.
  ///
  /// In th, this message translates to:
  /// **'ตลาดนักศึกษา\nแลกเปลี่ยนกับเพื่อนนักศึกษาเท่านั้น'**
  String get bannerStudentHeadline;

  /// No description provided for @bioHint.
  ///
  /// In th, this message translates to:
  /// **'เล่าเกี่ยวกับตัวคุณ หรือของที่อยากแลก'**
  String get bioHint;

  /// No description provided for @bioLabel.
  ///
  /// In th, this message translates to:
  /// **'แนะนำตัว'**
  String get bioLabel;

  /// No description provided for @camera.
  ///
  /// In th, this message translates to:
  /// **'กล้อง'**
  String get camera;

  /// No description provided for @cancel.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิก'**
  String get cancel;

  /// No description provided for @cancelDeal.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกดีลนี้'**
  String get cancelDeal;

  /// No description provided for @cancelTradeFailed.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกการแลกเปลี่ยนไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'**
  String get cancelTradeFailed;

  /// No description provided for @cannotAcceptOffer.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถรับข้อเสนอนี้ได้'**
  String get cannotAcceptOffer;

  /// No description provided for @catBooks.
  ///
  /// In th, this message translates to:
  /// **'หนังสือ & เครื่องเขียน'**
  String get catBooks;

  /// No description provided for @catFashion.
  ///
  /// In th, this message translates to:
  /// **'แฟชั่น & เครื่องแต่งกาย'**
  String get catFashion;

  /// No description provided for @catGames.
  ///
  /// In th, this message translates to:
  /// **'เกม & ของเล่น'**
  String get catGames;

  /// No description provided for @catGeneral.
  ///
  /// In th, this message translates to:
  /// **'ทั่วไป'**
  String get catGeneral;

  /// No description provided for @catHealth.
  ///
  /// In th, this message translates to:
  /// **'สุขภาพ & ความงาม'**
  String get catHealth;

  /// No description provided for @catHome.
  ///
  /// In th, this message translates to:
  /// **'ของใช้ในบ้าน & เฟอร์นิเจอร์'**
  String get catHome;

  /// No description provided for @catIt.
  ///
  /// In th, this message translates to:
  /// **'อุปกรณ์ไอที & แก็ดเจ็ต'**
  String get catIt;

  /// No description provided for @catMusic.
  ///
  /// In th, this message translates to:
  /// **'ดนตรี & ศิลปะ'**
  String get catMusic;

  /// No description provided for @catOther.
  ///
  /// In th, this message translates to:
  /// **'อื่นๆ'**
  String get catOther;

  /// No description provided for @catPets.
  ///
  /// In th, this message translates to:
  /// **'อุปกรณ์สัตว์เลี้ยง'**
  String get catPets;

  /// No description provided for @catSports.
  ///
  /// In th, this message translates to:
  /// **'กีฬา & กิจกรรมกลางแจ้ง'**
  String get catSports;

  /// No description provided for @catVehicles.
  ///
  /// In th, this message translates to:
  /// **'ยานพาหนะ & อะไหล่'**
  String get catVehicles;

  /// No description provided for @catWishlist.
  ///
  /// In th, this message translates to:
  /// **'รายการโปรด'**
  String get catWishlist;

  /// No description provided for @categories.
  ///
  /// In th, this message translates to:
  /// **'หมวดหมู่'**
  String get categories;

  /// No description provided for @category.
  ///
  /// In th, this message translates to:
  /// **'หมวดหมู่'**
  String get category;

  /// No description provided for @changePassword.
  ///
  /// In th, this message translates to:
  /// **'เปลี่ยนรหัสผ่าน'**
  String get changePassword;

  /// No description provided for @changePasswordSubtitle.
  ///
  /// In th, this message translates to:
  /// **'ส่งลิงก์ตั้งรหัสใหม่ไปที่อีเมล'**
  String get changePasswordSubtitle;

  /// No description provided for @changedMindReason.
  ///
  /// In th, this message translates to:
  /// **'เปลี่ยนใจไม่แลกแล้ว'**
  String get changedMindReason;

  /// No description provided for @chat.
  ///
  /// In th, this message translates to:
  /// **'ห้องแชต'**
  String get chat;

  /// No description provided for @chatGone.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบห้องแชตนี้ อาจถูกลบไปแล้ว'**
  String get chatGone;

  /// No description provided for @chatNotFound.
  ///
  /// In th, this message translates to:
  /// **'ห้องแชต (ไม่พบข้อมูล)'**
  String get chatNotFound;

  /// No description provided for @chatPartner.
  ///
  /// In th, this message translates to:
  /// **'คู่สนทนา'**
  String get chatPartner;

  /// No description provided for @chatRead.
  ///
  /// In th, this message translates to:
  /// **'อ่านแล้ว'**
  String get chatRead;

  /// No description provided for @chooseCategories.
  ///
  /// In th, this message translates to:
  /// **'เลือกหมวดหมู่'**
  String get chooseCategories;

  /// No description provided for @chooseCategory.
  ///
  /// In th, this message translates to:
  /// **'เลือกหมวดหมู่'**
  String get chooseCategory;

  /// No description provided for @chooseCategoryFirst.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเลือกหมวดหมู่'**
  String get chooseCategoryFirst;

  /// No description provided for @chooseConditionFirst.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเลือกสภาพสินค้า'**
  String get chooseConditionFirst;

  /// No description provided for @chooseManyCategories.
  ///
  /// In th, this message translates to:
  /// **'เลือกได้มากกว่า 1 หมวด'**
  String get chooseManyCategories;

  /// No description provided for @close.
  ///
  /// In th, this message translates to:
  /// **'ปิด'**
  String get close;

  /// No description provided for @closeSearch.
  ///
  /// In th, this message translates to:
  /// **'ปิดการค้นหา'**
  String get closeSearch;

  /// No description provided for @coinEntry.
  ///
  /// In th, this message translates to:
  /// **'รายการคอยน์'**
  String get coinEntry;

  /// No description provided for @coinEscrowLock.
  ///
  /// In th, this message translates to:
  /// **'กันคอยน์เข้ากองกลาง'**
  String get coinEscrowLock;

  /// No description provided for @coinHistory.
  ///
  /// In th, this message translates to:
  /// **'ประวัติคอยน์'**
  String get coinHistory;

  /// No description provided for @coinReceived.
  ///
  /// In th, this message translates to:
  /// **'ได้รับคอยน์'**
  String get coinReceived;

  /// No description provided for @coinRefund.
  ///
  /// In th, this message translates to:
  /// **'คืนคอยน์'**
  String get coinRefund;

  /// No description provided for @coinValue.
  ///
  /// In th, this message translates to:
  /// **'มูลค่าคอยน์'**
  String get coinValue;

  /// No description provided for @coinsCount.
  ///
  /// In th, this message translates to:
  /// **'{n} คอยน์'**
  String coinsCount(String n);

  /// No description provided for @coinsUnit.
  ///
  /// In th, this message translates to:
  /// **'คอยน์'**
  String get coinsUnit;

  /// No description provided for @condGood.
  ///
  /// In th, this message translates to:
  /// **'มือสองสภาพดี'**
  String get condGood;

  /// No description provided for @condLikeNew.
  ///
  /// In th, this message translates to:
  /// **'มือสองสภาพนางฟ้า'**
  String get condLikeNew;

  /// No description provided for @condNew.
  ///
  /// In th, this message translates to:
  /// **'มือหนึ่ง'**
  String get condNew;

  /// No description provided for @condWorn.
  ///
  /// In th, this message translates to:
  /// **'มือสองเสียหายเล็กน้อย'**
  String get condWorn;

  /// No description provided for @condition.
  ///
  /// In th, this message translates to:
  /// **'สภาพ'**
  String get condition;

  /// No description provided for @conditionTip.
  ///
  /// In th, this message translates to:
  /// **'การระบุสภาพตามจริงจะช่วยให้การแลกเปลี่ยนเป็นไปอย่างราบรื่น'**
  String get conditionTip;

  /// No description provided for @conditionUnknown.
  ///
  /// In th, this message translates to:
  /// **'ไม่ระบุสภาพ'**
  String get conditionUnknown;

  /// No description provided for @confidenceHigh.
  ///
  /// In th, this message translates to:
  /// **'มั่นใจสูง'**
  String get confidenceHigh;

  /// No description provided for @confidenceLow.
  ///
  /// In th, this message translates to:
  /// **'มั่นใจต่ำ ควรตรวจสอบ'**
  String get confidenceLow;

  /// No description provided for @confidenceMedium.
  ///
  /// In th, this message translates to:
  /// **'มั่นใจปานกลาง'**
  String get confidenceMedium;

  /// No description provided for @confirm.
  ///
  /// In th, this message translates to:
  /// **'ยืนยัน'**
  String get confirm;

  /// No description provided for @confirmAppleDelete.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันด้วย Apple และลบบัญชี'**
  String get confirmAppleDelete;

  /// No description provided for @confirmGoogleDelete.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันด้วย Google และลบบัญชี'**
  String get confirmGoogleDelete;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันรหัสผ่าน'**
  String get confirmPasswordLabel;

  /// No description provided for @confirmStartChat.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันและเริ่มแชต'**
  String get confirmStartChat;

  /// No description provided for @contactTeam.
  ///
  /// In th, this message translates to:
  /// **'ติดต่อทีมงาน'**
  String get contactTeam;

  /// No description provided for @continueWithApple.
  ///
  /// In th, this message translates to:
  /// **'ดำเนินการต่อด้วย Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithGoogle.
  ///
  /// In th, this message translates to:
  /// **'ดำเนินการต่อด้วย Google'**
  String get continueWithGoogle;

  /// No description provided for @counter.
  ///
  /// In th, this message translates to:
  /// **'ต่อรอง'**
  String get counter;

  /// No description provided for @counterOfferFailed.
  ///
  /// In th, this message translates to:
  /// **'ยื่นข้อเสนอต่อรองไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get counterOfferFailed;

  /// No description provided for @counterOfferSubtitle.
  ///
  /// In th, this message translates to:
  /// **'ปรับเปลี่ยนข้อเสนอของคุณ'**
  String get counterOfferSubtitle;

  /// No description provided for @counterOfferTitle.
  ///
  /// In th, this message translates to:
  /// **'ต่อรองข้อเสนอ'**
  String get counterOfferTitle;

  /// No description provided for @counterSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งข้อเสนอต่อรองเรียบร้อยแล้ว'**
  String get counterSent;

  /// No description provided for @cover.
  ///
  /// In th, this message translates to:
  /// **'ปก'**
  String get cover;

  /// No description provided for @coverPhoto.
  ///
  /// In th, this message translates to:
  /// **'รูปหน้าปก'**
  String get coverPhoto;

  /// No description provided for @createAccount.
  ///
  /// In th, this message translates to:
  /// **'สร้างบัญชี'**
  String get createAccount;

  /// No description provided for @createAccountSubtitle.
  ///
  /// In th, this message translates to:
  /// **'เข้าร่วมตลาดแลกของ แลกสิ่งที่คุณมี'**
  String get createAccountSubtitle;

  /// No description provided for @createOfferFailed.
  ///
  /// In th, this message translates to:
  /// **'สร้างข้อเสนอไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get createOfferFailed;

  /// No description provided for @cropPhoto.
  ///
  /// In th, this message translates to:
  /// **'ครอปรูปภาพ'**
  String get cropPhoto;

  /// No description provided for @cropProfilePhoto.
  ///
  /// In th, this message translates to:
  /// **'ครอบตัดรูปโปรไฟล์'**
  String get cropProfilePhoto;

  /// No description provided for @currentLocation.
  ///
  /// In th, this message translates to:
  /// **'ตำแหน่งปัจจุบัน'**
  String get currentLocation;

  /// No description provided for @currentPassword.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านปัจจุบัน'**
  String get currentPassword;

  /// No description provided for @daysAgo.
  ///
  /// In th, this message translates to:
  /// **'{n} วันที่แล้ว'**
  String daysAgo(int n);

  /// No description provided for @dealAgreed.
  ///
  /// In th, this message translates to:
  /// **'ตกลงแลกเปลี่ยนแล้ว'**
  String get dealAgreed;

  /// No description provided for @dealStatusInvalid.
  ///
  /// In th, this message translates to:
  /// **'สถานะดีลไม่ถูกต้อง'**
  String get dealStatusInvalid;

  /// No description provided for @dealUpdated.
  ///
  /// In th, this message translates to:
  /// **'มีการอัปเดตใหม่ในดีลนี้'**
  String get dealUpdated;

  /// No description provided for @decline.
  ///
  /// In th, this message translates to:
  /// **'ไม่ยอมรับ'**
  String get decline;

  /// No description provided for @defaultUserName.
  ///
  /// In th, this message translates to:
  /// **'ผู้ใช้งาน'**
  String get defaultUserName;

  /// No description provided for @delCoins.
  ///
  /// In th, this message translates to:
  /// **'คอยน์คงเหลือทั้งหมด'**
  String get delCoins;

  /// No description provided for @delListings.
  ///
  /// In th, this message translates to:
  /// **'ประกาศที่ยังไม่ได้แลก พร้อมรูปภาพ'**
  String get delListings;

  /// No description provided for @delOffers.
  ///
  /// In th, this message translates to:
  /// **'ข้อเสนอที่ยังรอตอบ (ระบบจะยกเลิกและแจ้งอีกฝ่ายในแชต)'**
  String get delOffers;

  /// No description provided for @delPersonal.
  ///
  /// In th, this message translates to:
  /// **'ข้อมูลส่วนตัว: ชื่อ อีเมล เบอร์โทร รูปโปรไฟล์ และข้อมูลแนะนำตัว'**
  String get delPersonal;

  /// No description provided for @delWants.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่อยากได้ และคู่แลกที่ระบบจับให้'**
  String get delWants;

  /// No description provided for @delete.
  ///
  /// In th, this message translates to:
  /// **'ลบ'**
  String get delete;

  /// No description provided for @deleteAccount.
  ///
  /// In th, this message translates to:
  /// **'ลบบัญชี'**
  String get deleteAccount;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In th, this message translates to:
  /// **'ลบบัญชีไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'**
  String get deleteAccountFailed;

  /// No description provided for @deleteChat.
  ///
  /// In th, this message translates to:
  /// **'ลบแชต'**
  String get deleteChat;

  /// No description provided for @deleteChatFailed.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถลบห้องสนทนานี้ได้'**
  String get deleteChatFailed;

  /// No description provided for @deleteChatMessage.
  ///
  /// In th, this message translates to:
  /// **'ข้อความทั้งหมดในห้องนี้จะหายไป และกู้คืนไม่ได้'**
  String get deleteChatMessage;

  /// No description provided for @deleteChatTitle.
  ///
  /// In th, this message translates to:
  /// **'ลบห้องแชตนี้?'**
  String get deleteChatTitle;

  /// No description provided for @deleteConfirmWord.
  ///
  /// In th, this message translates to:
  /// **'ลบบัญชี'**
  String get deleteConfirmWord;

  /// No description provided for @deleteDraft.
  ///
  /// In th, this message translates to:
  /// **'ลบแบบร่าง'**
  String get deleteDraft;

  /// No description provided for @deleteDraftMessage.
  ///
  /// In th, this message translates to:
  /// **'แบบร่างและรูปในแบบร่างนี้จะถูกลบออกจากเครื่อง'**
  String get deleteDraftMessage;

  /// No description provided for @deleteDraftTitle.
  ///
  /// In th, this message translates to:
  /// **'ลบแบบร่างนี้?'**
  String get deleteDraftTitle;

  /// No description provided for @deleteFailedRetry.
  ///
  /// In th, this message translates to:
  /// **'ลบไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get deleteFailedRetry;

  /// No description provided for @deleteIrreversible.
  ///
  /// In th, this message translates to:
  /// **'การลบบัญชีย้อนกลับไม่ได้'**
  String get deleteIrreversible;

  /// No description provided for @deleteItem.
  ///
  /// In th, this message translates to:
  /// **'ลบสิ่งของ'**
  String get deleteItem;

  /// No description provided for @deleteItemMessage.
  ///
  /// In th, this message translates to:
  /// **'ข้อเสนอที่เกี่ยวข้องทั้งหมดจะถูกยกเลิกด้วย และกู้คืนไม่ได้'**
  String get deleteItemMessage;

  /// No description provided for @deleteItemTitle.
  ///
  /// In th, this message translates to:
  /// **'ลบสิ่งของชิ้นนี้?'**
  String get deleteItemTitle;

  /// No description provided for @deleteNotes.
  ///
  /// In th, this message translates to:
  /// **'ถ้ามีการแลกที่ตกลงแล้วแต่ยังไม่ส่งมอบ ต้องส่งมอบหรือยกเลิกให้เรียบร้อยก่อน\nหากสมัครใหม่ด้วยอีเมลเดิม จะไม่ได้รับคอยน์เริ่มต้นอีก'**
  String get deleteNotes;

  /// No description provided for @deletePermanently.
  ///
  /// In th, this message translates to:
  /// **'ลบบัญชีถาวร'**
  String get deletePermanently;

  /// No description provided for @deletedItem.
  ///
  /// In th, this message translates to:
  /// **'สิ่งของที่ถูกลบแล้ว'**
  String get deletedItem;

  /// No description provided for @deletedShort.
  ///
  /// In th, this message translates to:
  /// **'ถูกลบไปแล้ว'**
  String get deletedShort;

  /// No description provided for @describeItemHint.
  ///
  /// In th, this message translates to:
  /// **'อธิบายสิ่งของของคุณ เช่น แบรนด์, อายุการใช้งาน, ตำหนิ...'**
  String get describeItemHint;

  /// No description provided for @details.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียด'**
  String get details;

  /// No description provided for @deviceNotifications.
  ///
  /// In th, this message translates to:
  /// **'การแจ้งเตือนของเครื่อง'**
  String get deviceNotifications;

  /// No description provided for @directTradeNoCoins.
  ///
  /// In th, this message translates to:
  /// **'ใช้สิ่งของแลกเปลี่ยนกันโดยตรง ไม่มีการใช้คอยน์'**
  String get directTradeNoCoins;

  /// No description provided for @discard.
  ///
  /// In th, this message translates to:
  /// **'ลบทิ้ง'**
  String get discard;

  /// No description provided for @discardChanges.
  ///
  /// In th, this message translates to:
  /// **'ไม่บันทึกการแก้ไข'**
  String get discardChanges;

  /// No description provided for @displayNameLabel.
  ///
  /// In th, this message translates to:
  /// **'ชื่อที่แสดง'**
  String get displayNameLabel;

  /// No description provided for @distanceKm.
  ///
  /// In th, this message translates to:
  /// **'~{km} กม.'**
  String distanceKm(String km);

  /// No description provided for @distanceUnder1.
  ///
  /// In th, this message translates to:
  /// **'< 1 กม.'**
  String get distanceUnder1;

  /// No description provided for @done.
  ///
  /// In th, this message translates to:
  /// **'ตกลง'**
  String get done;

  /// No description provided for @draft.
  ///
  /// In th, this message translates to:
  /// **'แบบร่าง'**
  String get draft;

  /// No description provided for @draftSaveFailed.
  ///
  /// In th, this message translates to:
  /// **'บันทึกแบบร่างไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get draftSaveFailed;

  /// No description provided for @draftSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกแบบร่างแล้ว ดูได้ที่ ประกาศของฉัน > แบบร่าง'**
  String get draftSaved;

  /// No description provided for @draftWithCount.
  ///
  /// In th, this message translates to:
  /// **'แบบร่าง ({n})'**
  String draftWithCount(int n);

  /// No description provided for @editItem.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขสิ่งของ'**
  String get editItem;

  /// No description provided for @editProfile.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขโปรไฟล์'**
  String get editProfile;

  /// No description provided for @editProfileSubtitle.
  ///
  /// In th, this message translates to:
  /// **'ชื่อ รูป แนะนำตัว เบอร์โทร'**
  String get editProfileSubtitle;

  /// No description provided for @email.
  ///
  /// In th, this message translates to:
  /// **'อีเมล'**
  String get email;

  /// No description provided for @emailAddress.
  ///
  /// In th, this message translates to:
  /// **'อีเมล'**
  String get emailAddress;

  /// No description provided for @emailHint.
  ///
  /// In th, this message translates to:
  /// **'email@example.com'**
  String get emailHint;

  /// No description provided for @emailInUse.
  ///
  /// In th, this message translates to:
  /// **'อีเมลนี้ถูกใช้งานในระบบแล้ว'**
  String get emailInUse;

  /// No description provided for @emailLabel.
  ///
  /// In th, this message translates to:
  /// **'อีเมล'**
  String get emailLabel;

  /// No description provided for @emailTooOften.
  ///
  /// In th, this message translates to:
  /// **'ส่งอีเมลบ่อยเกินไป กรุณารอสักครู่'**
  String get emailTooOften;

  /// No description provided for @emailUsesOtherMethod.
  ///
  /// In th, this message translates to:
  /// **'อีเมลนี้สมัครไว้ด้วยวิธีอื่น กรุณาเข้าสู่ระบบด้วยวิธีที่เคยใช้'**
  String get emailUsesOtherMethod;

  /// No description provided for @enterOtherCode.
  ///
  /// In th, this message translates to:
  /// **'กรอกรหัสของอีกฝ่าย'**
  String get enterOtherCode;

  /// No description provided for @errorNewline.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาด:\n{detail}'**
  String errorNewline(String detail);

  /// No description provided for @errorWithDetail.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาด: {detail}'**
  String errorWithDetail(String detail);

  /// No description provided for @errorWithDetailShort.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาด: {detail}'**
  String errorWithDetailShort(String detail);

  /// No description provided for @escrowNotFound.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบข้อมูลสัญญากองกลาง'**
  String get escrowNotFound;

  /// No description provided for @estimatedValue.
  ///
  /// In th, this message translates to:
  /// **'มูลค่าประเมิน'**
  String get estimatedValue;

  /// No description provided for @estimatedValueCoins.
  ///
  /// In th, this message translates to:
  /// **'ราคาประเมิน (คอยน์)'**
  String get estimatedValueCoins;

  /// No description provided for @estimatedValueHint.
  ///
  /// In th, this message translates to:
  /// **'ช่วยให้ผู้อื่นคำนวณการใช้คอยน์เพื่อชดเชยส่วนต่างได้'**
  String get estimatedValueHint;

  /// No description provided for @facDentistry.
  ///
  /// In th, this message translates to:
  /// **'ทันตแพทยศาสตร์'**
  String get facDentistry;

  /// No description provided for @facEngineering.
  ///
  /// In th, this message translates to:
  /// **'วิศวกรรมศาสตร์'**
  String get facEngineering;

  /// No description provided for @facLiberalArts.
  ///
  /// In th, this message translates to:
  /// **'ศิลปศาสตร์'**
  String get facLiberalArts;

  /// No description provided for @facManagement.
  ///
  /// In th, this message translates to:
  /// **'วิทยาการจัดการ'**
  String get facManagement;

  /// No description provided for @facMedicine.
  ///
  /// In th, this message translates to:
  /// **'แพทยศาสตร์'**
  String get facMedicine;

  /// No description provided for @facNaturalResources.
  ///
  /// In th, this message translates to:
  /// **'ทรัพยากรธรรมชาติ'**
  String get facNaturalResources;

  /// No description provided for @facNursing.
  ///
  /// In th, this message translates to:
  /// **'พยาบาลศาสตร์'**
  String get facNursing;

  /// No description provided for @facPharmacy.
  ///
  /// In th, this message translates to:
  /// **'เภสัชศาสตร์'**
  String get facPharmacy;

  /// No description provided for @facScience.
  ///
  /// In th, this message translates to:
  /// **'วิทยาศาสตร์'**
  String get facScience;

  /// No description provided for @facultyHint.
  ///
  /// In th, this message translates to:
  /// **'เลือกคณะของคุณ'**
  String get facultyHint;

  /// No description provided for @facultyLabel.
  ///
  /// In th, this message translates to:
  /// **'คณะ'**
  String get facultyLabel;

  /// No description provided for @faq.
  ///
  /// In th, this message translates to:
  /// **'คำถามที่พบบ่อย'**
  String get faq;

  /// No description provided for @faq1A.
  ///
  /// In th, this message translates to:
  /// **'คอยน์เสมือนในแอป ไม่ใช่เงินจริง ใช้ชดเชยส่วนต่างเวลามูลค่าของสองฝั่งไม่เท่ากัน'**
  String get faq1A;

  /// No description provided for @faq1Q.
  ///
  /// In th, this message translates to:
  /// **'คอยน์คืออะไร'**
  String get faq1Q;

  /// No description provided for @faq2A.
  ///
  /// In th, this message translates to:
  /// **'ถ้ายกเลิกก่อนยืนยันการรับของ คอยน์ที่กันไว้จะคืนให้เจ้าของเดิมเต็มจำนวน'**
  String get faq2A;

  /// No description provided for @faq2Q.
  ///
  /// In th, this message translates to:
  /// **'ถ้ายกเลิกดีลกลางทาง คอยน์จะเป็นยังไง'**
  String get faq2Q;

  /// No description provided for @faq3A.
  ///
  /// In th, this message translates to:
  /// **'ของที่อยู่ระหว่างแลกเปลี่ยนจะถูกล็อกไว้จนกว่าดีลจะจบหรือถูกยกเลิก'**
  String get faq3A;

  /// No description provided for @faq3Q.
  ///
  /// In th, this message translates to:
  /// **'ทำไมแก้ไขหรือลบของบางชิ้นไม่ได้'**
  String get faq3Q;

  /// No description provided for @faq4A.
  ///
  /// In th, this message translates to:
  /// **'ระบุคณะและชั้นปีในหน้าแก้ไขโปรไฟล์ แล้วจะเห็นตลาดนักศึกษาและได้ป้ายหมวกบนโปรไฟล์'**
  String get faq4A;

  /// No description provided for @faq4Q.
  ///
  /// In th, this message translates to:
  /// **'ป้ายนักศึกษาได้มายังไง'**
  String get faq4Q;

  /// No description provided for @favoriteSaveFailed.
  ///
  /// In th, this message translates to:
  /// **'บันทึกรายการโปรดไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'**
  String get favoriteSaveFailed;

  /// No description provided for @fetchError.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาดในการดึงข้อมูล'**
  String get fetchError;

  /// No description provided for @fillAllFields.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกข้อมูลให้ครบทุกช่อง'**
  String get fillAllFields;

  /// No description provided for @fillAllInfo.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกข้อมูลให้ครบถ้วน'**
  String get fillAllInfo;

  /// No description provided for @fillEmailPassword.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกอีเมลและรหัสผ่านให้ครบถ้วน'**
  String get fillEmailPassword;

  /// No description provided for @filterAccepted.
  ///
  /// In th, this message translates to:
  /// **'ตอบรับ'**
  String get filterAccepted;

  /// No description provided for @filterActiveTrades.
  ///
  /// In th, this message translates to:
  /// **'กำลังแลก'**
  String get filterActiveTrades;

  /// No description provided for @filterAll.
  ///
  /// In th, this message translates to:
  /// **'ทั้งหมด'**
  String get filterAll;

  /// No description provided for @filterCancelled.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิก'**
  String get filterCancelled;

  /// No description provided for @filterCompleted.
  ///
  /// In th, this message translates to:
  /// **'สำเร็จแล้ว'**
  String get filterCompleted;

  /// No description provided for @filterPending.
  ///
  /// In th, this message translates to:
  /// **'รอตอบ'**
  String get filterPending;

  /// No description provided for @filterRejected.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธ'**
  String get filterRejected;

  /// No description provided for @filterUnread.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่อ่าน'**
  String get filterUnread;

  /// No description provided for @firstLoginTermsIntro.
  ///
  /// In th, this message translates to:
  /// **'นี่เป็นการเข้าใช้งานครั้งแรกของบัญชีนี้ กรุณาอ่านข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัวให้จบ ก่อนกดยอมรับเพื่อสร้างบัญชี'**
  String get firstLoginTermsIntro;

  /// No description provided for @forItem.
  ///
  /// In th, this message translates to:
  /// **'สำหรับสิ่งของ: {item}'**
  String forItem(String item);

  /// No description provided for @forgotPassword.
  ///
  /// In th, this message translates to:
  /// **'ลืมรหัสผ่าน?'**
  String get forgotPassword;

  /// No description provided for @foundMatches.
  ///
  /// In th, this message translates to:
  /// **'เจอ {n} แมตช์'**
  String foundMatches(int n);

  /// No description provided for @free.
  ///
  /// In th, this message translates to:
  /// **'ฟรี'**
  String get free;

  /// No description provided for @fromReviews.
  ///
  /// In th, this message translates to:
  /// **'จาก {n} รีวิว'**
  String fromReviews(int n);

  /// No description provided for @fullNameHint.
  ///
  /// In th, this message translates to:
  /// **'ชื่อของคุณ'**
  String get fullNameHint;

  /// No description provided for @fullNameLabel.
  ///
  /// In th, this message translates to:
  /// **'ชื่อ'**
  String get fullNameLabel;

  /// No description provided for @gallery.
  ///
  /// In th, this message translates to:
  /// **'คลังภาพ'**
  String get gallery;

  /// No description provided for @getStarted.
  ///
  /// In th, this message translates to:
  /// **'เริ่มเลย'**
  String get getStarted;

  /// No description provided for @giveCoins.
  ///
  /// In th, this message translates to:
  /// **'แถมคอยน์'**
  String get giveCoins;

  /// No description provided for @giveToThisPerson.
  ///
  /// In th, this message translates to:
  /// **'ให้คนนี้'**
  String get giveToThisPerson;

  /// No description provided for @giveawayChosen.
  ///
  /// In th, this message translates to:
  /// **'ได้รับเลือกแล้ว นัดรับของได้เลย'**
  String get giveawayChosen;

  /// No description provided for @giveawayHandedOver.
  ///
  /// In th, this message translates to:
  /// **'ส่งมอบสำเร็จ'**
  String get giveawayHandedOver;

  /// No description provided for @giveawayItems.
  ///
  /// In th, this message translates to:
  /// **'ของให้ฟรี'**
  String get giveawayItems;

  /// No description provided for @giveawayPostHint.
  ///
  /// In th, this message translates to:
  /// **'ไม่ต้องใช้คอยน์ คนที่อยากได้จะส่งคำขอพร้อมเหตุผล แล้วคุณเลือกเองว่าจะให้ใคร'**
  String get giveawayPostHint;

  /// No description provided for @giveawayRequest.
  ///
  /// In th, this message translates to:
  /// **'คำขอรับของฟรี'**
  String get giveawayRequest;

  /// No description provided for @giveawayTag.
  ///
  /// In th, this message translates to:
  /// **'ขอรับฟรี'**
  String get giveawayTag;

  /// No description provided for @giveawayValueNote.
  ///
  /// In th, this message translates to:
  /// **'ของชิ้นนี้ให้ฟรี'**
  String get giveawayValueNote;

  /// No description provided for @gotIt.
  ///
  /// In th, this message translates to:
  /// **'เข้าใจแล้ว'**
  String get gotIt;

  /// No description provided for @gpsOff.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเปิดบริการตำแหน่ง (GPS) ในเครื่องของคุณ'**
  String get gpsOff;

  /// No description provided for @handoverMessage.
  ///
  /// In th, this message translates to:
  /// **'ขอรหัส 6 หลักจากอีกฝ่ายตอนได้รับของแล้ว'**
  String get handoverMessage;

  /// No description provided for @handoverTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันการรับของ'**
  String get handoverTitle;

  /// No description provided for @haveAccount.
  ///
  /// In th, this message translates to:
  /// **'มีบัญชีอยู่แล้ว? '**
  String get haveAccount;

  /// No description provided for @help.
  ///
  /// In th, this message translates to:
  /// **'ช่วยเหลือ'**
  String get help;

  /// No description provided for @hiddenWhileBanned.
  ///
  /// In th, this message translates to:
  /// **'ซ่อนไว้ระหว่างที่บัญชีของคุณถูกระงับ'**
  String get hiddenWhileBanned;

  /// No description provided for @hoursAgo.
  ///
  /// In th, this message translates to:
  /// **'{n} ชม.ที่แล้ว'**
  String hoursAgo(int n);

  /// No description provided for @howToUse.
  ///
  /// In th, this message translates to:
  /// **'วิธีใช้งาน'**
  String get howToUse;

  /// No description provided for @howToUseSubtitle.
  ///
  /// In th, this message translates to:
  /// **'ดูหน้าแนะนำและทัวร์แต่ละหน้าอีกครั้ง'**
  String get howToUseSubtitle;

  /// No description provided for @iAgreeTo.
  ///
  /// In th, this message translates to:
  /// **'ฉันยอมรับ'**
  String get iAgreeTo;

  /// No description provided for @inTradeLocked.
  ///
  /// In th, this message translates to:
  /// **'อยู่ระหว่างแลกเปลี่ยน แก้ไขหรือลบไม่ได้'**
  String get inTradeLocked;

  /// No description provided for @inTradeNow.
  ///
  /// In th, this message translates to:
  /// **'กำลังแลกเปลี่ยนอยู่'**
  String get inTradeNow;

  /// No description provided for @invalidEmail.
  ///
  /// In th, this message translates to:
  /// **'รูปแบบอีเมลไม่ถูกต้อง'**
  String get invalidEmail;

  /// No description provided for @itemDeleted.
  ///
  /// In th, this message translates to:
  /// **'สิ่งของถูกลบไปแล้ว'**
  String get itemDeleted;

  /// No description provided for @itemDeletedOffersCancelled.
  ///
  /// In th, this message translates to:
  /// **'ลบสิ่งของและยกเลิกข้อเสนอที่เกี่ยวข้องเรียบร้อย'**
  String get itemDeletedOffersCancelled;

  /// No description provided for @itemDetails.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียดสิ่งของ'**
  String get itemDetails;

  /// No description provided for @itemForItem.
  ///
  /// In th, this message translates to:
  /// **'แลกของต่อของ'**
  String get itemForItem;

  /// No description provided for @itemInTradeMessage.
  ///
  /// In th, this message translates to:
  /// **'คุณมีข้อเสนอกับสินค้าชิ้นนี้ที่ยังไม่จบ ดูความคืบหน้าได้ในห้องแชต'**
  String get itemInTradeMessage;

  /// No description provided for @itemInTradeTitle.
  ///
  /// In th, this message translates to:
  /// **'สินค้านี้กำลังแลกเปลี่ยนอยู่'**
  String get itemInTradeTitle;

  /// No description provided for @itemName.
  ///
  /// In th, this message translates to:
  /// **'ชื่อสิ่งของ'**
  String get itemName;

  /// No description provided for @itemUnavailable.
  ///
  /// In th, this message translates to:
  /// **'สิ่งของนี้ไม่พร้อมแลก'**
  String get itemUnavailable;

  /// No description provided for @itemsCount.
  ///
  /// In th, this message translates to:
  /// **'{n} ชิ้น'**
  String itemsCount(int n);

  /// No description provided for @itemsOnly.
  ///
  /// In th, this message translates to:
  /// **'แลกของเท่านั้น'**
  String get itemsOnly;

  /// No description provided for @justNow.
  ///
  /// In th, this message translates to:
  /// **'เมื่อสักครู่'**
  String get justNow;

  /// No description provided for @keepAsDraftMessage.
  ///
  /// In th, this message translates to:
  /// **'ของชิ้นนี้ยังไม่ได้โพสต์ เก็บเป็นแบบร่างไว้แล้วกลับมาโพสต์ทีหลังได้ หรือจะลบทิ้งก็ได้'**
  String get keepAsDraftMessage;

  /// No description provided for @keepAsDraftTitle.
  ///
  /// In th, this message translates to:
  /// **'เก็บเป็นแบบร่างไว้ไหม?'**
  String get keepAsDraftTitle;

  /// No description provided for @keepEditing.
  ///
  /// In th, this message translates to:
  /// **'แก้ต่อ'**
  String get keepEditing;

  /// No description provided for @keptChats.
  ///
  /// In th, this message translates to:
  /// **'แชต รีวิว และประวัติการแลกที่อีกฝ่ายยังต้องใช้ โดยจะแสดงชื่อคุณเป็น \"ผู้ใช้ที่ลบบัญชีแล้ว\"'**
  String get keptChats;

  /// No description provided for @language.
  ///
  /// In th, this message translates to:
  /// **'ภาษา'**
  String get language;

  /// No description provided for @lastEdited.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขล่าสุด {date}'**
  String lastEdited(String date);

  /// No description provided for @later.
  ///
  /// In th, this message translates to:
  /// **'ไว้ทีหลัง'**
  String get later;

  /// No description provided for @loadError.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาดในการโหลดข้อมูล'**
  String get loadError;

  /// No description provided for @loadFailedRetry.
  ///
  /// In th, this message translates to:
  /// **'โหลดข้อมูลไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get loadFailedRetry;

  /// No description provided for @loadingDeal.
  ///
  /// In th, this message translates to:
  /// **'กำลังโหลดข้อมูลดีล…'**
  String get loadingDeal;

  /// No description provided for @locationDenied.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถอัปเดตได้เนื่องจากคุณปฏิเสธการเข้าถึงตำแหน่ง'**
  String get locationDenied;

  /// No description provided for @locationDeniedForever.
  ///
  /// In th, this message translates to:
  /// **'การเข้าถึงตำแหน่งถูกปฏิเสธถาวร กรุณาไปเปิดในการตั้งค่าของเครื่อง'**
  String get locationDeniedForever;

  /// No description provided for @locationFailed.
  ///
  /// In th, this message translates to:
  /// **'หาตำแหน่งไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get locationFailed;

  /// No description provided for @locationFailedCheckGps.
  ///
  /// In th, this message translates to:
  /// **'หาตำแหน่งไม่สำเร็จ ตรวจสอบว่าเปิด GPS และอนุญาตการเข้าถึงตำแหน่ง'**
  String get locationFailedCheckGps;

  /// No description provided for @login.
  ///
  /// In th, this message translates to:
  /// **'เข้าสู่ระบบ'**
  String get login;

  /// No description provided for @loginFailed.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาดในการเข้าสู่ระบบ'**
  String get loginFailed;

  /// No description provided for @logout.
  ///
  /// In th, this message translates to:
  /// **'ออกจากระบบ'**
  String get logout;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In th, this message translates to:
  /// **'ออกจากบัญชีนี้บนเครื่องนี้ เข้าสู่ระบบใหม่ได้ทุกเมื่อ'**
  String get logoutConfirmMessage;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In th, this message translates to:
  /// **'ออกจากระบบ?'**
  String get logoutConfirmTitle;

  /// No description provided for @makeOffer.
  ///
  /// In th, this message translates to:
  /// **'ยื่นข้อเสนอ'**
  String get makeOffer;

  /// No description provided for @makeOfferSubtitle.
  ///
  /// In th, this message translates to:
  /// **'เสนอการแลกที่ยุติธรรมสำหรับสิ่งของนี้'**
  String get makeOfferSubtitle;

  /// No description provided for @manageReview.
  ///
  /// In th, this message translates to:
  /// **'จัดการคะแนน/รีวิว'**
  String get manageReview;

  /// No description provided for @markAllRead.
  ///
  /// In th, this message translates to:
  /// **'อ่านทั้งหมด'**
  String get markAllRead;

  /// No description provided for @matchesFound.
  ///
  /// In th, this message translates to:
  /// **'แมตช์ที่เจอ'**
  String get matchesFound;

  /// No description provided for @matchesYourWish.
  ///
  /// In th, this message translates to:
  /// **'ตรงกับที่คุณอยากได้ '**
  String get matchesYourWish;

  /// No description provided for @matchingOn.
  ///
  /// In th, this message translates to:
  /// **'กำลังหาคู่แลกให้อยู่'**
  String get matchingOn;

  /// No description provided for @matchingOnHint.
  ///
  /// In th, this message translates to:
  /// **'เจอคนที่มีของที่คุณอยากได้ และอยากได้ของของคุณเมื่อไหร่ จะแจ้งเตือนทันที'**
  String get matchingOnHint;

  /// No description provided for @matchingPaused.
  ///
  /// In th, this message translates to:
  /// **'หยุดหาไว้ชั่วคราว'**
  String get matchingPaused;

  /// No description provided for @matchingPausedEmpty.
  ///
  /// In th, this message translates to:
  /// **'ระบบหยุดหาไว้อยู่ เปิดสวิตช์ด้านบนเพื่อหาต่อ'**
  String get matchingPausedEmpty;

  /// No description provided for @matchingPausedHint.
  ///
  /// In th, this message translates to:
  /// **'เปิดอีกครั้งเมื่อต้องการให้ระบบหาคู่แลกต่อ'**
  String get matchingPausedHint;

  /// No description provided for @messages.
  ///
  /// In th, this message translates to:
  /// **'ข้อความ'**
  String get messages;

  /// No description provided for @minutesAgo.
  ///
  /// In th, this message translates to:
  /// **'{n} นาทีที่แล้ว'**
  String minutesAgo(int n);

  /// No description provided for @moveToCurrentLocation.
  ///
  /// In th, this message translates to:
  /// **'ย้ายมาที่\nตำแหน่งปัจจุบัน'**
  String get moveToCurrentLocation;

  /// No description provided for @myItem.
  ///
  /// In th, this message translates to:
  /// **'ของฉัน'**
  String get myItem;

  /// No description provided for @myListings.
  ///
  /// In th, this message translates to:
  /// **'ประกาศของฉัน'**
  String get myListings;

  /// No description provided for @myWishes.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่ฉันอยากได้'**
  String get myWishes;

  /// No description provided for @navChat.
  ///
  /// In th, this message translates to:
  /// **'แชต'**
  String get navChat;

  /// No description provided for @navHome.
  ///
  /// In th, this message translates to:
  /// **'หน้าหลัก'**
  String get navHome;

  /// No description provided for @navMine.
  ///
  /// In th, this message translates to:
  /// **'ประกาศของฉัน'**
  String get navMine;

  /// No description provided for @navProfile.
  ///
  /// In th, this message translates to:
  /// **'โปรไฟล์'**
  String get navProfile;

  /// No description provided for @needLocationFirst.
  ///
  /// In th, this message translates to:
  /// **'ต้องเปิดตำแหน่งก่อน'**
  String get needLocationFirst;

  /// No description provided for @negotiation.
  ///
  /// In th, this message translates to:
  /// **'เจรจาแลกเปลี่ยน'**
  String get negotiation;

  /// No description provided for @newBadge.
  ///
  /// In th, this message translates to:
  /// **'ใหม่'**
  String get newBadge;

  /// No description provided for @newMatches.
  ///
  /// In th, this message translates to:
  /// **'{n} แมตช์ใหม่'**
  String newMatches(int n);

  /// No description provided for @next.
  ///
  /// In th, this message translates to:
  /// **'ถัดไป'**
  String get next;

  /// No description provided for @noAccountForEmail.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบบัญชีผู้ใช้ที่ใช้อีเมลนี้'**
  String get noAccountForEmail;

  /// No description provided for @noAccountYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีบัญชี? '**
  String get noAccountYet;

  /// No description provided for @noActiveDeals.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีดีลที่กำลังคุยอยู่'**
  String get noActiveDeals;

  /// No description provided for @noActiveDealsHint.
  ///
  /// In th, this message translates to:
  /// **'ยื่นข้อเสนอกับของที่สนใจ แล้วห้องแชตจะขึ้นที่นี่'**
  String get noActiveDealsHint;

  /// No description provided for @noActiveListings.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีของที่กำลังประกาศ'**
  String get noActiveListings;

  /// No description provided for @noActiveListingsHint.
  ///
  /// In th, this message translates to:
  /// **'ของที่ลงไว้และยังรอคนมาแลกจะอยู่ตรงนี้'**
  String get noActiveListingsHint;

  /// No description provided for @noActiveListingsMine.
  ///
  /// In th, this message translates to:
  /// **'คุณยังไม่มีสิ่งของที่กำลังลงประกาศอยู่'**
  String get noActiveListingsMine;

  /// No description provided for @noBioYet.
  ///
  /// In th, this message translates to:
  /// **'คุณยังไม่ได้เพิ่มไบโอ'**
  String get noBioYet;

  /// No description provided for @noChatSearchHint.
  ///
  /// In th, this message translates to:
  /// **'ลองค้นด้วยชื่อคน ชื่อของ หรือข้อความ'**
  String get noChatSearchHint;

  /// No description provided for @noChatSearchResults.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบแชตที่ค้นหา'**
  String get noChatSearchResults;

  /// No description provided for @noChats.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีแชต'**
  String get noChats;

  /// No description provided for @noChatsHint.
  ///
  /// In th, this message translates to:
  /// **'เมื่อคุณยื่นข้อเสนอ หรือมีคนสนใจของของคุณ ห้องแชตจะขึ้นที่นี่'**
  String get noChatsHint;

  /// No description provided for @noCoinHistory.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีประวัติคอยน์'**
  String get noCoinHistory;

  /// No description provided for @noCoinHistoryHint.
  ///
  /// In th, this message translates to:
  /// **'คอยน์ที่ได้รับหรือใช้ไปตอนแลกของจะแสดงที่นี่'**
  String get noCoinHistoryHint;

  /// No description provided for @noCoinsInOffer.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีการใช้คอยน์ในข้อเสนอนี้'**
  String get noCoinsInOffer;

  /// No description provided for @noCompletedDeals.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีดีลที่แลกสำเร็จ'**
  String get noCompletedDeals;

  /// No description provided for @noCompletedDealsHint.
  ///
  /// In th, this message translates to:
  /// **'ดีลที่ส่งมอบของกันเรียบร้อยแล้วจะอยู่ตรงนี้'**
  String get noCompletedDealsHint;

  /// No description provided for @noDraftFound.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบแบบร่างที่ค้นหา'**
  String get noDraftFound;

  /// No description provided for @noDraftNamed.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีแบบร่างที่ชื่อตรงกับ \"{query}\"'**
  String noDraftNamed(String query);

  /// No description provided for @noDrafts.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีแบบร่าง'**
  String get noDrafts;

  /// No description provided for @noDraftsHint.
  ///
  /// In th, this message translates to:
  /// **'ตอนลงของแล้วกดย้อนกลับ เลือก \"บันทึกแบบร่าง\" ของจะถูกเก็บไว้ที่นี่'**
  String get noDraftsHint;

  /// No description provided for @noEmailApp.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบแอปอีเมล ส่งมาที่ {email} ได้เลย'**
  String noEmailApp(String email);

  /// No description provided for @noGiveawayItems.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีของให้ฟรีในตอนนี้ ลองลงของที่ไม่ใช้แล้วให้คนอื่นดูไหม'**
  String get noGiveawayItems;

  /// No description provided for @noGoogleCredential.
  ///
  /// In th, this message translates to:
  /// **'ไม่ได้รับข้อมูลยืนยันตัวตนจาก Google'**
  String get noGoogleCredential;

  /// No description provided for @noInProgress.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีของที่กำลังแลก'**
  String get noInProgress;

  /// No description provided for @noInProgressHint.
  ///
  /// In th, this message translates to:
  /// **'เมื่อตอบรับข้อเสนอแล้ว ของชิ้นนั้นจะย้ายมาอยู่ตรงนี้'**
  String get noInProgressHint;

  /// No description provided for @noInternet.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้ กรุณาตรวจสอบการเชื่อมต่อ'**
  String get noInternet;

  /// No description provided for @noItemNamed.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีของที่ชื่อตรงกับ \"{query}\"'**
  String noItemNamed(String query);

  /// No description provided for @noItemsInCategory.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบของในหมวดนี้'**
  String get noItemsInCategory;

  /// No description provided for @noItemsInCategoryHint.
  ///
  /// In th, this message translates to:
  /// **'ลองเลือกหมวดอื่น หรือปรับตัวกรอง'**
  String get noItemsInCategoryHint;

  /// No description provided for @noItemsInSystem.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบสิ่งของในระบบ'**
  String get noItemsInSystem;

  /// No description provided for @noItemsToTrade.
  ///
  /// In th, this message translates to:
  /// **'คุณยังไม่มีสิ่งของให้แลก'**
  String get noItemsToTrade;

  /// No description provided for @noItemsYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีของให้แลกตอนนี้'**
  String get noItemsYet;

  /// No description provided for @noItemsYetHint.
  ///
  /// In th, this message translates to:
  /// **'เริ่มเป็นคนแรก ลงของที่ไม่ได้ใช้แล้วให้คนอื่นเห็น'**
  String get noItemsYetHint;

  /// No description provided for @noListingsYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีของที่ลงไว้'**
  String get noListingsYet;

  /// No description provided for @noListingsYetHint.
  ///
  /// In th, this message translates to:
  /// **'ลงของที่ไม่ได้ใช้แล้ว เพื่อแลกกับของที่คุณอยากได้'**
  String get noListingsYetHint;

  /// No description provided for @noMatchYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่เจอคู่แลก ระบบจะหาต่อเบื้องหลังและแจ้งเตือนเมื่อเจอ\nอย่าลืมลงประกาศของที่อยากเอามาแลกด้วยนะ'**
  String get noMatchYet;

  /// No description provided for @noNotifications.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีการแจ้งเตือน'**
  String get noNotifications;

  /// No description provided for @noNotificationsHint.
  ///
  /// In th, this message translates to:
  /// **'ข้อเสนอใหม่ การตอบรับ และความคืบหน้าของดีลจะแจ้งที่นี่'**
  String get noNotificationsHint;

  /// No description provided for @noPermission.
  ///
  /// In th, this message translates to:
  /// **'คุณไม่มีสิทธิ์ทำรายการนี้'**
  String get noPermission;

  /// No description provided for @noResultsFor.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบผลลัพธ์สำหรับ \"{query}\"'**
  String noResultsFor(String query);

  /// No description provided for @noReviewsYet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีรีวิว'**
  String get noReviewsYet;

  /// No description provided for @noSearchItems.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบของที่ค้นหา'**
  String get noSearchItems;

  /// No description provided for @noStudentItems.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีสิ่งของจากนักศึกษาที่ยืนยันตัวตนในขณะนี้'**
  String get noStudentItems;

  /// No description provided for @noTradeHistory.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีประวัติการแลกเปลี่ยน'**
  String get noTradeHistory;

  /// No description provided for @noTradeHistoryMine.
  ///
  /// In th, this message translates to:
  /// **'คุณยังไม่มีประวัติการแลกเปลี่ยน'**
  String get noTradeHistoryMine;

  /// No description provided for @noUnreadMessages.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีข้อความใหม่ที่ยังไม่ได้อ่าน'**
  String get noUnreadMessages;

  /// No description provided for @notAllowedAcceptOffer.
  ///
  /// In th, this message translates to:
  /// **'คุณไม่มีสิทธิ์ตอบรับข้อเสนอนี้'**
  String get notAllowedAcceptOffer;

  /// No description provided for @notAllowedConfirmDeal.
  ///
  /// In th, this message translates to:
  /// **'คุณไม่มีสิทธิ์ยืนยันดีลนี้'**
  String get notAllowedConfirmDeal;

  /// No description provided for @notSpecified.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้ระบุ'**
  String get notSpecified;

  /// No description provided for @notVerified.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ยืนยัน'**
  String get notVerified;

  /// No description provided for @nothingToSave.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่มีข้อมูลให้บันทึก'**
  String get nothingToSave;

  /// No description provided for @notiCounterOffer.
  ///
  /// In th, this message translates to:
  /// **'มีการต่อรอง'**
  String get notiCounterOffer;

  /// No description provided for @notiDealCancelled.
  ///
  /// In th, this message translates to:
  /// **'ดีลถูกยกเลิก'**
  String get notiDealCancelled;

  /// No description provided for @notiOfferPending.
  ///
  /// In th, this message translates to:
  /// **'ข้อเสนอรอตอบ'**
  String get notiOfferPending;

  /// No description provided for @notiOfferRejected.
  ///
  /// In th, this message translates to:
  /// **'ข้อเสนอถูกปฏิเสธ'**
  String get notiOfferRejected;

  /// No description provided for @notiReview.
  ///
  /// In th, this message translates to:
  /// **'ดู'**
  String get notiReview;

  /// No description provided for @notiReviewOffer.
  ///
  /// In th, this message translates to:
  /// **'ดูข้อเสนอ'**
  String get notiReviewOffer;

  /// No description provided for @notiSystemUpdate.
  ///
  /// In th, this message translates to:
  /// **'อัปเดตจากระบบ'**
  String get notiSystemUpdate;

  /// No description provided for @notiTradeAccepted.
  ///
  /// In th, this message translates to:
  /// **'ตกลงแลกแล้ว!'**
  String get notiTradeAccepted;

  /// No description provided for @notiView.
  ///
  /// In th, this message translates to:
  /// **'ดู'**
  String get notiView;

  /// No description provided for @notiViewDetails.
  ///
  /// In th, this message translates to:
  /// **'ดูรายละเอียด'**
  String get notiViewDetails;

  /// No description provided for @notifNotAsked.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้อนุญาต แตะเพื่อเปิด'**
  String get notifNotAsked;

  /// No description provided for @notifOffTap.
  ///
  /// In th, this message translates to:
  /// **'ปิดอยู่ แตะเพื่อไปเปิด'**
  String get notifOffTap;

  /// No description provided for @notifOn.
  ///
  /// In th, this message translates to:
  /// **'เปิดอยู่'**
  String get notifOn;

  /// No description provided for @notifications.
  ///
  /// In th, this message translates to:
  /// **'การแจ้งเตือน'**
  String get notifications;

  /// No description provided for @notifyChatsSubtitle.
  ///
  /// In th, this message translates to:
  /// **'เมื่อมีคนส่งข้อความหาคุณ'**
  String get notifyChatsSubtitle;

  /// No description provided for @notifyChatsTitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อความแชต'**
  String get notifyChatsTitle;

  /// No description provided for @notifyMatchesSubtitle.
  ///
  /// In th, this message translates to:
  /// **'เมื่อระบบเจอคนที่อยากแลกกับคุณ'**
  String get notifyMatchesSubtitle;

  /// No description provided for @notifyMatchesTitle.
  ///
  /// In th, this message translates to:
  /// **'เจอคู่แลก (Match)'**
  String get notifyMatchesTitle;

  /// No description provided for @notifyOffersSubtitle.
  ///
  /// In th, this message translates to:
  /// **'เมื่อมีคนยื่นข้อเสนอขอแลกของของคุณ'**
  String get notifyOffersSubtitle;

  /// No description provided for @notifyOffersTitle.
  ///
  /// In th, this message translates to:
  /// **'ข้อเสนอใหม่'**
  String get notifyOffersTitle;

  /// No description provided for @offerAcceptedDone.
  ///
  /// In th, this message translates to:
  /// **'ตกลงรับข้อเสนอเรียบร้อยแล้ว!'**
  String get offerAcceptedDone;

  /// No description provided for @offerCancelled.
  ///
  /// In th, this message translates to:
  /// **'ถูกยกเลิกแล้ว'**
  String get offerCancelled;

  /// No description provided for @offerDeclined.
  ///
  /// In th, this message translates to:
  /// **'ถูกปฏิเสธ'**
  String get offerDeclined;

  /// No description provided for @offerItemForItemNoCoins.
  ///
  /// In th, this message translates to:
  /// **'แลกของต่อของ (ไม่มีการเพิ่มคอยน์)'**
  String get offerItemForItemNoCoins;

  /// No description provided for @offerNotFound.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบข้อมูลข้อเสนอที่เกี่ยวข้อง'**
  String get offerNotFound;

  /// No description provided for @offerRejectedDone.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธข้อเสนอเรียบร้อยแล้ว'**
  String get offerRejectedDone;

  /// No description provided for @offerTheyAsk.
  ///
  /// In th, this message translates to:
  /// **'อีกฝ่ายขอรับเพิ่ม {amount} คอยน์'**
  String offerTheyAsk(int amount);

  /// No description provided for @offerTheyPay.
  ///
  /// In th, this message translates to:
  /// **'อีกฝ่ายเสนอจ่ายเพิ่ม {amount} คอยน์'**
  String offerTheyPay(int amount);

  /// No description provided for @offerWithdrawn.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกข้อเสนอเรียบร้อยแล้ว'**
  String get offerWithdrawn;

  /// No description provided for @offerYouAsk.
  ///
  /// In th, this message translates to:
  /// **'คุณขอรับเพิ่ม {amount} คอยน์'**
  String offerYouAsk(int amount);

  /// No description provided for @offerYouPay.
  ///
  /// In th, this message translates to:
  /// **'คุณเสนอจ่ายเพิ่ม {amount} คอยน์'**
  String offerYouPay(int amount);

  /// No description provided for @ok.
  ///
  /// In th, this message translates to:
  /// **'เข้าใจแล้ว'**
  String get ok;

  /// No description provided for @openSourceLicenses.
  ///
  /// In th, this message translates to:
  /// **'สัญญาอนุญาตโอเพนซอร์ส'**
  String get openSourceLicenses;

  /// No description provided for @openWebFailed.
  ///
  /// In th, this message translates to:
  /// **'เปิดหน้าเว็บไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get openWebFailed;

  /// No description provided for @optOther.
  ///
  /// In th, this message translates to:
  /// **'อื่นๆ'**
  String get optOther;

  /// No description provided for @orContinueWith.
  ///
  /// In th, this message translates to:
  /// **'หรือดำเนินการต่อด้วย'**
  String get orContinueWith;

  /// No description provided for @orContinueWithCaps.
  ///
  /// In th, this message translates to:
  /// **'หรือดำเนินการต่อด้วย'**
  String get orContinueWithCaps;

  /// No description provided for @otpConfirmFailed.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันรหัสไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'**
  String get otpConfirmFailed;

  /// No description provided for @otpDealDone.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันรหัสสำเร็จ ดีลจบสมบูรณ์'**
  String get otpDealDone;

  /// No description provided for @otpWaitOther.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันรหัสสำเร็จ รออีกฝ่ายยืนยัน'**
  String get otpWaitOther;

  /// No description provided for @ownItemMessage.
  ///
  /// In th, this message translates to:
  /// **'ยื่นข้อเสนอให้ของที่ตัวเองลงไว้ไม่ได้ ลองดูของชิ้นอื่นที่น่าสนใจได้เลย'**
  String get ownItemMessage;

  /// No description provided for @ownItemTitle.
  ///
  /// In th, this message translates to:
  /// **'นี่คือของของคุณ'**
  String get ownItemTitle;

  /// No description provided for @ownerItem.
  ///
  /// In th, this message translates to:
  /// **'ของเจ้าของโปรไฟล์'**
  String get ownerItem;

  /// No description provided for @partnerItem.
  ///
  /// In th, this message translates to:
  /// **'ของคู่เทรด'**
  String get partnerItem;

  /// No description provided for @partnerNotFound.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบคู่สัญญาในดีลนี้'**
  String get partnerNotFound;

  /// No description provided for @password.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่าน'**
  String get password;

  /// No description provided for @passwordLabel.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่าน'**
  String get passwordLabel;

  /// No description provided for @passwordResetSentTo.
  ///
  /// In th, this message translates to:
  /// **'ส่งลิงก์ตั้งรหัสผ่านใหม่ไปที่ {email} แล้ว'**
  String passwordResetSentTo(String email);

  /// No description provided for @passwordsDontMatch.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านและการยืนยันรหัสผ่านไม่ตรงกัน'**
  String get passwordsDontMatch;

  /// No description provided for @phoneLabel.
  ///
  /// In th, this message translates to:
  /// **'เบอร์โทรศัพท์'**
  String get phoneLabel;

  /// No description provided for @photoFromCamera.
  ///
  /// In th, this message translates to:
  /// **'ถ่ายจากกล้อง'**
  String get photoFromCamera;

  /// No description provided for @photoLimitHint.
  ///
  /// In th, this message translates to:
  /// **'อัปโหลดได้สูงสุด {max} รูป · กดค้างที่รูปเพื่อลากจัดเรียง · รูปแรกจะเป็นรูปหน้าปก'**
  String photoLimitHint(int max);

  /// No description provided for @photoPickFailed.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถเลือกรูปภาพได้'**
  String get photoPickFailed;

  /// No description provided for @photos.
  ///
  /// In th, this message translates to:
  /// **'รูปภาพ'**
  String get photos;

  /// No description provided for @pickFromGallery.
  ///
  /// In th, this message translates to:
  /// **'เลือกจากคลังภาพ'**
  String get pickFromGallery;

  /// No description provided for @pickYourItemFirst.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเลือกสิ่งของของคุณก่อนยื่นข้อเสนอ'**
  String get pickYourItemFirst;

  /// No description provided for @pickupLocation.
  ///
  /// In th, this message translates to:
  /// **'จุดรับของ'**
  String get pickupLocation;

  /// No description provided for @pickupMoved.
  ///
  /// In th, this message translates to:
  /// **'ย้ายจุดรับของเป็น {place} แล้ว กดบันทึกเพื่อยืนยัน'**
  String pickupMoved(String place);

  /// No description provided for @pickupNotSet.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้ระบุจุดรับของ'**
  String get pickupNotSet;

  /// No description provided for @pleaseLogIn.
  ///
  /// In th, this message translates to:
  /// **'กรุณาล็อกอิน'**
  String get pleaseLogIn;

  /// No description provided for @pleaseSignIn.
  ///
  /// In th, this message translates to:
  /// **'กรุณาล็อกอินก่อนทำรายการ'**
  String get pleaseSignIn;

  /// No description provided for @postFirstItem.
  ///
  /// In th, this message translates to:
  /// **'ลงของชิ้นแรก'**
  String get postFirstItem;

  /// No description provided for @postItem.
  ///
  /// In th, this message translates to:
  /// **'ลงของ'**
  String get postItem;

  /// No description provided for @postItemButton.
  ///
  /// In th, this message translates to:
  /// **'โพสต์สิ่งของ'**
  String get postItemButton;

  /// No description provided for @postMode.
  ///
  /// In th, this message translates to:
  /// **'รูปแบบ'**
  String get postMode;

  /// No description provided for @postModeGiveaway.
  ///
  /// In th, this message translates to:
  /// **'ให้ฟรี'**
  String get postModeGiveaway;

  /// No description provided for @postModeTrade.
  ///
  /// In th, this message translates to:
  /// **'แลกเปลี่ยน'**
  String get postModeTrade;

  /// No description provided for @postedDaysAgo.
  ///
  /// In th, this message translates to:
  /// **'โพสต์เมื่อ {days} วันที่แล้ว'**
  String postedDaysAgo(int days);

  /// No description provided for @postedRecently.
  ///
  /// In th, this message translates to:
  /// **'โพสต์เมื่อไม่นานมานี้'**
  String get postedRecently;

  /// No description provided for @postedSuccess.
  ///
  /// In th, this message translates to:
  /// **'โพสต์สิ่งของสำเร็จ!'**
  String get postedSuccess;

  /// No description provided for @postedToday.
  ///
  /// In th, this message translates to:
  /// **'โพสต์วันนี้'**
  String get postedToday;

  /// No description provided for @privacyPolicy.
  ///
  /// In th, this message translates to:
  /// **'นโยบายความเป็นส่วนตัว'**
  String get privacyPolicy;

  /// No description provided for @privacySafety.
  ///
  /// In th, this message translates to:
  /// **'ความเป็นส่วนตัวและความปลอดภัย'**
  String get privacySafety;

  /// No description provided for @privateChat.
  ///
  /// In th, this message translates to:
  /// **'ห้องแชตส่วนตัว'**
  String get privateChat;

  /// No description provided for @profile.
  ///
  /// In th, this message translates to:
  /// **'โปรไฟล์'**
  String get profile;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In th, this message translates to:
  /// **'อัปเดตรูปโปรไฟล์เรียบร้อย'**
  String get profilePhotoUpdated;

  /// No description provided for @profilePhotoUploadFailed.
  ///
  /// In th, this message translates to:
  /// **'อัปโหลดรูปโปรไฟล์ไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get profilePhotoUploadFailed;

  /// No description provided for @profileSaved.
  ///
  /// In th, this message translates to:
  /// **'บันทึกโปรไฟล์เรียบร้อย'**
  String get profileSaved;

  /// No description provided for @profileUpdateFailed.
  ///
  /// In th, this message translates to:
  /// **'บันทึกโปรไฟล์ไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get profileUpdateFailed;

  /// No description provided for @rateTradeMessage.
  ///
  /// In th, this message translates to:
  /// **'ความประทับใจต่อคู่แลกเปลี่ยนในดีลนี้'**
  String get rateTradeMessage;

  /// No description provided for @rateTradeTitle.
  ///
  /// In th, this message translates to:
  /// **'ให้คะแนนการแลกเปลี่ยน'**
  String get rateTradeTitle;

  /// No description provided for @reEstimate.
  ///
  /// In th, this message translates to:
  /// **'ประเมินใหม่'**
  String get reEstimate;

  /// No description provided for @readDoneAccept.
  ///
  /// In th, this message translates to:
  /// **'อ่านจบแล้ว กดยอมรับเพื่อสร้างบัญชี'**
  String get readDoneAccept;

  /// No description provided for @readDoneClose.
  ///
  /// In th, this message translates to:
  /// **'อ่านจบแล้ว กดปิดได้เลย'**
  String get readDoneClose;

  /// No description provided for @readTermsFirst.
  ///
  /// In th, this message translates to:
  /// **'กรุณากดเข้าไปอ่านข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัวให้จบก่อนกดยอมรับ'**
  String get readTermsFirst;

  /// No description provided for @reason.
  ///
  /// In th, this message translates to:
  /// **'เหตุผล'**
  String get reason;

  /// No description provided for @reasonWithText.
  ///
  /// In th, this message translates to:
  /// **'เหตุผล: {reason}'**
  String reasonWithText(String reason);

  /// No description provided for @reauthFailed.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันตัวตนไม่สำเร็จ ({code})'**
  String reauthFailed(String code);

  /// No description provided for @reauthTimeout.
  ///
  /// In th, this message translates to:
  /// **'การยืนยันตัวตนหมดเวลา กรุณาลองใหม่อีกครั้ง'**
  String get reauthTimeout;

  /// No description provided for @receiverNotFound.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบบัญชีผู้รับคอยน์'**
  String get receiverNotFound;

  /// No description provided for @reject.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธ'**
  String get reject;

  /// No description provided for @rejectOfferFailed.
  ///
  /// In th, this message translates to:
  /// **'ปฏิเสธข้อเสนอไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get rejectOfferFailed;

  /// No description provided for @repFake.
  ///
  /// In th, this message translates to:
  /// **'ของปลอม / ละเมิดลิขสิทธิ์'**
  String get repFake;

  /// No description provided for @repFakeAccount.
  ///
  /// In th, this message translates to:
  /// **'บัญชีปลอม / แอบอ้างเป็นคนอื่น'**
  String get repFakeAccount;

  /// No description provided for @repHarassment.
  ///
  /// In th, this message translates to:
  /// **'คุกคาม / ใช้คำหยาบ'**
  String get repHarassment;

  /// No description provided for @repIllegal.
  ///
  /// In th, this message translates to:
  /// **'ของผิดกฎหมายหรือต้องห้าม'**
  String get repIllegal;

  /// No description provided for @repInappropriate.
  ///
  /// In th, this message translates to:
  /// **'ส่งเนื้อหาไม่เหมาะสม'**
  String get repInappropriate;

  /// No description provided for @repMismatch.
  ///
  /// In th, this message translates to:
  /// **'รูปหรือรายละเอียดไม่ตรงกับของจริง'**
  String get repMismatch;

  /// No description provided for @repNoShow.
  ///
  /// In th, this message translates to:
  /// **'ไม่มาตามนัดหรือเบี้ยวดีล'**
  String get repNoShow;

  /// No description provided for @repOffApp.
  ///
  /// In th, this message translates to:
  /// **'ชวนโอนเงินหรือทำธุรกรรมนอกแอป'**
  String get repOffApp;

  /// No description provided for @repScamListing.
  ///
  /// In th, this message translates to:
  /// **'หลอกลวง / ชวนโอนเงินนอกแอป'**
  String get repScamListing;

  /// No description provided for @repScamUser.
  ///
  /// In th, this message translates to:
  /// **'โกง / หลอกลวง'**
  String get repScamUser;

  /// No description provided for @repSpam.
  ///
  /// In th, this message translates to:
  /// **'สแปม'**
  String get repSpam;

  /// No description provided for @repSpamListing.
  ///
  /// In th, this message translates to:
  /// **'สแปม / ลงซ้ำ'**
  String get repSpamListing;

  /// No description provided for @reportAlreadyBody.
  ///
  /// In th, this message translates to:
  /// **'ทีมงานกำลังตรวจสอบ จะแจ้งให้ทราบเมื่อตรวจสอบเสร็จ'**
  String get reportAlreadyBody;

  /// No description provided for @reportAlreadyTitle.
  ///
  /// In th, this message translates to:
  /// **'คุณรายงานไปแล้ว'**
  String get reportAlreadyTitle;

  /// No description provided for @reportAnonymous.
  ///
  /// In th, this message translates to:
  /// **'ผู้ถูกรายงานจะไม่รู้ว่าใครเป็นคนรายงาน'**
  String get reportAnonymous;

  /// No description provided for @reportChatTitle.
  ///
  /// In th, this message translates to:
  /// **'รายงานแชตนี้'**
  String get reportChatTitle;

  /// No description provided for @reportDetailHint.
  ///
  /// In th, this message translates to:
  /// **'รายละเอียดเพิ่มเติม (ไม่บังคับ)'**
  String get reportDetailHint;

  /// No description provided for @reportListingTitle.
  ///
  /// In th, this message translates to:
  /// **'รายงานประกาศนี้'**
  String get reportListingTitle;

  /// No description provided for @reportOwner.
  ///
  /// In th, this message translates to:
  /// **'รายงานผู้ลงประกาศ'**
  String get reportOwner;

  /// No description provided for @reportSendFailed.
  ///
  /// In th, this message translates to:
  /// **'ส่งรายงานไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get reportSendFailed;

  /// No description provided for @reportSentBody.
  ///
  /// In th, this message translates to:
  /// **'ขอบคุณที่ช่วยให้ Give & Take ปลอดภัยขึ้น ทีมงานจะตรวจสอบและแจ้งให้ทราบ'**
  String get reportSentBody;

  /// No description provided for @reportSentTitle.
  ///
  /// In th, this message translates to:
  /// **'ส่งรายงานแล้ว'**
  String get reportSentTitle;

  /// No description provided for @reportUserTitle.
  ///
  /// In th, this message translates to:
  /// **'รายงานผู้ใช้นี้'**
  String get reportUserTitle;

  /// No description provided for @reportWhat.
  ///
  /// In th, this message translates to:
  /// **'ต้องการรายงานอะไร'**
  String get reportWhat;

  /// No description provided for @requestFailed.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get requestFailed;

  /// No description provided for @requestItem.
  ///
  /// In th, this message translates to:
  /// **'ขอรับ'**
  String get requestItem;

  /// No description provided for @requestLimitNote.
  ///
  /// In th, this message translates to:
  /// **'ขอรับได้พร้อมกันสูงสุด 3 ชิ้น'**
  String get requestLimitNote;

  /// No description provided for @requestNotChosen.
  ///
  /// In th, this message translates to:
  /// **'ไม่ได้รับเลือก'**
  String get requestNotChosen;

  /// No description provided for @requestReason.
  ///
  /// In th, this message translates to:
  /// **'เหตุผล'**
  String get requestReason;

  /// No description provided for @requestReasonHint.
  ///
  /// In th, this message translates to:
  /// **'เช่น กำลังหาอยู่พอดี เอาไปใช้เรียน'**
  String get requestReasonHint;

  /// No description provided for @requestReasonTooShort.
  ///
  /// In th, this message translates to:
  /// **'เขียนเหตุผลอย่างน้อย 5 ตัวอักษร'**
  String get requestReasonTooShort;

  /// No description provided for @requestSentMessage.
  ///
  /// In th, this message translates to:
  /// **'คุณขอรับของชิ้นนี้แล้ว รอเจ้าของพิจารณาได้ในแชต'**
  String get requestSentMessage;

  /// No description provided for @requestSentTitle.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอแล้ว'**
  String get requestSentTitle;

  /// No description provided for @requestSheetSubtitle.
  ///
  /// In th, this message translates to:
  /// **'บอกเจ้าของหน่อยว่าอยากได้เพราะอะไร เจ้าของจะอ่านก่อนเลือกผู้รับ'**
  String get requestSheetSubtitle;

  /// No description provided for @requestSheetTitle.
  ///
  /// In th, this message translates to:
  /// **'ขอรับของชิ้นนี้'**
  String get requestSheetTitle;

  /// No description provided for @requested.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอแล้ว'**
  String get requested;

  /// No description provided for @rescanWait.
  ///
  /// In th, this message translates to:
  /// **'ระบบหาคู่ให้อัตโนมัติอยู่แล้ว ค้นหาซ้ำได้อีกครั้งในอีก {minutes} นาที'**
  String rescanWait(int minutes);

  /// No description provided for @resendVerifyEmail.
  ///
  /// In th, this message translates to:
  /// **'ส่งอีเมลยืนยันอีกครั้ง'**
  String get resendVerifyEmail;

  /// No description provided for @resetEmailFailed.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถส่งอีเมลรีเซ็ตรหัสผ่านได้'**
  String get resetEmailFailed;

  /// No description provided for @resetLinkSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งลิงก์รีเซ็ตรหัสผ่านไปที่ {email} แล้ว กรุณาตรวจสอบอีเมล'**
  String resetLinkSent(String email);

  /// No description provided for @resetPassword.
  ///
  /// In th, this message translates to:
  /// **'รีเซ็ตรหัสผ่าน'**
  String get resetPassword;

  /// No description provided for @resetPasswordMessage.
  ///
  /// In th, this message translates to:
  /// **'กรอกอีเมลที่ใช้สมัคร เราจะส่งลิงก์ตั้งรหัสผ่านใหม่ไปให้'**
  String get resetPasswordMessage;

  /// No description provided for @reviewHint.
  ///
  /// In th, this message translates to:
  /// **'เขียนรีวิวสั้นๆ (ไม่บังคับ)'**
  String get reviewHint;

  /// No description provided for @reviewSendFailed.
  ///
  /// In th, this message translates to:
  /// **'ส่งรีวิวไม่สำเร็จ กรุณาลองใหม่อีกครั้ง'**
  String get reviewSendFailed;

  /// No description provided for @reviewSent.
  ///
  /// In th, this message translates to:
  /// **'ส่งรีวิวสำเร็จ ขอบคุณสำหรับความคิดเห็นของคุณ'**
  String get reviewSent;

  /// No description provided for @reviewsAfterTrade.
  ///
  /// In th, this message translates to:
  /// **'รีวิวจะขึ้นหลังแลกของสำเร็จ'**
  String get reviewsAfterTrade;

  /// No description provided for @save.
  ///
  /// In th, this message translates to:
  /// **'บันทึก'**
  String get save;

  /// No description provided for @saveChanges.
  ///
  /// In th, this message translates to:
  /// **'บันทึกการแก้ไข'**
  String get saveChanges;

  /// No description provided for @saveDraft.
  ///
  /// In th, this message translates to:
  /// **'บันทึกแบบร่าง'**
  String get saveDraft;

  /// No description provided for @saveDraftChangesMessage.
  ///
  /// In th, this message translates to:
  /// **'ถ้าไม่บันทึก แบบร่างจะกลับไปเป็นเหมือนก่อนแก้'**
  String get saveDraftChangesMessage;

  /// No description provided for @saveDraftChangesTitle.
  ///
  /// In th, this message translates to:
  /// **'บันทึกการแก้ไขแบบร่างไหม?'**
  String get saveDraftChangesTitle;

  /// No description provided for @saveDraftShort.
  ///
  /// In th, this message translates to:
  /// **'บันทึกร่าง'**
  String get saveDraftShort;

  /// No description provided for @saveFailedRetry.
  ///
  /// In th, this message translates to:
  /// **'บันทึกไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get saveFailedRetry;

  /// No description provided for @savedSuccess.
  ///
  /// In th, this message translates to:
  /// **'บันทึกข้อมูลเรียบร้อย'**
  String get savedSuccess;

  /// No description provided for @scrollToEndToAccept.
  ///
  /// In th, this message translates to:
  /// **'เลื่อนอ่านให้จบก่อนกดยอมรับ'**
  String get scrollToEndToAccept;

  /// No description provided for @scrollToEndToClose.
  ///
  /// In th, this message translates to:
  /// **'เลื่อนอ่านให้จบก่อนปิด'**
  String get scrollToEndToClose;

  /// No description provided for @search.
  ///
  /// In th, this message translates to:
  /// **'ค้นหา'**
  String get search;

  /// No description provided for @searchConversations.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาแชต...'**
  String get searchConversations;

  /// No description provided for @searchFailedRetry.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get searchFailedRetry;

  /// No description provided for @searchFieldLabel.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาจากชื่อหรือรายละเอียด'**
  String get searchFieldLabel;

  /// No description provided for @searchHint.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาจากชื่อ หมวดหมู่ หรือรายละเอียดของสิ่งของ'**
  String get searchHint;

  /// No description provided for @searchItems.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาสิ่งของ...'**
  String get searchItems;

  /// No description provided for @searchMyItems.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาในประกาศของฉัน'**
  String get searchMyItems;

  /// No description provided for @searching.
  ///
  /// In th, this message translates to:
  /// **'กำลังหา…'**
  String get searching;

  /// No description provided for @seeAll.
  ///
  /// In th, this message translates to:
  /// **'ดูทั้งหมด'**
  String get seeAll;

  /// No description provided for @sendCounterOffer.
  ///
  /// In th, this message translates to:
  /// **'ส่งข้อเสนอต่อรอง'**
  String get sendCounterOffer;

  /// No description provided for @sendEmailFailed.
  ///
  /// In th, this message translates to:
  /// **'ส่งอีเมลไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get sendEmailFailed;

  /// No description provided for @sendMessageFailed.
  ///
  /// In th, this message translates to:
  /// **'ส่งข้อความไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get sendMessageFailed;

  /// No description provided for @sendReport.
  ///
  /// In th, this message translates to:
  /// **'ส่งรายงาน'**
  String get sendReport;

  /// No description provided for @sendRequest.
  ///
  /// In th, this message translates to:
  /// **'ส่งคำขอ'**
  String get sendRequest;

  /// No description provided for @sendResetLink.
  ///
  /// In th, this message translates to:
  /// **'ส่งลิงก์รีเซ็ต'**
  String get sendResetLink;

  /// No description provided for @sending.
  ///
  /// In th, this message translates to:
  /// **'กำลังส่ง...'**
  String get sending;

  /// No description provided for @sendingOffer.
  ///
  /// In th, this message translates to:
  /// **'กำลังส่งข้อเสนอ...'**
  String get sendingOffer;

  /// No description provided for @serverUnreachable.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถเชื่อมต่อเซิร์ฟเวอร์ได้ กรุณาลองใหม่อีกครั้ง'**
  String get serverUnreachable;

  /// No description provided for @settings.
  ///
  /// In th, this message translates to:
  /// **'ตั้งค่า'**
  String get settings;

  /// No description provided for @signInWithFailed.
  ///
  /// In th, this message translates to:
  /// **'เข้าสู่ระบบด้วย {provider} ไม่สำเร็จ ({code})'**
  String signInWithFailed(String provider, String code);

  /// No description provided for @signUp.
  ///
  /// In th, this message translates to:
  /// **'สมัครสมาชิก'**
  String get signUp;

  /// No description provided for @signUpFailed.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาดในการสมัครสมาชิก'**
  String get signUpFailed;

  /// No description provided for @signUpWithApple.
  ///
  /// In th, this message translates to:
  /// **'สมัครด้วย Apple'**
  String get signUpWithApple;

  /// No description provided for @signUpWithGoogle.
  ///
  /// In th, this message translates to:
  /// **'สมัครด้วย Google'**
  String get signUpWithGoogle;

  /// No description provided for @skipAll.
  ///
  /// In th, this message translates to:
  /// **'ข้ามทั้งหมด'**
  String get skipAll;

  /// No description provided for @skipForNow.
  ///
  /// In th, this message translates to:
  /// **'ข้ามไปก่อน'**
  String get skipForNow;

  /// No description provided for @skipGuide.
  ///
  /// In th, this message translates to:
  /// **'ข้ามคู่มือ'**
  String get skipGuide;

  /// No description provided for @somethingWrong.
  ///
  /// In th, this message translates to:
  /// **'เกิดข้อผิดพลาด'**
  String get somethingWrong;

  /// No description provided for @sortBy.
  ///
  /// In th, this message translates to:
  /// **'จัดเรียงตาม'**
  String get sortBy;

  /// No description provided for @sortNearest.
  ///
  /// In th, this message translates to:
  /// **'ใกล้ฉันที่สุด'**
  String get sortNearest;

  /// No description provided for @sortNewest.
  ///
  /// In th, this message translates to:
  /// **'โพสต์ล่าสุด'**
  String get sortNewest;

  /// No description provided for @sortValueAsc.
  ///
  /// In th, this message translates to:
  /// **'ราคาประเมิน: น้อยไปมาก'**
  String get sortValueAsc;

  /// No description provided for @sortValueDesc.
  ///
  /// In th, this message translates to:
  /// **'ราคาประเมิน: มากไปน้อย'**
  String get sortValueDesc;

  /// No description provided for @startConversation.
  ///
  /// In th, this message translates to:
  /// **'เริ่มการสนทนาได้เลย'**
  String get startConversation;

  /// No description provided for @startTour.
  ///
  /// In th, this message translates to:
  /// **'เริ่มทัวร์แนะนำ'**
  String get startTour;

  /// No description provided for @statusActive.
  ///
  /// In th, this message translates to:
  /// **'กำลังประกาศ'**
  String get statusActive;

  /// No description provided for @statusBanned.
  ///
  /// In th, this message translates to:
  /// **'ถูกระงับ'**
  String get statusBanned;

  /// No description provided for @statusDraft.
  ///
  /// In th, this message translates to:
  /// **'แบบร่าง'**
  String get statusDraft;

  /// No description provided for @statusInProgress.
  ///
  /// In th, this message translates to:
  /// **'กำลังแลก'**
  String get statusInProgress;

  /// No description provided for @studentDialogMessage.
  ///
  /// In th, this message translates to:
  /// **'บอกคณะและชั้นปีของคุณ เพื่อปลดล็อกตลาดนักศึกษา'**
  String get studentDialogMessage;

  /// No description provided for @studentDialogTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันสถานะนักศึกษา'**
  String get studentDialogTitle;

  /// No description provided for @studentItems.
  ///
  /// In th, this message translates to:
  /// **'สินค้าจากนักศึกษา'**
  String get studentItems;

  /// No description provided for @studentStatus.
  ///
  /// In th, this message translates to:
  /// **'สถานะนักศึกษา'**
  String get studentStatus;

  /// No description provided for @studentVerified.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันตัวตนนักศึกษาแล้ว'**
  String get studentVerified;

  /// No description provided for @submitRating.
  ///
  /// In th, this message translates to:
  /// **'ส่งคะแนน'**
  String get submitRating;

  /// No description provided for @successfulTrades.
  ///
  /// In th, this message translates to:
  /// **'แลกสำเร็จ {n} ครั้ง'**
  String successfulTrades(int n);

  /// No description provided for @supportSubject.
  ///
  /// In th, this message translates to:
  /// **'Give & Take: สอบถาม/แจ้งปัญหา'**
  String get supportSubject;

  /// No description provided for @suspendedExplain.
  ///
  /// In th, this message translates to:
  /// **'ระหว่างนี้คุณจะลงของ ยื่นข้อเสนอ หรือส่งข้อความไม่ได้ ประกาศของคุณถูกซ่อนไว้และจะกลับมาเมื่อพ้นการระงับ\nหากคิดว่าเป็นความผิดพลาด กรุณาติดต่อผู้ดูแลระบบ'**
  String get suspendedExplain;

  /// No description provided for @suspendedPermanent.
  ///
  /// In th, this message translates to:
  /// **'ระงับถาวร'**
  String get suspendedPermanent;

  /// No description provided for @suspendedUntil.
  ///
  /// In th, this message translates to:
  /// **'ใช้งานได้อีกครั้งหลัง {date}'**
  String suspendedUntil(String date);

  /// No description provided for @switchModeBlocked.
  ///
  /// In th, this message translates to:
  /// **'ยังมีข้อเสนอหรือคำขอรับค้างอยู่ ปฏิเสธหรือจัดการให้หมดก่อน จึงจะเปลี่ยนรูปแบบได้'**
  String get switchModeBlocked;

  /// No description provided for @sysAccountDeleted.
  ///
  /// In th, this message translates to:
  /// **'อีกฝ่ายลบบัญชีแล้ว ข้อเสนอนี้ถูกยกเลิก'**
  String get sysAccountDeleted;

  /// No description provided for @sysCounterAsk.
  ///
  /// In th, this message translates to:
  /// **'{name} เสนอต่อรอง: ขอรับเพิ่ม {amount} คอยน์'**
  String sysCounterAsk(String name, String amount);

  /// No description provided for @sysCounterPay.
  ///
  /// In th, this message translates to:
  /// **'{name} เสนอต่อรอง: ยินดีจ่ายเพิ่ม {amount} คอยน์'**
  String sysCounterPay(String name, String amount);

  /// No description provided for @sysGiveawayChosen.
  ///
  /// In th, this message translates to:
  /// **'{name} ตกลงให้ของชิ้นนี้แล้ว นัดส่งของกันได้เลย'**
  String sysGiveawayChosen(String name);

  /// No description provided for @sysGiveawayTaken.
  ///
  /// In th, this message translates to:
  /// **'เจ้าของเลือกผู้รับคนอื่นแล้ว ขอบคุณที่สนใจนะ'**
  String get sysGiveawayTaken;

  /// No description provided for @sysItemDeleted.
  ///
  /// In th, this message translates to:
  /// **'สิ่งของในข้อเสนอนี้ถูกลบออกจากระบบแล้ว'**
  String get sysItemDeleted;

  /// No description provided for @sysNewOffer.
  ///
  /// In th, this message translates to:
  /// **'ยื่นข้อเสนอแลกเปลี่ยนสิ่งของใหม่'**
  String get sysNewOffer;

  /// No description provided for @sysNewRequest.
  ///
  /// In th, this message translates to:
  /// **'ขอรับของฟรี'**
  String get sysNewRequest;

  /// No description provided for @sysOfferAccepted.
  ///
  /// In th, this message translates to:
  /// **'{name} ได้ตกลงรับข้อเสนอแลกเปลี่ยนแล้ว'**
  String sysOfferAccepted(String name);

  /// No description provided for @sysOfferCancelled.
  ///
  /// In th, this message translates to:
  /// **'{name} ได้ยกเลิกข้อเสนอนี้แล้ว'**
  String sysOfferCancelled(String name);

  /// No description provided for @sysOfferDeclined.
  ///
  /// In th, this message translates to:
  /// **'{name} ได้ปฏิเสธข้อเสนอนี้แล้ว'**
  String sysOfferDeclined(String name);

  /// No description provided for @sysTradeCancelled.
  ///
  /// In th, this message translates to:
  /// **'{name} ได้ยกเลิกการแลกเปลี่ยน ระบบคืนสิ่งของและคอยน์เรียบร้อยแล้ว'**
  String sysTradeCancelled(String name);

  /// No description provided for @tabActive.
  ///
  /// In th, this message translates to:
  /// **'กำลังประกาศ'**
  String get tabActive;

  /// No description provided for @tabReviews.
  ///
  /// In th, this message translates to:
  /// **'รีวิว'**
  String get tabReviews;

  /// No description provided for @tabTraded.
  ///
  /// In th, this message translates to:
  /// **'แลกแล้ว'**
  String get tabTraded;

  /// No description provided for @tagline.
  ///
  /// In th, this message translates to:
  /// **'แลกเปลี่ยนสิ่งที่คุณมี กับสิ่งที่คุณต้องการ'**
  String get tagline;

  /// No description provided for @takePhoto.
  ///
  /// In th, this message translates to:
  /// **'ถ่ายรูป'**
  String get takePhoto;

  /// No description provided for @tapToAddPhoto.
  ///
  /// In th, this message translates to:
  /// **'แตะเพื่ออัปโหลดหรือถ่ายรูป'**
  String get tapToAddPhoto;

  /// No description provided for @tapToSendVerifyEmail.
  ///
  /// In th, this message translates to:
  /// **'คลิกที่นี่เพื่อส่งอีเมลยืนยันตัวตน'**
  String get tapToSendVerifyEmail;

  /// No description provided for @tapToUseLocation.
  ///
  /// In th, this message translates to:
  /// **'แตะเพื่อใช้ตำแหน่งของคุณ'**
  String get tapToUseLocation;

  /// No description provided for @tellUsWhatYouWant.
  ///
  /// In th, this message translates to:
  /// **'บอกเราว่าอยากได้อะไร'**
  String get tellUsWhatYouWant;

  /// No description provided for @termsBeforeAccount.
  ///
  /// In th, this message translates to:
  /// **'ข้อตกลงก่อนสร้างบัญชี'**
  String get termsBeforeAccount;

  /// No description provided for @termsOfService.
  ///
  /// In th, this message translates to:
  /// **'ข้อตกลงการใช้งาน'**
  String get termsOfService;

  /// No description provided for @termsOfUse.
  ///
  /// In th, this message translates to:
  /// **'ข้อกำหนดการใช้งาน'**
  String get termsOfUse;

  /// No description provided for @theirs.
  ///
  /// In th, this message translates to:
  /// **'ของเขา'**
  String get theirs;

  /// No description provided for @tip1Body.
  ///
  /// In th, this message translates to:
  /// **'เลือกที่ที่มีคนพลุกพล่าน เช่น หน้าคณะ โรงอาหาร หรือร้านกาแฟ และนัดตอนกลางวัน'**
  String get tip1Body;

  /// No description provided for @tip1Title.
  ///
  /// In th, this message translates to:
  /// **'นัดเจอในที่สาธารณะ'**
  String get tip1Title;

  /// No description provided for @tip2Body.
  ///
  /// In th, this message translates to:
  /// **'ดูสภาพและลองใช้งานให้ครบก่อนบอกรหัสยืนยันการรับของ'**
  String get tip2Body;

  /// No description provided for @tip2Title.
  ///
  /// In th, this message translates to:
  /// **'ตรวจของก่อนยืนยัน'**
  String get tip2Title;

  /// No description provided for @tip3Body.
  ///
  /// In th, this message translates to:
  /// **'บอกรหัสให้อีกฝ่ายเมื่อได้รับของถูกต้องแล้วเท่านั้น คอยน์จะโอนเมื่อยืนยันรหัส'**
  String get tip3Body;

  /// No description provided for @tip3Title.
  ///
  /// In th, this message translates to:
  /// **'รหัส 6 หลักคือการยืนยันว่าได้ของแล้ว'**
  String get tip3Title;

  /// No description provided for @tip4Body.
  ///
  /// In th, this message translates to:
  /// **'ข้อความในแชตใช้เป็นหลักฐานได้ ถ้ามีปัญหาทีมงานจะตรวจสอบจากแชต'**
  String get tip4Body;

  /// No description provided for @tip4Title.
  ///
  /// In th, this message translates to:
  /// **'คุยกันในแชตของแอป'**
  String get tip4Title;

  /// No description provided for @tip5Body.
  ///
  /// In th, this message translates to:
  /// **'กดเมนูในหน้าประกาศหรือในแชตเพื่อรายงาน ผู้ถูกรายงานจะไม่รู้ว่าใครรายงาน'**
  String get tip5Body;

  /// No description provided for @tip5Title.
  ///
  /// In th, this message translates to:
  /// **'เจออะไรแปลกๆ ให้รายงาน'**
  String get tip5Title;

  /// No description provided for @tipHandoverBody.
  ///
  /// In th, this message translates to:
  /// **'คอยน์ส่วนต่าง (ถ้ามี) ถูกพักไว้ที่กองกลางแล้ว ตอนเจอกัน ตรวจของให้เรียบร้อย บอกรหัสของคุณให้อีกฝ่าย แล้วกรอกรหัสของอีกฝ่าย ยืนยันครบทั้งสองฝั่งดีลจึงจะจบ ถ้ายกเลิกก่อนนั้น คอยน์จะคืนเต็มจำนวน'**
  String get tipHandoverBody;

  /// No description provided for @tipHandoverTitle.
  ///
  /// In th, this message translates to:
  /// **'ตกลงกันแล้ว ต่อไปคือนัดเจอ'**
  String get tipHandoverTitle;

  /// No description provided for @tipOfferCoinsBody.
  ///
  /// In th, this message translates to:
  /// **'ถ้าของของคุณมีมูลค่าน้อยกว่า เลือก \"แถมคอยน์\" เพื่อจ่ายส่วนต่าง ถ้ามากกว่า เลือก \"ขอคอยน์เพิ่ม\" ถ้าพอๆ กัน เลือก \"แลกของเท่านั้น\"'**
  String get tipOfferCoinsBody;

  /// No description provided for @tipOfferCoinsTitle.
  ///
  /// In th, this message translates to:
  /// **'เลือกแบบไหนดี'**
  String get tipOfferCoinsTitle;

  /// No description provided for @tooManyAttempts.
  ///
  /// In th, this message translates to:
  /// **'ลองหลายครั้งเกินไป กรุณารอสักครู่แล้วลองใหม่'**
  String get tooManyAttempts;

  /// No description provided for @tooManyLogins.
  ///
  /// In th, this message translates to:
  /// **'พยายามเข้าสู่ระบบบ่อยเกินไป กรุณาลองใหม่ภายหลัง'**
  String get tooManyLogins;

  /// No description provided for @tourChatsFiltersBody.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่อ่าน: มีข้อความใหม่\nกำลังแลก: ดีลที่ยังคุยอยู่\nสำเร็จแล้ว: ดีลที่จบแล้ว'**
  String get tourChatsFiltersBody;

  /// No description provided for @tourChatsFiltersTitle.
  ///
  /// In th, this message translates to:
  /// **'แยกห้องแชต'**
  String get tourChatsFiltersTitle;

  /// No description provided for @tourChatsRoomBody.
  ///
  /// In th, this message translates to:
  /// **'กดเพื่อเข้าไปคุย ในห้องมีการ์ดข้อเสนอ\nให้ตอบรับ ต่อรอง หรือปฏิเสธ\nปัดไปทางซ้ายเพื่อลบห้อง'**
  String get tourChatsRoomBody;

  /// No description provided for @tourChatsRoomTitle.
  ///
  /// In th, this message translates to:
  /// **'ห้องแชตของดีล'**
  String get tourChatsRoomTitle;

  /// No description provided for @tourDone.
  ///
  /// In th, this message translates to:
  /// **'เสร็จแล้ว'**
  String get tourDone;

  /// No description provided for @tourHomeCategoriesBody.
  ///
  /// In th, this message translates to:
  /// **'กดเพื่อกรองตามหมวด เลือกได้หลายหมวด\n\"รายการโปรด\" คือของที่คุณกดหัวใจไว้\nกด \"ดูทั้งหมด\" เพื่อดูทุกหมวด'**
  String get tourHomeCategoriesBody;

  /// No description provided for @tourHomeCategoriesTitle.
  ///
  /// In th, this message translates to:
  /// **'หมวดหมู่'**
  String get tourHomeCategoriesTitle;

  /// No description provided for @tourHomeItemBody.
  ///
  /// In th, this message translates to:
  /// **'ตัวเลขบนรูปคือมูลค่า (คอยน์) และระยะทาง\nกดการ์ดเพื่อดูรายละเอียดและยื่นข้อเสนอ\nกดหัวใจเพื่อเก็บไว้ดูทีหลัง'**
  String get tourHomeItemBody;

  /// No description provided for @tourHomeItemTitle.
  ///
  /// In th, this message translates to:
  /// **'ประกาศ'**
  String get tourHomeItemTitle;

  /// No description provided for @tourHomeSearchBody.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์ชื่อของที่อยากได้ เพื่อค้นหาจากทุกประกาศ'**
  String get tourHomeSearchBody;

  /// No description provided for @tourHomeSearchTitle.
  ///
  /// In th, this message translates to:
  /// **'ค้นหาสิ่งของ'**
  String get tourHomeSearchTitle;

  /// No description provided for @tourHomeSortBody.
  ///
  /// In th, this message translates to:
  /// **'เรียงตามโพสต์ล่าสุด หรือใกล้ฉันที่สุด\nหรือราคาประเมิน น้อยไปมาก / มากไปน้อย'**
  String get tourHomeSortBody;

  /// No description provided for @tourHomeSortTitle.
  ///
  /// In th, this message translates to:
  /// **'จัดเรียง'**
  String get tourHomeSortTitle;

  /// No description provided for @tourItemMoreBody.
  ///
  /// In th, this message translates to:
  /// **'ประกาศหรือผู้ใช้ดูไม่ปลอดภัย?\nรายงานได้ที่นี่ เราจะไม่บอกว่าใครรายงาน'**
  String get tourItemMoreBody;

  /// No description provided for @tourItemMoreTitle.
  ///
  /// In th, this message translates to:
  /// **'แจ้งปัญหา'**
  String get tourItemMoreTitle;

  /// No description provided for @tourItemOfferBody.
  ///
  /// In th, this message translates to:
  /// **'เลือกของของคุณไปแลก\nปรับส่วนต่างด้วยคอยน์ได้\nแล้วระบบจะเปิดห้องแชตกับเจ้าของให้'**
  String get tourItemOfferBody;

  /// No description provided for @tourItemOfferTitle.
  ///
  /// In th, this message translates to:
  /// **'ยื่นข้อเสนอ'**
  String get tourItemOfferTitle;

  /// No description provided for @tourItemValueBody.
  ///
  /// In th, this message translates to:
  /// **'มูลค่าเป็นคอยน์ ลองเทียบกับของของคุณ\nเพื่อดูว่าต้องแถมหรือขอคอยน์เพิ่มไหม'**
  String get tourItemValueBody;

  /// No description provided for @tourItemValueTitle.
  ///
  /// In th, this message translates to:
  /// **'มูลค่าของชิ้นนี้'**
  String get tourItemValueTitle;

  /// No description provided for @tourListingsFiltersBody.
  ///
  /// In th, this message translates to:
  /// **'กำลังประกาศ: คนอื่นเห็นและยื่นข้อเสนอได้\nกำลังแลก: ตกลงดีลแล้ว รอส่งมอบ\nแบบร่าง: บันทึกไว้ ยังไม่ได้โพสต์'**
  String get tourListingsFiltersBody;

  /// No description provided for @tourListingsFiltersTitle.
  ///
  /// In th, this message translates to:
  /// **'แยกตามสถานะ'**
  String get tourListingsFiltersTitle;

  /// No description provided for @tourListingsItemBody.
  ///
  /// In th, this message translates to:
  /// **'กดที่การ์ดเพื่อแก้ไขรูป รายละเอียด\nมูลค่า หรือลบประกาศ'**
  String get tourListingsItemBody;

  /// No description provided for @tourListingsItemTitle.
  ///
  /// In th, this message translates to:
  /// **'แก้ไขประกาศ'**
  String get tourListingsItemTitle;

  /// No description provided for @tourNavAddBody.
  ///
  /// In th, this message translates to:
  /// **'กด + เพื่อลงของที่อยากแลก\nถ่ายรูปแล้วให้ AI ช่วยกรอกได้เลย'**
  String get tourNavAddBody;

  /// No description provided for @tourNavAddTitle.
  ///
  /// In th, this message translates to:
  /// **'ลงของ'**
  String get tourNavAddTitle;

  /// No description provided for @tourPostAiBody.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มรูปแล้วกดที่นี่\nAI จะกรอกชื่อ รายละเอียด หมวดหมู่ สภาพ\nและประเมินมูลค่าให้ แก้ต่อเองได้ทุกช่อง'**
  String get tourPostAiBody;

  /// No description provided for @tourPostAiTitle.
  ///
  /// In th, this message translates to:
  /// **'ให้ AI ช่วยกรอก'**
  String get tourPostAiTitle;

  /// No description provided for @tourPostPhotosBody.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มได้สูงสุด 6 รูป จากกล้องหรืออัลบั้ม\nกดค้างแล้วลากเพื่อสลับลำดับ\nรูปแรกคือรูปหน้าปก'**
  String get tourPostPhotosBody;

  /// No description provided for @tourPostPhotosTitle.
  ///
  /// In th, this message translates to:
  /// **'รูปสิ่งของ'**
  String get tourPostPhotosTitle;

  /// No description provided for @tourPostValueBody.
  ///
  /// In th, this message translates to:
  /// **'ประมาณ 1 คอยน์ต่อ 1 บาทของราคามือสอง\nใช้เทียบว่าการแลกยุติธรรมไหม'**
  String get tourPostValueBody;

  /// No description provided for @tourPostValueTitle.
  ///
  /// In th, this message translates to:
  /// **'มูลค่า (คอยน์)'**
  String get tourPostValueTitle;

  /// No description provided for @tourProfileCoinsBody.
  ///
  /// In th, this message translates to:
  /// **'ใช้จ่ายส่วนต่างตอนแลก\nกดเพื่อดูประวัติคอยน์เข้า-ออก'**
  String get tourProfileCoinsBody;

  /// No description provided for @tourProfileCoinsTitle.
  ///
  /// In th, this message translates to:
  /// **'คอยน์ของคุณ'**
  String get tourProfileCoinsTitle;

  /// No description provided for @tourProfileRatingBody.
  ///
  /// In th, this message translates to:
  /// **'หลังแลกเสร็จ ทั้งสองฝ่ายรีวิวกันได้\nคะแนนดีทำให้คนอยากแลกกับคุณ'**
  String get tourProfileRatingBody;

  /// No description provided for @tourProfileRatingTitle.
  ///
  /// In th, this message translates to:
  /// **'คะแนนรีวิว'**
  String get tourProfileRatingTitle;

  /// No description provided for @tourProfileSettingsBody.
  ///
  /// In th, this message translates to:
  /// **'แก้โปรไฟล์ เปลี่ยนภาษา ตั้งการแจ้งเตือน\nดูคู่มือนี้อีกครั้ง และติดต่อทีมงาน'**
  String get tourProfileSettingsBody;

  /// No description provided for @tourProfileSettingsTitle.
  ///
  /// In th, this message translates to:
  /// **'ตั้งค่า'**
  String get tourProfileSettingsTitle;

  /// No description provided for @trade.
  ///
  /// In th, this message translates to:
  /// **'การแลกเปลี่ยน'**
  String get trade;

  /// No description provided for @tradeByWishes.
  ///
  /// In th, this message translates to:
  /// **'แลกตามความต้องการ'**
  String get tradeByWishes;

  /// No description provided for @tradeCancelledDone.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกการแลกเปลี่ยนสำเร็จ'**
  String get tradeCancelledDone;

  /// No description provided for @tradeCompleted.
  ///
  /// In th, this message translates to:
  /// **'แลกเปลี่ยนสำเร็จสมบูรณ์'**
  String get tradeCompleted;

  /// No description provided for @tradeItemFallback.
  ///
  /// In th, this message translates to:
  /// **'สิ่งของแลกเปลี่ยน'**
  String get tradeItemFallback;

  /// No description provided for @tradeLoadFailed.
  ///
  /// In th, this message translates to:
  /// **'ไม่สามารถโหลดข้อมูลการแลกเปลี่ยนได้'**
  String get tradeLoadFailed;

  /// No description provided for @tradeOffer.
  ///
  /// In th, this message translates to:
  /// **'ข้อเสนอแลกเปลี่ยน'**
  String get tradeOffer;

  /// No description provided for @tradeOnly.
  ///
  /// In th, this message translates to:
  /// **'แลกของอย่างเดียว'**
  String get tradeOnly;

  /// No description provided for @tradeSafely.
  ///
  /// In th, this message translates to:
  /// **'แลกเปลี่ยนอย่างปลอดภัย'**
  String get tradeSafely;

  /// No description provided for @tradeSafelySubtitle.
  ///
  /// In th, this message translates to:
  /// **'คำแนะนำและคำถามที่พบบ่อย'**
  String get tradeSafelySubtitle;

  /// No description provided for @tradedDone.
  ///
  /// In th, this message translates to:
  /// **'แลกไปแล้ว'**
  String get tradedDone;

  /// No description provided for @tradedWith.
  ///
  /// In th, this message translates to:
  /// **'แลกกับ {name}'**
  String tradedWith(String name);

  /// No description provided for @tradesCount.
  ///
  /// In th, this message translates to:
  /// **'แลก {n} ครั้ง'**
  String tradesCount(int n);

  /// No description provided for @trading.
  ///
  /// In th, this message translates to:
  /// **'กำลังแลกเปลี่ยน'**
  String get trading;

  /// No description provided for @tryAgain.
  ///
  /// In th, this message translates to:
  /// **'ลองอีกครั้ง'**
  String get tryAgain;

  /// No description provided for @typeMessage.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์ข้อความ...'**
  String get typeMessage;

  /// No description provided for @typeToConfirm.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์ \"{word}\" เพื่อยืนยัน'**
  String typeToConfirm(String word);

  /// No description provided for @unnamed.
  ///
  /// In th, this message translates to:
  /// **'ไม่ระบุชื่อ'**
  String get unnamed;

  /// No description provided for @untitledDraft.
  ///
  /// In th, this message translates to:
  /// **'ยังไม่ได้ตั้งชื่อ'**
  String get untitledDraft;

  /// No description provided for @untitledItem.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีชื่อสิ่งของ'**
  String get untitledItem;

  /// No description provided for @untitledListing.
  ///
  /// In th, this message translates to:
  /// **'ไม่มีชื่อสินค้า'**
  String get untitledListing;

  /// No description provided for @update.
  ///
  /// In th, this message translates to:
  /// **'อัปเดต'**
  String get update;

  /// No description provided for @useLocation.
  ///
  /// In th, this message translates to:
  /// **'ใช้ตำแหน่ง'**
  String get useLocation;

  /// No description provided for @userNoBio.
  ///
  /// In th, this message translates to:
  /// **'ผู้ใช้นี้ยังไม่ได้เพิ่มไบโอ'**
  String get userNoBio;

  /// No description provided for @userNoItems.
  ///
  /// In th, this message translates to:
  /// **'ผู้ใช้นี้ยังไม่มีสิ่งของ'**
  String get userNoItems;

  /// No description provided for @userNotFound.
  ///
  /// In th, this message translates to:
  /// **'ไม่พบข้อมูลผู้ใช้'**
  String get userNotFound;

  /// No description provided for @valueMustBeNumber.
  ///
  /// In th, this message translates to:
  /// **'กรุณากรอกราคาประเมินเป็นตัวเลข'**
  String get valueMustBeNumber;

  /// No description provided for @verified.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันแล้ว'**
  String get verified;

  /// No description provided for @verifyEmailResent.
  ///
  /// In th, this message translates to:
  /// **'ส่งอีเมลยืนยันใหม่อีกครั้งแล้ว'**
  String get verifyEmailResent;

  /// No description provided for @verifyEmailSentCheckInbox.
  ///
  /// In th, this message translates to:
  /// **'ส่งอีเมลยืนยันแล้ว กรุณาตรวจสอบกล่องจดหมาย'**
  String get verifyEmailSentCheckInbox;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In th, this message translates to:
  /// **'ยืนยันอีเมลของคุณ'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailToOffer.
  ///
  /// In th, this message translates to:
  /// **'คุณต้องยืนยันอีเมลก่อนจึงจะสามารถยื่นข้อเสนอได้ กรุณาตรวจสอบกล่องจดหมายของคุณ'**
  String get verifyEmailToOffer;

  /// No description provided for @verifyEmailToPost.
  ///
  /// In th, this message translates to:
  /// **'คุณต้องยืนยันอีเมลก่อนจึงจะสามารถลงประกาศสิ่งของได้ กรุณาตรวจสอบกล่องจดหมายของคุณ'**
  String get verifyEmailToPost;

  /// No description provided for @verifyLinkSentTo.
  ///
  /// In th, this message translates to:
  /// **'ส่งลิงก์ไปยัง {email} แล้ว กรุณาเช็กอีเมลของคุณ'**
  String verifyLinkSentTo(String email);

  /// No description provided for @viewAndOffer.
  ///
  /// In th, this message translates to:
  /// **'{name} · ดูของและยื่นข้อเสนอ'**
  String viewAndOffer(String name);

  /// No description provided for @viewMatches.
  ///
  /// In th, this message translates to:
  /// **'ดูแมตช์'**
  String get viewMatches;

  /// No description provided for @violatedTerms.
  ///
  /// In th, this message translates to:
  /// **'ละเมิดข้อกำหนดการใช้งาน'**
  String get violatedTerms;

  /// No description provided for @waitingForOther.
  ///
  /// In th, this message translates to:
  /// **'รออีกฝ่ายพิจารณาข้อเสนอ...'**
  String get waitingForOther;

  /// No description provided for @waitingOwnerDecision.
  ///
  /// In th, this message translates to:
  /// **'รอเจ้าของพิจารณา...'**
  String get waitingOwnerDecision;

  /// No description provided for @walletEntryDefault.
  ///
  /// In th, this message translates to:
  /// **'ทำรายการ'**
  String get walletEntryDefault;

  /// No description provided for @walletEscrowHold.
  ///
  /// In th, this message translates to:
  /// **'หักคอยน์เข้ากองกลางสำหรับข้อเสนอแลกเปลี่ยน'**
  String get walletEscrowHold;

  /// No description provided for @walletEscrowReceived.
  ///
  /// In th, this message translates to:
  /// **'ได้รับคอยน์จากกองกลาง (แลกเปลี่ยนสำเร็จ)'**
  String get walletEscrowReceived;

  /// No description provided for @walletEscrowRefund.
  ///
  /// In th, this message translates to:
  /// **'คืนคอยน์จากกองกลาง (ยกเลิกการแลกเปลี่ยน)'**
  String get walletEscrowRefund;

  /// No description provided for @wantLimit.
  ///
  /// In th, this message translates to:
  /// **'เพิ่มได้สูงสุด {max} รายการ ลบอันเก่าก่อนนะ'**
  String wantLimit(int max);

  /// No description provided for @wantTooLong.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์ได้ไม่เกิน 120 ตัวอักษร'**
  String get wantTooLong;

  /// No description provided for @weakPassword.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านอ่อนเกินไป (ต้อง 6 ตัวอักษรขึ้นไป)'**
  String get weakPassword;

  /// No description provided for @welcomeMeetBody.
  ///
  /// In th, this message translates to:
  /// **'เมื่อตกลงกัน คอยน์จะพักไว้ที่กองกลางก่อน\nตอนเจอกันให้แลกรหัส 6 หลักกัน\nดีลจึงจะจบ และคอยน์ถึงมือผู้รับ'**
  String get welcomeMeetBody;

  /// No description provided for @welcomeMeetTitle.
  ///
  /// In th, this message translates to:
  /// **'นัดเจอ แล้วยืนยันด้วยรหัส'**
  String get welcomeMeetTitle;

  /// No description provided for @welcomeOfferBody.
  ///
  /// In th, this message translates to:
  /// **'เลือกของของคุณไปแลกกับของที่ชอบ\nถ้ามูลค่าไม่เท่ากัน แถมหรือขอคอยน์เพิ่มได้\nหรือบอกสิ่งที่อยากได้ ให้ระบบหาคู่แลกให้'**
  String get welcomeOfferBody;

  /// No description provided for @welcomeOfferTitle.
  ///
  /// In th, this message translates to:
  /// **'ยื่นข้อเสนอแลก'**
  String get welcomeOfferTitle;

  /// No description provided for @welcomePostBody.
  ///
  /// In th, this message translates to:
  /// **'ถ่ายรูปของที่ไม่ได้ใช้แล้ว\nให้ AI ช่วยกรอกข้อมูล\nและประเมินมูลค่าเป็นคอยน์'**
  String get welcomePostBody;

  /// No description provided for @welcomePostTitle.
  ///
  /// In th, this message translates to:
  /// **'ลงของที่ไม่ได้ใช้'**
  String get welcomePostTitle;

  /// No description provided for @whatDoYouWant.
  ///
  /// In th, this message translates to:
  /// **'อยากได้อะไร'**
  String get whatDoYouWant;

  /// No description provided for @willBeDeleted.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่จะถูกลบ'**
  String get willBeDeleted;

  /// No description provided for @willBeKept.
  ///
  /// In th, this message translates to:
  /// **'สิ่งที่ยังเก็บไว้'**
  String get willBeKept;

  /// No description provided for @wishExamples.
  ///
  /// In th, this message translates to:
  /// **'เช่น \"หูฟังบลูทูธ ใช้ออกกำลังกาย\" หรือ \"หนังสือเตรียมสอบ TOEIC\"'**
  String get wishExamples;

  /// No description provided for @wishInputHint.
  ///
  /// In th, this message translates to:
  /// **'หูฟังบลูทูธ ใช้ออกกำลังกาย'**
  String get wishInputHint;

  /// No description provided for @wishSheetHint.
  ///
  /// In th, this message translates to:
  /// **'พิมพ์สั้นๆ ว่าเป็นของอะไร ใส่รุ่นหรือการใช้งานได้ ระบบจะหาของที่ใกล้เคียงให้'**
  String get wishSheetHint;

  /// No description provided for @withdrawOffer.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกข้อเสนอ'**
  String get withdrawOffer;

  /// No description provided for @withdrawOfferFailed.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกข้อเสนอไม่สำเร็จ ลองใหม่อีกครั้ง'**
  String get withdrawOfferFailed;

  /// No description provided for @withdrawRequest.
  ///
  /// In th, this message translates to:
  /// **'ยกเลิกคำขอ'**
  String get withdrawRequest;

  /// No description provided for @wrongCode.
  ///
  /// In th, this message translates to:
  /// **'รหัสยืนยันไม่ถูกต้อง'**
  String get wrongCode;

  /// No description provided for @wrongEmailOrPassword.
  ///
  /// In th, this message translates to:
  /// **'อีเมลหรือรหัสผ่านไม่ถูกต้อง'**
  String get wrongEmailOrPassword;

  /// No description provided for @wrongGoogleAccount.
  ///
  /// In th, this message translates to:
  /// **'กรุณาเลือกบัญชี Google เดียวกับที่ใช้เข้าสู่ระบบอยู่'**
  String get wrongGoogleAccount;

  /// No description provided for @wrongPassword.
  ///
  /// In th, this message translates to:
  /// **'รหัสผ่านไม่ถูกต้อง'**
  String get wrongPassword;

  /// No description provided for @year1.
  ///
  /// In th, this message translates to:
  /// **'ชั้นปีที่ 1'**
  String get year1;

  /// No description provided for @year2.
  ///
  /// In th, this message translates to:
  /// **'ชั้นปีที่ 2'**
  String get year2;

  /// No description provided for @year3.
  ///
  /// In th, this message translates to:
  /// **'ชั้นปีที่ 3'**
  String get year3;

  /// No description provided for @year4.
  ///
  /// In th, this message translates to:
  /// **'ชั้นปีที่ 4'**
  String get year4;

  /// No description provided for @year5.
  ///
  /// In th, this message translates to:
  /// **'ชั้นปีที่ 5+'**
  String get year5;

  /// No description provided for @yearMaster.
  ///
  /// In th, this message translates to:
  /// **'ปริญญาโท'**
  String get yearMaster;

  /// No description provided for @yearPhd.
  ///
  /// In th, this message translates to:
  /// **'ปริญญาเอก'**
  String get yearPhd;

  /// No description provided for @yesterday.
  ///
  /// In th, this message translates to:
  /// **'เมื่อวาน'**
  String get yesterday;

  /// No description provided for @youChoseThisPerson.
  ///
  /// In th, this message translates to:
  /// **'คุณเลือกให้คนนี้แล้ว นัดส่งของได้เลย'**
  String get youChoseThisPerson;

  /// No description provided for @yourCodeForOther.
  ///
  /// In th, this message translates to:
  /// **'รหัสของคุณ (ให้อีกฝ่ายกรอก)'**
  String get yourCodeForOther;

  /// No description provided for @yourLocation.
  ///
  /// In th, this message translates to:
  /// **'ตำแหน่งของคุณ'**
  String get yourLocation;

  /// No description provided for @yourLocationNote.
  ///
  /// In th, this message translates to:
  /// **'คนอื่นเห็นแค่ระยะทางโดยประมาณ (~1 กม.) ไม่เห็นตำแหน่งจริง'**
  String get yourLocationNote;

  /// No description provided for @yourName.
  ///
  /// In th, this message translates to:
  /// **'ชื่อผู้ใช้งาน'**
  String get yourName;

  /// No description provided for @yourOfferItem.
  ///
  /// In th, this message translates to:
  /// **'ของที่คุณจะแลก'**
  String get yourOfferItem;

  /// No description provided for @yours.
  ///
  /// In th, this message translates to:
  /// **'ของคุณ'**
  String get yours;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'th'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'th':
      return AppLocalizationsTh();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
