import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/auth/auth_state.dart';
import '../cubits/locale/locale_cubit.dart';
import '../repositories/auth_repository.dart';
import '../widgets/apple_sign_in_button.dart';
import '../widgets/google_sign_in_button.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/app_dialog.dart';
import '../widgets/ui/primary_button.dart';
import 'register_screen.dart';
import 'terms_acceptance_screen.dart';
import '../l10n/l10n.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscureText = true;
  bool _isLoading = false;
  bool _isGoogleLoading = false;
  bool _isAppleLoading = false;

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(context.l10n.fillEmailPassword),
            behavior: SnackBarBehavior.floating),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await context.read<AuthRepository>().signInWithEmailAndPassword(
            email,
            password,
          );

      // The app's root switches to MainLayout on its own once signed in.
    } on FirebaseAuthException catch (e) {
      debugPrint('Login failed: code=${e.code}, message=${e.message}');
      String message = L10n.t.loginFailed;
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        // Current Firebase Auth backends return 'invalid-credential' for both
        // a wrong password and a non-existent account (to avoid leaking which
        // one it is), instead of the older 'user-not-found'/'wrong-password'.
        message = L10n.t.wrongEmailOrPassword;
      } else if (e.code == 'invalid-email') {
        message = L10n.t.invalidEmail;
      } else if (e.code == 'user-disabled') {
        message = L10n.t.accountBannedPermanent;
      } else if (e.code == 'too-many-requests') {
        message = L10n.t.tooManyLogins;
      } else if (e.code == 'network-request-failed') {
        message = L10n.t.noInternet;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _loginWithApple() async {
    setState(() => _isAppleLoading = true);
    final authCubit = context.read<AuthCubit>();
    await authCubit.signInWithApple();
    if (!mounted) return;
    setState(() => _isAppleLoading = false);
    final state = authCubit.state;
    if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(state.message), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _loginWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    final authCubit = context.read<AuthCubit>();
    await authCubit.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isGoogleLoading = false);
    final state = authCubit.state;
    if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(state.message), behavior: SnackBarBehavior.floating),
      );
    }
  }

  Future<void> _showForgotPasswordDialog() async {
    final resetEmailController =
        TextEditingController(text: _emailController.text.trim());
    final authRepository = context.read<AuthRepository>();

    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AppDialog(
        icon: Icons.lock_reset_rounded,
        title: context.l10n.resetPassword,
        message: context.l10n.resetPasswordMessage,
        body: TextField(
          controller: resetEmailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: context.l10n.emailAddress,
            prefixIcon: const Icon(Icons.mail_outline_rounded),
          ),
        ),
        actions: [
          AppDialogButton.primary(
            label: context.l10n.sendResetLink,
            onPressed: () =>
                Navigator.pop(dialogContext, resetEmailController.text.trim()),
          ),
          AppDialogButton.secondary(
            label: context.l10n.cancel,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      ),
    );

    resetEmailController.dispose();
    if (email == null || email.isEmpty) return;

    try {
      await authRepository.sendPasswordResetEmail(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(L10n.t.resetLinkSent(email)),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      debugPrint('Password reset failed: code=${e.code}, message=${e.message}');
      String message = L10n.t.resetEmailFailed;
      if (e.code == 'user-not-found') {
        message = L10n.t.noAccountForEmail;
      } else if (e.code == 'invalid-email') {
        message = L10n.t.invalidEmail;
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
        );
      }
    }
  }

  // A first Google/Apple sign-in from here: the account is only created
  // after the terms and privacy policy are read and accepted.
  Future<void> _askForTerms(BuildContext context) async {
    final authCubit = context.read<AuthCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final accepted = await TermsAcceptanceScreen.show(context);
    authCubit.respondToTerms(accepted);
    if (!accepted) {
      messenger.showSnackBar(SnackBar(
        content: Text(L10n.t.accountNotCreatedTerms),
        behavior: SnackBarBehavior.floating,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (_, current) => current is AuthTermsRequired,
      listener: (context, _) => _askForTerms(context),
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(children: [
          // 🟢 ใช้ LayoutBuilder เพื่อให้เช็คความสูงหน้าจอได้
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                // 🟢 เปลี่ยนเพื่อให้หน้าจอเลื่อนหลบคีย์บอร์ดได้
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 28.0, vertical: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 32),

                          // โลโก้แอป
                          Align(
                            alignment: Alignment.center,
                            child: Container(
                              width: 76,
                              height: 76,
                              padding: const EdgeInsets.all(13),
                              decoration: BoxDecoration(
                                gradient: AppGradients.brandTile,
                                borderRadius:
                                    BorderRadius.circular(AppRadius.xl),
                                boxShadow: AppShadows.glow(AppColors.primary),
                              ),
                              child: Image.asset(
                                'assets/logo.png',
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),

                          const Text(
                            'Give & Take',
                            textAlign: TextAlign.center,
                            style: AppText.display,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            context.l10n.tagline,
                            textAlign: TextAlign.center,
                            style: AppText.bodySecondary,
                          ),
                          const SizedBox(height: 44),

                          TextField(
                            key: const Key('login-email'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: AppText.body,
                            decoration: InputDecoration(
                              hintText: context.l10n.emailAddress,
                              prefixIcon: const Icon(Icons.mail_outline_rounded,
                                  color: AppColors.inkSecondary, size: 21),
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextField(
                            key: const Key('login-password'),
                            controller: _passwordController,
                            obscureText: _obscureText,
                            style: AppText.body,
                            decoration: InputDecoration(
                              hintText: context.l10n.password,
                              prefixIcon: const Icon(Icons.lock_outline_rounded,
                                  color: AppColors.inkSecondary, size: 21),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureText
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  color: AppColors.inkSecondary,
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                    () => _obscureText = !_obscureText),
                              ),
                            ),
                          ),

                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _showForgotPasswordDialog,
                              child: Text(context.l10n.forgotPassword),
                            ),
                          ),
                          const SizedBox(height: 12),

                          PrimaryButton(
                            key: const Key('login-submit'),
                            onPressed: _login,
                            isLoading: _isLoading,
                            child: Text(context.l10n.login),
                          ),

                          const SizedBox(height: 28),
                          Row(
                            children: [
                              const Expanded(child: Divider()),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 14),
                                child: Text(context.l10n.orContinueWith,
                                    style: AppText.caption.copyWith(
                                        color: AppColors.inkTertiary)),
                              ),
                              const Expanded(child: Divider()),
                            ],
                          ),
                          const SizedBox(height: 28),

                          if (AuthRepository.appleSignInAvailable) ...[
                            AppleSignInButton(
                              onPressed: _isLoading || _isGoogleLoading
                                  ? null
                                  : _loginWithApple,
                              isLoading: _isAppleLoading,
                            ),
                            const SizedBox(height: 12),
                          ],
                          GoogleSignInButton(
                            onPressed: _isLoading || _isAppleLoading
                                ? null
                                : _loginWithGoogle,
                            isLoading: _isGoogleLoading,
                          ),

                          const SizedBox(height: 28),

                          // ส่วนสมัครสมาชิกด้านล่างสุด
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(context.l10n.noAccountYet,
                                  style: AppText.bodySecondary),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const RegisterScreen()));
                                },
                                child: Text(context.l10n.signUp,
                                    style: AppText.label.copyWith(
                                        color: AppColors.primary,
                                        fontSize: 14)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          // Before signing in there is no Settings page, so the language
          // can be switched right here.
          const Positioned(top: 8, right: 16, child: _LanguageToggle()),
        ]),
      ),
    );
  }
}

/// Small pill on the login screen that switches between Thai and English.
class _LanguageToggle extends StatelessWidget {
  const _LanguageToggle();

  @override
  Widget build(BuildContext context) {
    final isThai = context.l10n.localeName == 'th';
    return Material(
      color: AppColors.surface,
      shape: const StadiumBorder(side: BorderSide(color: AppColors.hairline)),
      child: InkWell(
        key: const Key('login-language'),
        customBorder: const StadiumBorder(),
        onTap: () =>
            context.read<LocaleCubit>().setLanguage(isThai ? 'en' : 'th'),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.translate_rounded,
                size: 16, color: AppColors.inkSecondary),
            const SizedBox(width: 6),
            // Shows the language it switches to, in that language.
            Text(isThai ? 'English' : 'ไทย',
                style: AppText.label.copyWith(color: AppColors.inkSecondary)),
          ]),
        ),
      ),
    );
  }
}
