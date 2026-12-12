import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/auth/auth_cubit.dart';
import '../cubits/auth/auth_state.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../models/user_model.dart';
import '../widgets/apple_sign_in_button.dart';
import '../widgets/google_sign_in_button.dart';
import 'package:flutter/gestures.dart';
import '../constants/app_terms.dart';
import '../theme/app_theme.dart';
import '../widgets/ui/app_dialog.dart';
import '../widgets/ui/primary_button.dart';
import '../l10n/l10n.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final Color tealColor = AppColors.primary;
  final Color bgColor = AppColors.background;

  bool _obscureText = true;
  bool _obscureConfirmText = true;
  bool _isLoading = false;
  bool _agreeToTerms = false;
  bool _isGoogleLoading = false;
  bool _isAppleLoading = false;

  // 🟢 1. ตัวแปรเก็บสถานะว่าอ่านจบหรือยัง
  bool _hasReadTerms = false;
  bool _hasReadPrivacy = false;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final ScrollController _termsScrollController = ScrollController();
  final ScrollController _privacyScrollController = ScrollController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _termsScrollController.dispose();
    _privacyScrollController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.fillAllFields)));
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.passwordsDontMatch)));
      return;
    }

    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.acceptTermsFirst)));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authRepo = context.read<AuthRepository>();
      final userRepo = context.read<UserRepository>();

      final userCredential = await authRepo.createUserWithEmailAndPassword(
          email: email, password: password);

      if (userCredential.user != null) {
        final userModel = UserModel(
          uid: userCredential.user!.uid,
          email: email,
          name: name,
          bio: '',
          tel: '',
          role: 'user',
          status: 'active',
          profileImgUrl: '',
          coinsBalance: 1000,
          isEmailVerified: false,
          isPhoneVerified: false,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          faculty: '',
          academicYear: '',
          isStudent: false,
        );
        await userRepo.createUser(userModel);
      }

      // Signed in now: the root shows MainLayout under this screen.
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } on FirebaseAuthException catch (e) {
      String message = L10n.t.signUpFailed;
      if (e.code == 'weak-password') {
        message = L10n.t.weakPassword;
      } else if (e.code == 'email-already-in-use') {
        message = L10n.t.emailInUse;
      } else if (e.code == 'invalid-email') {
        message = L10n.t.invalidEmail;
      }

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // 🟢 อัปเดตฟังก์ชัน Dialog บังคับอ่านให้จบ ปุ่มปิดถึงจะเปิดใช้งาน
  void _showTermsDialog(String title, String content, bool isTerms) {
    ScrollController scrollController =
        isTerms ? _termsScrollController : _privacyScrollController;

    showDialog(
      context: context,
      barrierDismissible:
          false, // 🟢 1. บังคับห้ามกดพื้นที่ว่างรอบๆ เพื่อปิด ป้องกันการลักไก่ข้ามขั้นตอน
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            // ตรวจจับการเลื่อนหน้าจอ
            scrollController.addListener(() {
              if (scrollController.position.pixels >=
                  scrollController.position.maxScrollExtent - 10) {
                if (isTerms && !_hasReadTerms) {
                  setState(() => _hasReadTerms = true);
                  setDialogState(() {}); // อัปเดต UI ภายใน Dialog ทันที
                } else if (!isTerms && !_hasReadPrivacy) {
                  setState(() => _hasReadPrivacy = true);
                  setDialogState(() {}); // อัปเดต UI ภายใน Dialog ทันที
                }
              }
            });

            // ตรวจสอบกรณีที่หน้าจอใหญ่หรือข้อความสั้นจนไม่ต้องเลื่อน
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (scrollController.hasClients &&
                  scrollController.position.maxScrollExtent <= 0) {
                if (isTerms && !_hasReadTerms) {
                  setState(() => _hasReadTerms = true);
                  setDialogState(() {});
                } else if (!isTerms && !_hasReadPrivacy) {
                  setState(() => _hasReadPrivacy = true);
                  setDialogState(() {});
                }
              }
            });

            bool currentReadStatus = isTerms ? _hasReadTerms : _hasReadPrivacy;

            return AppDialog(
              icon: isTerms
                  ? Icons.description_outlined
                  : Icons.privacy_tip_outlined,
              title: title,
              body: Column(
                children: [
                  Container(
                    height: MediaQuery.of(context).size.height * 0.4,
                    padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Scrollbar(
                      controller: scrollController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: scrollController,
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(content,
                            style: AppText.body.copyWith(fontSize: 14)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                          currentReadStatus
                              ? Icons.check_circle_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: currentReadStatus
                              ? AppColors.success
                              : AppColors.warning,
                          size: 16),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                            currentReadStatus
                                ? context.l10n.readDoneClose
                                : context.l10n.scrollToEndToClose,
                            style: AppText.caption.copyWith(
                                color: currentReadStatus
                                    ? AppColors.success
                                    : AppColors.warning,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                AppDialogButton.primary(
                  label: context.l10n.close,
                  onPressed:
                      currentReadStatus ? () => Navigator.pop(context) : null,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLabeledTextField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    bool? obscureState,
    VoidCallback? onToggleObscure,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2),
          child: Text(label, style: AppText.overlineFor(context)),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: isPassword ? (obscureState ?? true) : false,
          keyboardType:
              isPassword ? TextInputType.text : TextInputType.emailAddress,
          style: AppText.body,
          decoration: InputDecoration(
            hintText: hintText,
            prefixIcon: Icon(icon, color: AppColors.inkSecondary, size: 20),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                        obscureState!
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppColors.inkSecondary,
                        size: 20),
                    onPressed: onToggleObscure)
                : null,
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }

  // Same terms gate as email sign-up: a first Google/Apple sign-in creates
  // the account, so the user has to accept the terms first.
  Future<void> _signUpWithGoogle() => _signUpWith(
      (cubit) => cubit.signInWithGoogle(termsAccepted: true),
      (loading) => _isGoogleLoading = loading);

  Future<void> _signUpWithApple() => _signUpWith(
      (cubit) => cubit.signInWithApple(termsAccepted: true),
      (loading) => _isAppleLoading = loading);

  Future<void> _signUpWith(Future<void> Function(AuthCubit cubit) signIn,
      void Function(bool loading) setLoading) async {
    if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(context.l10n.acceptTermsFirst)));
      return;
    }
    setState(() => setLoading(true));
    await signIn(context.read<AuthCubit>());
    if (!mounted) return;
    setState(() => setLoading(false));
    final state = context.read<AuthCubit>().state;
    if (state is AuthError) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(state.message)));
    }
    if (context.read<AuthRepository>().currentUser != null) {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Container(
                  width: 68,
                  height: 68,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: AppGradients.brandTile,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: AppShadows.glow(AppColors.primary),
                  ),
                  child: Image.asset('assets/logo.png', fit: BoxFit.contain),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                context.l10n.createAccount,
                textAlign: TextAlign.center,
                style: AppText.display,
              ),
              const SizedBox(height: 6),
              Text(
                context.l10n.createAccountSubtitle,
                textAlign: TextAlign.center,
                style: AppText.bodySecondary,
              ),
              const SizedBox(height: 28),

              _buildLabeledTextField(
                  label: context.l10n.fullNameLabel,
                  controller: _nameController,
                  hintText: context.l10n.fullNameHint,
                  icon: Icons.person_outline),
              _buildLabeledTextField(
                  label: context.l10n.emailLabel,
                  controller: _emailController,
                  hintText: context.l10n.emailHint,
                  icon: Icons.mail_outline),
              _buildLabeledTextField(
                  label: context.l10n.passwordLabel,
                  controller: _passwordController,
                  hintText: '••••••••',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  obscureState: _obscureText,
                  onToggleObscure: () =>
                      setState(() => _obscureText = !_obscureText)),
              _buildLabeledTextField(
                  label: context.l10n.confirmPasswordLabel,
                  controller: _confirmPasswordController,
                  hintText: '••••••••',
                  icon: Icons.lock_outline,
                  isPassword: true,
                  obscureState: _obscureConfirmText,
                  onToggleObscure: () => setState(
                      () => _obscureConfirmText = !_obscureConfirmText)),

              // Checkbox
              Row(
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                        value: _agreeToTerms,
                        activeColor: tealColor,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4)),
                        // 🟢 3. ดักจับการกดติ๊กถูก
                        onChanged: (value) {
                          if (!_hasReadTerms || !_hasReadPrivacy) {
                            // ถ้ายังอ่านไม่ครบ โชว์ SnackBar แจ้งเตือนและเด้งออก
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    context.l10n.readTermsFirst),
                                backgroundColor: AppColors.warning,
                              ),
                            );
                            return;
                          }
                          setState(() => _agreeToTerms = value ?? false);
                        }),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: context.l10n.iAgreeTo,
                        style: AppText.caption.copyWith(fontSize: 13),
                        children: [
                          TextSpan(
                            text: context.l10n.termsOfService,
                            style: TextStyle(
                              color: _hasReadTerms
                                  ? AppColors.primary
                                  : AppColors.warning, // เปลี่ยนสีถ้าอ่านแล้ว
                              fontWeight: FontWeight.w600,
                              decoration: _hasReadTerms
                                  ? null
                                  : TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => _showTermsDialog(
                                  context.l10n.termsOfService,
                                  AppTerms.termsOfServiceFor(context.l10n.localeName),
                                  true // ส่ง true บอกว่าเป็นไฟล์ Terms
                                  ),
                          ),
                          TextSpan(text: context.l10n.and),
                          TextSpan(
                            text: context.l10n.privacyPolicy,
                            style: TextStyle(
                              color: _hasReadPrivacy
                                  ? AppColors.primary
                                  : AppColors.warning, // เปลี่ยนสีถ้าอ่านแล้ว
                              fontWeight: FontWeight.w600,
                              decoration: _hasReadPrivacy
                                  ? null
                                  : TextDecoration.underline,
                            ),
                            recognizer: TapGestureRecognizer()
                              ..onTap = () => _showTermsDialog(
                                  context.l10n.privacyPolicy,
                                  AppTerms.privacyPolicyFor(context.l10n.localeName),
                                  false // ส่ง false บอกว่าเป็นไฟล์ Privacy
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // ปุ่ม Sign Up
              PrimaryButton(
                onPressed: _register,
                isLoading: _isLoading,
                child: Text(context.l10n.signUp),
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Text(context.l10n.orContinueWithCaps,
                          style: AppText.caption
                              .copyWith(color: AppColors.inkTertiary))),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),

              if (AuthRepository.appleSignInAvailable) ...[
                AppleSignInButton(
                  onPressed:
                      _isLoading || _isGoogleLoading ? null : _signUpWithApple,
                  isLoading: _isAppleLoading,
                  label: context.l10n.signUpWithApple,
                ),
                const SizedBox(height: 12),
              ],
              GoogleSignInButton(
                onPressed:
                    _isLoading || _isAppleLoading ? null : _signUpWithGoogle,
                isLoading: _isGoogleLoading,
                label: context.l10n.signUpWithGoogle,
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.l10n.haveAccount,
                      style: AppText.bodySecondary),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Text(context.l10n.login,
                        style: AppText.label
                            .copyWith(color: AppColors.primary, fontSize: 14)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
