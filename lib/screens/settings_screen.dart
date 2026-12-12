import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/app_terms.dart';
import '../cubits/settings/settings_cubit.dart';
import '../cubits/settings/settings_state.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/app_dialog.dart';
import 'delete_account_screen.dart';
import 'edit_profile_screen.dart';
import 'safety_tips_screen.dart';

const supportEmail = 'support.giveandtake@gmail.com';

DevicePush _fromAuthStatus(AuthorizationStatus s) => switch (s) {
      AuthorizationStatus.authorized ||
      AuthorizationStatus.provisional =>
        DevicePush.allowed,
      AuthorizationStatus.denied ||
      AuthorizationStatus.deniedPermanently =>
        DevicePush.denied,
      AuthorizationStatus.notDetermined => DevicePush.notAsked,
    };

/// Settings, opened from the gear on the Profile tab.
class SettingsScreen extends StatelessWidget {
  final String userId;

  /// Tests pass their own cubit (no Firebase plugins there).
  final SettingsCubit Function(BuildContext context)? createCubit;

  const SettingsScreen({super.key, required this.userId, this.createCubit});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => (createCubit?.call(context) ??
          SettingsCubit(
            userRepository: context.read<UserRepository>(),
            authRepository: context.read<AuthRepository>(),
            userId: userId,
            loadVersion: () async {
              final info = await PackageInfo.fromPlatform();
              return info.version;
            },
            readDevicePush: () async => _fromAuthStatus(
                (await FirebaseMessaging.instance.getNotificationSettings())
                    .authorizationStatus),
            requestDevicePush: () async => _fromAuthStatus(
                (await FirebaseMessaging.instance.requestPermission())
                    .authorizationStatus),
          ))
        ..start(),
      child: const _SettingsView(),
    );
  }
}

class _SettingsView extends StatefulWidget {
  const _SettingsView();

