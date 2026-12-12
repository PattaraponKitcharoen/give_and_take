import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/l10n.dart';
import 'cubits/onboarding/onboarding_cubit.dart';
import 'repositories/onboarding_store.dart';
import 'cubits/locale/locale_cubit.dart';
import 'repositories/locale_store.dart';
import 'services/firebase_setup.dart';
import 'screens/main_layout.dart';
import 'screens/login_screen.dart';
import 'services/notification_service.dart';

// Repositories
import 'repositories/report_repository.dart';
import 'repositories/draft_repository.dart';
import 'repositories/location_repository.dart';
import 'cubits/location/location_cubit.dart';
import 'repositories/match_repository.dart';
import 'repositories/auth_repository.dart';
import 'repositories/user_repository.dart';
import 'repositories/listing_repository.dart';
import 'repositories/offer_repository.dart';
import 'repositories/transaction_repository.dart';
import 'repositories/review_repository.dart';
import 'repositories/chat_repository.dart';
import 'repositories/wallet_repository.dart';
import 'repositories/ai_repository.dart';
import 'theme/app_theme.dart';

// Cubits
import 'cubits/auth/auth_cubit.dart';
import 'cubits/auth/auth_state.dart';
import 'cubits/offer/offer_cubit.dart';
import 'cubits/transaction/transaction_cubit.dart';
import 'cubits/review/review_cubit.dart';
import 'cubits/chat/chat_cubit.dart';
import 'cubits/notification/notification_tap_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureFirebase();
  // Emulator runs (integration tests) skip push setup: no APNs/FCM there,
  // and its permission prompt would sit on top of the app under test.
  if (!useFirebaseEmulator) await NotificationService().initNotification();
  final language = await LocaleStore().read();
  runApp(GiveAndTakeApp(initialLanguage: language));
}

class GiveAndTakeApp extends StatelessWidget {
  final String? initialLanguage;

  const GiveAndTakeApp({super.key, this.initialLanguage});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (context) => AuthRepository()),
        RepositoryProvider(create: (context) => UserRepository()),
        RepositoryProvider(create: (context) => ListingRepository()),
        RepositoryProvider(create: (context) => OfferRepository()),
        RepositoryProvider(create: (context) => TransactionRepository()),
        RepositoryProvider(create: (context) => ReviewRepository()),
        RepositoryProvider(create: (context) => ChatRepository()),
        RepositoryProvider(create: (context) => WalletRepository()),
        RepositoryProvider(create: (context) => AiRepository()),
        RepositoryProvider(create: (context) => MatchRepository()),
        RepositoryProvider(create: (context) => LocationRepository()),
        RepositoryProvider(create: (context) => ReportRepository()),
        RepositoryProvider(create: (context) => DraftRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => LocaleCubit(
              store: LocaleStore(),
              userRepository: context.read<UserRepository>(),
              initialCode: initialLanguage,
            ),
          ),
          // Which first-time guides this account has seen on this device.
          BlocProvider(
            create: (context) => OnboardingCubit(store: OnboardingStore()),
          ),
          BlocProvider(
            create: (context) => AuthCubit(
              authRepository: context.read<AuthRepository>(),
              userRepository: context.read<UserRepository>(),
            ),
          ),
          // Not lazy: a notification tapped on the login screen still has
          // to be caught, and opened once MainLayout is up.
          BlocProvider(
            lazy: false,
            create: (context) => NotificationTapCubit(
              taps: NotificationService.taps,
              launchTarget: NotificationService.takeLaunchTarget(),
            ),
          ),
          // App-wide: the user's coarse position, used by Home (distance
          // sorting) and when posting/editing a listing (pickup point).
          BlocProvider(
            create: (context) => LocationCubit(
              locationRepository: context.read<LocationRepository>(),
              userRepository: context.read<UserRepository>(),
              authRepository: context.read<AuthRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => OfferCubit(
              offerRepository: context.read<OfferRepository>(),
              userRepository: context.read<UserRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => TransactionCubit(
              repository: context.read<TransactionRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => ReviewCubit(
              repository: context.read<ReviewRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => ChatCubit(
              repository: context.read<ChatRepository>(),
            ),
          ),
        ],
        child: BlocListener<AuthCubit, AuthState>(
          listenWhen: (a, b) =>
              b is Authenticated &&
              (a is! Authenticated || a.user.uid != b.user.uid),
          listener: (context, state) {
            final uid = (state as Authenticated).user.uid;
            context.read<LocaleCubit>().syncWithAccount(uid);
            context.read<OnboardingCubit>().load(uid);
          },
          child: BlocBuilder<LocaleCubit, Locale>(
            builder: (context, locale) => MaterialApp(
              title: 'Give & Take',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              locale: locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              // The only place that picks Login vs MainLayout: screens never
              // push either, they just pop back to this route.
              home: BlocBuilder<AuthCubit, AuthState>(
                // Spinner only for the first auth check. Later AuthLoading
                // (Google sign-in, sign-out) keeps the current screen, so
                // LoginScreen stays mounted and can show its own error.
                // AuthTermsRequired is answered on top of the current screen.
                buildWhen: (previous, current) =>
                    (current is! AuthLoading || previous is AuthInitial) &&
                    current is! AuthTermsRequired,
                builder: (context, state) {
                  if (state is AuthLoading || state is AuthInitial) {
                    return const Scaffold(
                      body: Center(
                        child:
                            CircularProgressIndicator(color: AppColors.primary),
                      ),
                    );
                  }

                  if (state is Authenticated) {
                    return const MainLayout();
                  }

                  return const LoginScreen();
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
