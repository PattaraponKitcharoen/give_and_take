import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// "Trade safely": short tips and common questions, opened from Settings.
class SafetyTipsScreen extends StatelessWidget {
  const SafetyTipsScreen({super.key});

  static const _tips = [
    (
      Icons.storefront_outlined,
      'นัดเจอในที่สาธารณะ',
      'เลือกที่ที่มีคนพลุกพล่าน เช่น หน้าคณะ โรงอาหาร หรือร้านกาแฟ และนัดตอนกลางวัน'
    ),
    (
      Icons.search_rounded,
      'ตรวจของก่อนยืนยัน',
      'ดูสภาพและลองใช้งานให้ครบก่อนบอกรหัสยืนยันการรับของ'
    ),
    (
      Icons.pin_outlined,
      'รหัส 6 หลักคือการยืนยันว่าได้ของแล้ว',
      'บอกรหัสให้อีกฝ่ายเมื่อได้รับของถูกต้องแล้วเท่านั้น เหรียญจะโอนเมื่อยืนยันรหัส'
    ),
    (
      Icons.chat_bubble_outline_rounded,
      'คุยกันในแชตของแอพ',
      'ข้อความในแชตใช้เป็นหลักฐานได้ ถ้ามีปัญหาทีมงานจะตรวจสอบจากแชต'
    ),
    (
      Icons.flag_outlined,
      'เจออะไรแปลกๆ ให้รายงาน',
      'กดเมนูในหน้าประกาศหรือในแชตเพื่อรายงาน ผู้ถูกรายงานจะไม่รู้ว่าใครรายงาน'
    ),
  ];

  static const _faq = [
    (
      'เหรียญคืออะไร',
      'เหรียญเสมือนในแอพ ไม่ใช่เงินจริง ใช้ชดเชยส่วนต่างเวลามูลค่าของสองฝั่งไม่เท่ากัน'
    ),
    (
      'ถ้ายกเลิกดีลกลางทาง เหรียญจะเป็นยังไง',
      'ถ้ายกเลิกก่อนยืนยันการรับของ เหรียญที่กันไว้จะคืนให้เจ้าของเดิมเต็มจำนวน'
    ),
    (
      'ทำไมแก้ไขหรือลบของบางชิ้นไม่ได้',
      'ของที่อยู่ระหว่างแลกเปลี่ยนจะถูกล็อกไว้จนกว่าดีลจะจบหรือถูกยกเลิก'
    ),
    (
      'ป้ายนักศึกษาได้มายังไง',
      'ระบุคณะและชั้นปีในหน้าแก้ไขโปรไฟล์ แล้วจะเห็นตลาดนักศึกษาและได้ป้ายหมวกบนโปรไฟล์'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('แลกเปลี่ยนอย่างปลอดภัย')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xxxl),
        children: [
          for (final (icon, title, body) in _tips)
            Container(
              margin: const EdgeInsets.only(bottom: AppSpace.md),
              padding: const EdgeInsets.all(AppSpace.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(
                    color: AppColors.hairline.withValues(alpha: 0.6)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                        color: AppColors.primarySoft, shape: BoxShape.circle),
                    child: Icon(icon, color: AppColors.primary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppText.subtitle),
                        const SizedBox(height: 4),
                        Text(body, style: AppText.bodySecondary),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, AppSpace.xl, 4, AppSpace.sm),
            child: Text('คำถามที่พบบ่อย',
                style: AppText.label.copyWith(color: AppColors.inkSecondary)),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border:
                  Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (final (q, a) in _faq)
                  Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(q,
                          style: AppText.body
                              .copyWith(fontWeight: FontWeight.w500)),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      expandedAlignment: Alignment.centerLeft,
                      children: [Text(a, style: AppText.bodySecondary)],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