  @override
  State<_SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<_SettingsView>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Coming back from the phone's settings: show the new permission.
  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.resumed) {
      context.read<SettingsCubit>().refreshDevicePush();
    }
  }

  void _snack(String text, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? AppColors.danger : null,
    ));
  }

  Future<void> _open(Uri uri, {bool external = false}) async {
    bool ok = false;
    try {
      ok = await launchUrl(uri,
          mode: external
              ? LaunchMode.externalApplication
              : LaunchMode.inAppBrowserView);
    } catch (_) {}
    if (!ok && mounted) {
      _snack(uri.scheme == 'mailto'
          ? 'ไม่พบแอปอีเมล ส่งมาที่ $supportEmail ได้เลย'
          : 'เปิดหน้าเว็บไม่สำเร็จ ลองใหม่อีกครั้ง');
    }
  }

  Future<void> _onDevicePush() async {
    final cubit = context.read<SettingsCubit>();
    final status = await cubit.askDevicePush();
    if (!mounted || status == DevicePush.allowed) return;
    if (Platform.isIOS) {
      await _open(Uri.parse('app-settings:'), external: true);
    } else {
      _snack('เปิดได้ที่ การตั้งค่าเครื่อง › แอป › Give & Take › การแจ้งเตือน');
    }
  }

  Future<void> _confirmLogout() async {
    final yes = await showConfirmDialog(
      context,
      icon: Icons.logout_rounded,
      title: 'ออกจากระบบ?',
      message: 'ออกจากบัญชีนี้บนเครื่องนี้ เข้าสู่ระบบใหม่ได้ทุกเมื่อ',
      confirmLabel: 'ออกจากระบบ',
      destructive: true,
      confirmKey: const Key('logout-confirm'),
    );
    if (!yes || !mounted) return;
    await context.read<AuthRepository>().signOut();
    if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SettingsCubit, SettingsState>(
      listenWhen: (a, b) => a.messageId != b.messageId && b.message != null,
      listener: (context, state) =>
          _snack(state.message!, error: state.messageIsError),
      builder: (context, state) {
        final cubit = context.read<SettingsCubit>();
        final user = state.user;
        return Scaffold(
          appBar: AppBar(title: const Text('ตั้งค่า')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xxxl),
            children: [
              const _SectionLabel('บัญชี'),
              _Group(children: [
                _Row(
                  key: const Key('settings-edit-profile'),
                  icon: Icons.person_outline_rounded,
                  title: 'แก้ไขโปรไฟล์',
                  subtitle: 'ชื่อ รูป แนะนำตัว เบอร์โทร',
                  onTap: user == null
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EditProfileScreen(currentUser: user))),
                ),
                _Row(
                  key: const Key('settings-email'),
                  icon: Icons.mail_outline_rounded,
                  title: 'อีเมล',
                  subtitle: user?.email ?? '',
                  trailing: _Badge(
                    text: state.emailVerified ? 'ยืนยันแล้ว' : 'ยังไม่ยืนยัน',
                    color: state.emailVerified
                        ? AppColors.success
                        : AppColors.warning,
                  ),
                  onTap: state.emailVerified ? null : cubit.resendVerification,
                ),
                if (state.hasPassword)
                  _Row(
                    key: const Key('settings-password'),
                    icon: Icons.lock_outline_rounded,
                    title: 'เปลี่ยนรหัสผ่าน',
                    subtitle: 'ส่งลิงก์ตั้งรหัสใหม่ไปที่อีเมล',
                    onTap: cubit.sendPasswordReset,
                  ),
                _Row(
                  key: const Key('settings-student'),
                  icon: Icons.school_outlined,
                  color: AppColors.student,
                  title: 'สถานะนักศึกษา',
                  subtitle: user == null
                      ? ''
                      : user.isStudent
                          ? [user.faculty, user.academicYear]
                              .whereType<String>()
                              .where((s) => s.isNotEmpty)
                              .join(' · ')
                          : 'ยังไม่ได้ระบุ',
                  onTap: user == null
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EditProfileScreen(currentUser: user))),
                ),
              ]),
              const _SectionLabel('การแจ้งเตือน'),
              _Group(children: [
                _Row(
                  key: const Key('settings-device-push'),
                  icon: Icons.notifications_none_rounded,
                  title: 'การแจ้งเตือนของเครื่อง',
                  subtitle: switch (state.devicePush) {
                    DevicePush.allowed => 'เปิดอยู่',
                    DevicePush.denied => 'ปิดอยู่ แตะเพื่อไปเปิด',
                    DevicePush.notAsked => 'ยังไม่ได้อนุญาต แตะเพื่อเปิด',
                    DevicePush.unknown => '',
                  },
                  onTap: state.devicePush == DevicePush.allowed
                      ? null
                      : _onDevicePush,
                  showChevron: state.devicePush != DevicePush.allowed,
                ),
                _SwitchRow(
                  key: const Key('settings-notify-offers'),
                  icon: Icons.local_offer_outlined,
                  title: 'ข้อเสนอใหม่',
                  subtitle: 'เมื่อมีคนยื่นข้อเสนอขอแลกของของคุณ',
                  value: user?.notifyOffers ?? true,
                  onChanged:
                      user == null ? null : (v) => cubit.setNotify('offers', v),
                ),
                _SwitchRow(
                  key: const Key('settings-notify-matches'),
                  icon: Icons.swap_horiz_rounded,
                  title: 'เจอคู่แลก (Match)',
                  subtitle: 'เมื่อระบบเจอคนที่อยากแลกกับคุณ',
                  value: user?.notifyMatches ?? true,
                  onChanged: user == null
                      ? null
                      : (v) => cubit.setNotify('matches', v),
                ),
              ]),
              const Padding(
                padding: EdgeInsets.fromLTRB(4, 8, 4, 0),
                child: Text(
                    'ผลการรายงานและการแจ้งเตือนเกี่ยวกับบัญชีจะส่งถึงคุณเสมอ',
                    style: AppText.caption),
              ),
              const _SectionLabel('ความเป็นส่วนตัวและความปลอดภัย'),
              _Group(children: [
                const _Row(
                  icon: Icons.location_on_outlined,
                  title: 'ตำแหน่งของคุณ',
                  subtitle:
                      'คนอื่นเห็นแค่ระยะทางโดยประมาณ (~1 กม.) ไม่เห็นตำแหน่งจริง',
                  showChevron: false,
                ),
                _Row(
                  key: const Key('settings-safety'),
                  icon: Icons.verified_user_outlined,
                  title: 'แลกเปลี่ยนอย่างปลอดภัย',
                  subtitle: 'คำแนะนำและคำถามที่พบบ่อย',
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SafetyTipsScreen())),
                ),
              ]),
              const _SectionLabel('ช่วยเหลือ'),
              _Group(children: [
                _Row(
                  key: const Key('settings-contact'),
                  icon: Icons.support_agent_rounded,
                  title: 'ติดต่อทีมงาน',
                  subtitle: supportEmail,
                  onTap: () => _open(
                      Uri(
                        scheme: 'mailto',
                        path: supportEmail,
                        query: 'subject=${Uri.encodeComponent('Give & Take: สอบถาม/แจ้งปัญหา'
                            '${state.version.isEmpty ? '' : ' (v${state.version})'}')}',
                      ),
                      external: true),
                ),
              ]),
              const _SectionLabel('เกี่ยวกับ'),
              _Group(children: [
                _Row(
                  icon: Icons.description_outlined,
                  title: 'ข้อกำหนดการใช้งาน',
                  onTap: () => _open(Uri.parse(AppTerms.termsUrl)),
                ),
                _Row(
                  icon: Icons.privacy_tip_outlined,
                  title: 'นโยบายความเป็นส่วนตัว',
                  onTap: () => _open(Uri.parse(AppTerms.privacyPolicyUrl)),
                ),
                _Row(
                  icon: Icons.code_rounded,
                  title: 'สัญญาอนุญาตโอเพนซอร์ส',
                  onTap: () => showLicensePage(
                    context: context,
                    applicationName: 'Give & Take',
                    applicationVersion: state.version,
                    applicationIcon: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Image.asset('assets/logo.png', width: 56),
                    ),
                  ),
                ),
              ]),
              const SizedBox(height: AppSpace.xxl),
              _Group(children: [
                _Row(
                  key: const Key('settings-logout'),
                  icon: Icons.logout_rounded,
                  color: AppColors.danger,
                  title: 'ออกจากระบบ',
                  titleColor: AppColors.danger,
                  showChevron: false,
                  onTap: _confirmLogout,
                ),
                _Row(
                  key: const Key('settings-delete'),
                  icon: Icons.person_remove_outlined,
                  color: AppColors.danger,
                  title: 'ลบบัญชี',
                  titleColor: AppColors.danger,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DeleteAccountScreen())),
                ),
              ]),
              const SizedBox(height: AppSpace.xl),
              Center(
                child: Text(
                  state.version.isEmpty
                      ? 'Give & Take'
                      : 'Give & Take · เวอร์ชัน ${state.version}',
                  key: const Key('settings-version'),
                  style: AppText.caption,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, AppSpace.xxl, 4, AppSpace.sm),
      child: Text(text,
          style: AppText.label.copyWith(color: AppColors.inkSecondary)),
    );
  }
}

/// White rounded card holding rows, separated by hairlines.
class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.hairline.withValues(alpha: 0.6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0)
              const Padding(
                padding: EdgeInsets.only(left: 64),
                child: Divider(height: 1),
              ),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _IconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _IconBadge(this.icon, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Icon(icon, size: 20, color: color),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final Color? titleColor;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool showChevron;

  const _Row({
    super.key,
    required this.icon,
    required this.title,
    this.color = AppColors.primary,
    this.titleColor,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.showChevron = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _IconBadge(icon, color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppText.body.copyWith(
                          fontWeight: FontWeight.w500, color: titleColor)),
                  if (subtitle != null && subtitle!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(subtitle!,
                          style: AppText.caption,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 8), trailing!],
            if (showChevron && onTap != null)
              const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(Icons.chevron_right_rounded,
                    color: AppColors.inkTertiary),
              ),
          ],
        ),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  const _SwitchRow({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          _IconBadge(icon, AppColors.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppText.body.copyWith(fontWeight: FontWeight.w500)),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle, style: AppText.caption),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(text,
          style: AppText.caption
              .copyWith(color: color, fontWeight: FontWeight.w600)),
    );
  }
}
