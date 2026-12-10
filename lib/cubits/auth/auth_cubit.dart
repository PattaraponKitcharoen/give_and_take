import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../models/user_model.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/user_repository.dart';
import '../../services/notification_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  StreamSubscription<User?>? _authSubscription;

  // True while a Google/Apple sign-in is being finished. Firebase reports the
  // user as signed in before the profile exists (and before a new user has
  // accepted the terms), so the listener holds Authenticated back and
  // [_signInWithProvider] emits it once the account is ready.
  bool _finishingProviderSignIn = false;
  Completer<bool>? _termsDecision;

  AuthCubit({
    required AuthRepository authRepository,
    required UserRepository userRepository,
  })  : _authRepository = authRepository,
        _userRepository = userRepository,
        super(AuthInitial()) {
    _monitorAuthState();
  }

  void _monitorAuthState() {
    emit(AuthLoading());
    _authSubscription = _authRepository.user.listen(
      (User? user) {
        if (user != null) {
          if (_finishingProviderSignIn) return;
          emit(Authenticated(user));
          // Fires on every transition into "logged in" — login, register
          // (which signs the user in automatically), and a persisted
          // session at cold start — so the FCM token saved by
          // NotificationService.initNotification() at app startup (which
          // runs before this stream has ever emitted, and so skips the
          // save if no session was already persisted) still gets written
          // once a session actually exists. Fire-and-forget: a failed
          // token save shouldn't block auth state.
          NotificationService().saveDeviceToken();
        } else {
          emit(Unauthenticated());
        }
      },
      onError: (error) {
        emit(AuthError(error.toString()));
      },
    );
  }

  Future<void> signIn(String email, String password) async {
    try {
      emit(AuthLoading());
      await _authRepository.signInWithEmailAndPassword(email, password);
      // State will automatically update via stream listener
    } catch (e) {
      emit(AuthError(e.toString()));
      emit(Unauthenticated());
    }
  }

  /// Google sign-in for both existing and new users. A first-time Google
  /// user gets the same starting profile as email sign-up (1,000 coins,
  /// role user); name and photo come from the Google account, and the email
  /// already counts as verified.
  /// [termsAccepted]: the user already accepted the terms on the sign-up
  /// screen. From the login screen it's false, and a brand-new account then
  /// stops at [AuthTermsRequired] until [respondToTerms] is called.
  Future<void> signInWithGoogle({bool termsAccepted = false}) =>
      _signInWithProvider(
        _authRepository.signInWithGoogle,
        label: 'Google',
        fallbackName: null,
        termsAccepted: termsAccepted,
      );

  /// Sign in with Apple (iOS), same as Google. Apple gives the name only on
  /// the very first sign-in, and the email may be a private relay address,
  /// so the fallback name isn't taken from it.
  Future<void> signInWithApple({bool termsAccepted = false}) =>
      _signInWithProvider(
        _authRepository.signInWithApple,
        label: 'Apple',
        fallbackName: 'ผู้ใช้ Apple',
        termsAccepted: termsAccepted,
      );

  /// The answer to [AuthTermsRequired].
  void respondToTerms(bool accepted) {
    final decision = _termsDecision;
    _termsDecision = null;
    if (decision != null && !decision.isCompleted) decision.complete(accepted);
  }

  Future<void> _signInWithProvider(
    Future<UserCredential?> Function() signIn, {
    required String label,
    required String? fallbackName,
    required bool termsAccepted,
  }) async {
    final previous = state;
    _finishingProviderSignIn = true;
    try {
      emit(AuthLoading());
      final credential = await signIn();
      final user = credential?.user;
      if (user == null) {
        // Sheet closed: back to where we were, no error.
        emit(previous is AuthLoading ? Unauthenticated() : previous);
        return;
      }
      if (!await _userRepository.userExists(user.uid)) {
        if (!termsAccepted) {
          final decision = _termsDecision = Completer<bool>();
          emit(AuthTermsRequired());
          if (!await decision.future) {
            // Declined: nothing is kept. The Firebase Auth record the
            // sign-in just created goes too (the sign-in is seconds old, so
            // no re-login is needed to delete it).
            try {
              await user.delete();
            } catch (_) {}
            await _authRepository.signOut();
            emit(Unauthenticated());
            return;
          }
          emit(AuthLoading());
        }
        final now = DateTime.now();
        final displayName = user.displayName?.trim() ?? '';
        // Signed in to Firebase but no profile yet: if creating it fails,
        // sign out again rather than leave an account the app can't load.
        await _userRepository
            .createUser(UserModel(
          uid: user.uid,
          email: user.email ?? '',
          name: displayName.isNotEmpty
              ? displayName
              : fallbackName ?? (user.email ?? '').split('@').first,
          bio: '',
          tel: '',
          role: 'user',
          status: 'active',
          profileImgUrl: user.photoURL ?? '',
          coinsBalance: 1000,
          isEmailVerified: true,
          isPhoneVerified: false,
          createdAt: now,
          updatedAt: now,
          faculty: '',
          academicYear: '',
          isStudent: false,
        ))
            .catchError((Object e) async {
          await _authRepository.signOut();
          throw e;
        });
      }
      _finishingProviderSignIn = false;
      emit(Authenticated(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(switch (e.code) {
        'account-exists-with-different-credential' =>
          'อีเมลนี้สมัครไว้ด้วยวิธีอื่น กรุณาเข้าสู่ระบบด้วยวิธีที่เคยใช้',
        'user-disabled' =>
          'บัญชีนี้ถูกระงับการใช้งานถาวร หากคิดว่าเป็นความผิดพลาด กรุณาติดต่อผู้ดูแลระบบ',
        'network-request-failed' =>
          'ไม่สามารถเชื่อมต่ออินเทอร์เน็ตได้ กรุณาตรวจสอบการเชื่อมต่อ',
        _ => 'เข้าสู่ระบบด้วย $label ไม่สำเร็จ (${e.code})',
      }));
      emit(Unauthenticated());
    } on GoogleSignInException catch (e) {
      emit(AuthError('เข้าสู่ระบบด้วย Google ไม่สำเร็จ (${e.code.name})'));
      emit(Unauthenticated());
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
      emit(Unauthenticated());
    } finally {
      _finishingProviderSignIn = false;
      _termsDecision = null;
    }
  }

  Future<void> signOut() async {
    try {
      emit(AuthLoading());
      await _authRepository.signOut();
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  // close() answers a pending terms question with "no", and the sign-in
  // still finishing after that must not emit into a closed cubit.
  @override
  void emit(AuthState state) {
    if (!isClosed) super.emit(state);
  }

  @override
  Future<void> close() {
    respondToTerms(false);
    _authSubscription?.cancel();
    return super.close();
  }
}
