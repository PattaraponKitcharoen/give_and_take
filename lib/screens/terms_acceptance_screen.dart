import 'package:flutter/material.dart';
import '../constants/app_terms.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/primary_button.dart';

/// Shown before a brand-new account is created from the login screen's
/// Google/Apple buttons (the sign-up screen has its own checkbox). The user
/// has to scroll through both documents before "ยอมรับ" unlocks.
/// Pops with true on accept, false on decline or back.
class TermsAcceptanceScreen extends StatefulWidget {
  const TermsAcceptanceScreen({super.key});

  static Future<bool> show(BuildContext context) async {
    final accepted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => const TermsAcceptanceScreen(),
      ),
    );
    return accepted ?? false;
  }

  @override
  State<TermsAcceptanceScreen> createState() => _TermsAcceptanceScreenState();
}

class _TermsAcceptanceScreenState extends State<TermsAcceptanceScreen> {
  final _scroll = ScrollController();
  bool _readToEnd = false;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_checkEnd);
    // A tall screen may show everything without scrolling.
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkEnd());
  }

  void _checkEnd() {
    if (_readToEnd || !_scroll.hasClients) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 24) {
      setState(() => _readToEnd = true);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(false);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('ข้อตกลงก่อนสร้างบัญชี'),
        ),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  key: const Key('terms-scroll'),
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'นี่เป็นการเข้าใช้งานครั้งแรกของบัญชีนี้ '
                        'กรุณาอ่านข้อตกลงการใช้งานและนโยบายความเป็นส่วนตัวให้จบ '
                        'ก่อนกดยอมรับเพื่อสร้างบัญชี',
                        style: AppText.bodySecondary,
                      ),
                      const SizedBox(height: 20),
                      const Text('ข้อตกลงการใช้งาน (Terms of Service)',
                          style: AppText.subtitle),
                      const SizedBox(height: 8),
                      Text(AppTerms.termsOfService,
                          style: AppText.body.copyWith(fontSize: 14)),
                      const SizedBox(height: 24),
                      const Text('นโยบายความเป็นส่วนตัว (Privacy Policy)',
                          style: AppText.subtitle),
                      const SizedBox(height: 8),
                      Text(AppTerms.privacyPolicy,
                          style: AppText.body.copyWith(fontSize: 14)),
                    ],
                  ),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _readToEnd
                              ? Icons.check_circle_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          size: 16,
                          color: _readToEnd
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _readToEnd
                              ? 'อ่านจบแล้ว กดยอมรับเพื่อสร้างบัญชี'
                              : 'เลื่อนอ่านให้จบก่อนกดยอมรับ',
                          style: AppText.caption.copyWith(
                            color: _readToEnd
                                ? AppColors.success
                                : AppColors.warning,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      key: const Key('terms-accept'),
                      onPressed: _readToEnd
                          ? () => Navigator.of(context).pop(true)
                          : null,
                      child: const Text('ยอมรับและสร้างบัญชี'),
                    ),
                    const SizedBox(height: 4),
                    TextButton(
                      key: const Key('terms-decline'),
                      onPressed: () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.inkSecondary),
                      child: const Text('ไม่ยอมรับ'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
