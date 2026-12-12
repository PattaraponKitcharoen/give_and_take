import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/primary_button.dart';

/// Three swipeable pages on what the app does, shown once after the first
/// sign-in and again from Settings > How to use. Pops with true to go on to
/// the page tours, or false when "Skip guide" was tapped.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  static Future<bool> open(BuildContext context) async =>
      await Navigator.of(context).push<bool>(MaterialPageRoute(
          fullscreenDialog: true, builder: (_) => const WelcomeScreen())) ??
      true;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  List<_Page> _content(BuildContext context) {
    final t = context.l10n;
    return [
      _Page(Icons.add_a_photo_outlined, t.welcomePostTitle, t.welcomePostBody),
      _Page(Icons.swap_horiz_rounded, t.welcomeOfferTitle, t.welcomeOfferBody),
      _Page(Icons.handshake_outlined, t.welcomeMeetTitle, t.welcomeMeetBody),
    ];
  }

  void _next(int count) {
    if (_index == count - 1) {
      Navigator.of(context).pop(true);
    } else {
      _pages.nextPage(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = _content(context);
    final last = _index == pages.length - 1;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 8, 0),
                child: AnimatedOpacity(
                  opacity: last ? 0 : 1,
                  duration: const Duration(milliseconds: 200),
                  child: TextButton(
                    key: const Key('welcome-skip'),
                    onPressed:
                        last ? null : () => Navigator.of(context).pop(false),
                    child: Text(context.l10n.skipGuide,
                        style: AppText.label
                            .copyWith(color: AppColors.inkSecondary)),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                onPageChanged: (i) => setState(() => _index = i),
                children: [for (final p in pages) _PageView(page: p)],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _index ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color:
                          i == _index ? AppColors.primary : AppColors.hairline,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpace.page, AppSpace.xxl, AppSpace.page, AppSpace.lg),
              child: SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  key: const Key('welcome-next'),
                  onPressed: () => _next(pages.length),
                  child:
                      Text(last ? context.l10n.startTour : context.l10n.next),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page {
  final IconData icon;
  final String title;
  final String body;
  const _Page(this.icon, this.title, this.body);
}

class _PageView extends StatelessWidget {
  const _PageView({required this.page});

  final _Page page;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: ConstrainedBox(
          // Centred in the space between Skip and the dots; scrolls only
          // when a large text size makes it taller than that.
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 132,
                height: 132,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(page.icon, size: 60, color: AppColors.primary),
              ),
              const SizedBox(height: 36),
              Text(page.title,
                  textAlign: TextAlign.center, style: AppText.display),
              const SizedBox(height: 14),
              Text(page.body,
                  textAlign: TextAlign.center,
                  style: AppText.body.copyWith(color: AppColors.inkSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}
