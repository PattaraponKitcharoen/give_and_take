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
import '../cubits/onboarding/onboarding_cubit.dart';
import '../l10n/l10n.dart';
import '../l10n/option_labels.dart';
import '../cubits/locale/locale_cubit.dart';
import '../widgets/ui/app_sheet.dart';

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
          ? context.l10n.noEmailApp(supportEmail)
          : context.l10n.openWebFailed);
    }
  }

  Future<void> _onDevicePush() async {
    final cubit = context.read<SettingsCubit>();
    final status = await cubit.askDevicePush();
    if (!mounted || status == DevicePush.allowed) return;
    if (Platform.isIOS) {
      await _open(Uri.parse('app-settings:'), external: true);
    } else {
      _snack(context.l10n.androidNotifPath);
    }
  }

  void _pickLanguage(String? uid) {
    final locale = context.read<LocaleCubit>();
    showAppSheet(
      context,
      builder: (sheetContext) {
        Widget option(String code, String label) => SheetOption(
              key: Key('language-$code'),
              icon: Icons.translate_rounded,
              label: label,
              selected: locale.state.languageCode == code,
              onTap: () {
                Navigator.pop(sheetContext);
                locale.setLanguage(code, uid: uid);
              },
            );
        return SheetFrame(
          title: sheetContext.l10n.language,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [option('th', 'ไทย'), option('en', 'English')],
          ),
        );
      },
    );
  }

  Future<void> _confirmLogout() async {
    final yes = await showConfirmDialog(
      context,
      icon: Icons.logout_rounded,
      title: context.l10n.logoutConfirmTitle,
      message: context.l10n.logoutConfirmMessage,
      confirmLabel: context.l10n.logout,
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
          appBar: AppBar(title: Text(context.l10n.settings)),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.page, AppSpace.sm, AppSpace.page, AppSpace.xxxl),
            children: [
              _SectionLabel(context.l10n.account),
              _Group(children: [
                _Row(
                  key: const Key('settings-edit-profile'),
                  icon: Icons.person_outline_rounded,
                  title: context.l10n.editProfile,
                  subtitle: context.l10n.editProfileSubtitle,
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
                  title: context.l10n.email,
                  subtitle: user?.email ?? '',
                  trailing: _Badge(
                    text: state.emailVerified
                        ? context.l10n.verified
                        : context.l10n.notVerified,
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
                    title: context.l10n.changePassword,
                    subtitle: context.l10n.changePasswordSubtitle,
                    onTap: cubit.sendPasswordReset,
                  ),
                _Row(
                  key: const Key('settings-student'),
                  icon: Icons.school_outlined,
                  color: AppColors.student,
                  title: context.l10n.studentStatus,
                  subtitle: user == null
                      ? ''
                      : user.isStudent
                          ? [user.faculty, user.academicYear]
                              .whereType<String>()
                              .where((s) => s.isNotEmpty)
                              .map((s) => optionLabel(context, s))
                              .join(' · ')
                          : context.l10n.notSpecified,
                  onTap: user == null
                      ? null
                      : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  EditProfileScreen(currentUser: user))),
                ),
              ]),
              _SectionLabel(context.l10n.language),
              _Group(children: [
                _Row(
                  key: const Key('settings-language'),
                  icon: Icons.translate_rounded,
                  title: context.l10n.language,
                  subtitle: context.l10n.localeName == 'th' ? 'ไทย' : 'English',
                  onTap: () => _pickLanguage(user?.uid),
                ),
              ]),
              _SectionLabel(context.l10n.notifications),
              _Group(children: [
                _Row(
                  key: const Key('settings-device-push'),
                  icon: Icons.notifications_none_rounded,
                  title: context.l10n.deviceNotifications,
                  subtitle: switch (state.devicePush) {
                    DevicePush.allowed => context.l10n.notifOn,
                    DevicePush.denied => context.l10n.notifOffTap,
                    DevicePush.notAsked => context.l10n.notifNotAsked,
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
                  title: context.l10n.notifyOffersTitle,
                  subtitle: context.l10n.notifyOffersSubtitle,
                  value: user?.notifyOffers ?? true,
                  onChanged:
                      user == null ? null : (v) => cubit.setNotify('offers', v),
                ),
                _SwitchRow(
                  key: const Key('settings-notify-matches'),
                  icon: Icons.swap_horiz_rounded,
                  title: context.l10n.notifyMatchesTitle,
                  subtitle: context.l10n.notifyMatchesSubtitle,
                  value: user?.notifyMatches ?? true,
                  onChanged: user == null
                      ? null
                      : (v) => cubit.setNotify('matches', v),
                ),
                _SwitchRow(
                  key: const Key('settings-notify-chats'),
                  icon: Icons.chat_bubble_outline_rounded,
                  title: context.l10n.notifyChatsTitle,
                  subtitle: context.l10n.notifyChatsSubtitle,
                  value: user?.notifyChats ?? true,
                  onChanged:
                      user == null ? null : (v) => cubit.setNotify('chats', v),
                ),
              ]),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                child:
                    Text(context.l10n.alwaysSentNote, style: AppText.caption),
              ),
              _SectionLabel(context.l10n.privacySafety),
              _Group(children: [
                _Row(
                  icon: Icons.location_on_outlined,
                  title: context.l10n.yourLocation,
                  subtitle: context.l10n.yourLocationNote,
                  showChevron: false,
                ),
                _Row(
                  key: const Key('settings-safety'),
                  icon: Icons.verified_user_outlined,
                  title: context.l10n.tradeSafely,
                  subtitle: context.l10n.tradeSafelySubtitle,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SafetyTipsScreen())),
                ),
              ]),
              _SectionLabel(context.l10n.help),
              _Group(children: [
                _Row(
                  key: const Key('settings-how-to'),
                  icon: Icons.lightbulb_outline_rounded,
                  title: context.l10n.howToUse,
                  subtitle: context.l10n.howToUseSubtitle,
                  // Back on the tabs, the welcome pages and every tour
                  // start over (MainLayout listens for this).
                  onTap: () => context.read<OnboardingCubit>().replayAll(),
                ),
                _Row(
                  key: const Key('settings-contact'),
                  icon: Icons.support_agent_rounded,
                  title: context.l10n.contactTeam,
                  subtitle: supportEmail,
                  onTap: () => _open(
                      Uri(
                        scheme: 'mailto',
                        path: supportEmail,
                        query:
                            'subject=${Uri.encodeComponent('${context.l10n.supportSubject}${state.version.isEmpty ? '' : ' (v${state.version})'}')}',
                      ),
                      external: true),
                ),
              ]),
              _SectionLabel(context.l10n.about),
              _Group(children: [
                _Row(
                  icon: Icons.description_outlined,
                  title: context.l10n.termsOfUse,
                  onTap: () => _open(Uri.parse(AppTerms.termsUrl)),
                ),
                _Row(
                  icon: Icons.privacy_tip_outlined,
                  title: context.l10n.privacyPolicy,
                  onTap: () => _open(Uri.parse(AppTerms.privacyPolicyUrl)),
                ),
                _Row(
                  icon: Icons.code_rounded,
                  title: context.l10n.openSourceLicenses,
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
                  title: context.l10n.logout,
                  titleColor: AppColors.danger,
                  showChevron: false,
                  onTap: _confirmLogout,
                ),
                _Row(
                  key: const Key('settings-delete'),
                  icon: Icons.person_remove_outlined,
                  color: AppColors.danger,
                  title: context.l10n.deleteAccount,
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
                      : context.l10n.appVersion(state.version),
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
