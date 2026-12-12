import 'package:flutter/widgets.dart';

import 'l10n.dart';

/// Categories, conditions, faculties, years and report reasons are stored
/// in Firestore as their Thai text. This turns a stored value into the text
/// to show in the current language; unknown values are shown as they are.
String optionLabel(BuildContext context, String value) =>
    optionLabelOf(context.l10n, value);

String optionLabelOf(AppLocalizations t, String value) => switch (value) {
      'อุปกรณ์ไอที & แก็ดเจ็ต' => t.catIt,
      'แฟชั่น & เครื่องแต่งกาย' => t.catFashion,
      'เกม & ของเล่น' => t.catGames,
      'ของใช้ในบ้าน & เฟอร์นิเจอร์' => t.catHome,
      'หนังสือ & เครื่องเขียน' => t.catBooks,
      'กีฬา & กิจกรรมกลางแจ้ง' => t.catSports,
      'สุขภาพ & ความงาม' => t.catHealth,
      'ดนตรี & ศิลปะ' => t.catMusic,
      'อุปกรณ์สัตว์เลี้ยง' => t.catPets,
      'ยานพาหนะ & อะไหล่' => t.catVehicles,
      'อื่นๆ (Miscellaneous)' => t.catOther,
      'ทั่วไป' => t.catGeneral,
      'Wishlists' => t.catWishlist,
      'มือหนึ่ง' => t.condNew,
      'มือสองสภาพนางฟ้า' => t.condLikeNew,
      'มือสองสภาพดี' => t.condGood,
      'มือสองเสียหายเล็กน้อย' => t.condWorn,
      'วิศวกรรมศาสตร์' => t.facEngineering,
      'วิทยาศาสตร์' => t.facScience,
      'วิทยาการจัดการ' => t.facManagement,
      'ศิลปศาสตร์' => t.facLiberalArts,
      'ทรัพยากรธรรมชาติ' => t.facNaturalResources,
      'เภสัชศาสตร์' => t.facPharmacy,
      'แพทยศาสตร์' => t.facMedicine,
      'พยาบาลศาสตร์' => t.facNursing,
      'ทันตแพทยศาสตร์' => t.facDentistry,
      'อื่นๆ' => t.optOther,
      'ชั้นปีที่ 1' => t.year1,
      'ชั้นปีที่ 2' => t.year2,
      'ชั้นปีที่ 3' => t.year3,
      'ชั้นปีที่ 4' => t.year4,
      'ชั้นปีที่ 5+' => t.year5,
      'ปริญญาโท' => t.yearMaster,
      'ปริญญาเอก' => t.yearPhd,
      'ของผิดกฎหมายหรือต้องห้าม' => t.repIllegal,
      'ของปลอม / ละเมิดลิขสิทธิ์' => t.repFake,
      'รูปหรือรายละเอียดไม่ตรงกับของจริง' => t.repMismatch,
      'หลอกลวง / ชวนโอนเงินนอกแอป' => t.repScamListing,
      'สแปม / ลงซ้ำ' => t.repSpamListing,
      'โกง / หลอกลวง' => t.repScamUser,
      'ไม่มาตามนัดหรือเบี้ยวดีล' => t.repNoShow,
      'คุกคาม / ใช้คำหยาบ' => t.repHarassment,
      'บัญชีปลอม / แอบอ้างเป็นคนอื่น' => t.repFakeAccount,
      'ชวนโอนเงินหรือทำธุรกรรมนอกแอป' => t.repOffApp,
      'ส่งเนื้อหาไม่เหมาะสม' => t.repInappropriate,
      'สแปม' => t.repSpam,
      'All' => t.filterAll,
      _ => value,
    };
