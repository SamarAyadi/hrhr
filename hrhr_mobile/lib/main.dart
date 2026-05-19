import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'core/networking/dio_client.dart';
import 'core/services/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/workshots/data/repositories/feed_repository_impl.dart';
import 'features/workshots/presentation/bloc/feed_bloc.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/settings/presentation/cubit/settings_state.dart';
import 'features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'routes/app_router.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Initialise local storage ──────────────────────────────────────────
  await StorageService().init();

  // ── Restore bearer token to Dio if a session already exists ──────────
  // This allows DioClient to attach the token on all requests immediately,
  // without waiting for GetCurrentUserRequested to complete.
  final storedToken = StorageService().accessToken;
  if (storedToken != null && storedToken.isNotEmpty) {
    DioClient().setAuthToken(storedToken);
  }

  // ── Lock to portrait ──────────────────────────────────────────────────
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // ── Status bar style ──────────────────────────────────────────────────
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark, // Android
      statusBarBrightness: Brightness.light, // iOS
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const HrhrApp());
}

class HrhrApp extends StatelessWidget {
  const HrhrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      // Design frame from Figma (375 × 812 = iPhone 13 base)
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider<AuthBloc>(
              create: (_) => AuthBloc(repository: AuthRepositoryImpl()),
            ),
            // Phase 6: FeedBloc drives the WorkShots feed via the real API.
            // It is provided at app level so it survives tab switches and
            // is accessible from WorkShotsFeedScreen and any future sub-routes.
            BlocProvider<FeedBloc>(
              create: (_) => FeedBloc(repository: FeedRepositoryImpl()),
            ),
            // Phase 12: SettingsCubit — loaded once at startup so language
            // and theme mode persist across the session.
            BlocProvider<SettingsCubit>(
              create: (_) => SettingsCubit()..load(),
            ),
            // Phase 15: OnboardingCubit — lightweight, provided globally so
            // LanguageSelectionScreen and AccountTypeScreen share the same
            // instance without extra router plumbing.
            BlocProvider<OnboardingCubit>(
              create: (_) => OnboardingCubit(),
            ),
          ],
          // BlocBuilder makes MaterialApp.router re-theme whenever the user
          // changes App Mode in SettingsScreen.
          child: BlocBuilder<SettingsCubit, SettingsState>(
            buildWhen: (prev, next) {
              if (prev is SettingsLoaded && next is SettingsLoaded) {
                return prev.themeMode != next.themeMode;
              }
              return prev.runtimeType != next.runtimeType;
            },
            builder: (context, settingsState) {
              final themeMode = settingsState is SettingsLoaded
                  ? settingsState.themeMode
                  : ThemeMode.system;

              return MaterialApp.router(
                title: 'HRHR',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.light,
                darkTheme: AppTheme.dark,
                themeMode: themeMode,
                routerConfig: appRouter,
              );
            },
          ),
        );
      },
    );
  }
}
