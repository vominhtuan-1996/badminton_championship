import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/theme/app_theme.dart';
import 'core/config/flavor_config.dart';
import 'core/constants/app_constants.dart';
import 'core/di/injection_container.dart';
import 'features/auth/presentation/cubit/login_cubit.dart';
import 'features/auth/presentation/cubit/register_cubit.dart';
import 'features/auth/presentation/cubit/verify_otp_cubit.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/register_page.dart';
import 'features/auth/presentation/pages/verify_otp_page.dart';
import 'features/home/presentation/pages/home_page.dart';
import 'features/match/presentation/cubit/match_entry_cubit.dart';
import 'features/match/presentation/pages/match_entry_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _initSupabase();
  FlavorConfig.setup(Flavor.development);
  setupDependencies();
  runApp(const MyApp());
}

Future<void> _initSupabase() async {
  if (AppConstants.supabaseUrl.contains('your-project') ||
      AppConstants.supabaseAnonKey.contains('your-anon-key')) {
    debugPrint('[Supabase] WARNING: placeholder credentials — auth disabled.');
    return;
  }
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LoginCubit>(create: (_) => getIt<LoginCubit>()),
        BlocProvider<RegisterCubit>(create: (_) => getIt<RegisterCubit>()),
        BlocProvider<VerifyOtpCubit>(create: (_) => getIt<VerifyOtpCubit>()),
        BlocProvider<MatchEntryCubit>(create: (_) => getIt<MatchEntryCubit>()),
      ],
      child: MaterialApp.router(
        title: FlavorConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.system,
        routerConfig: _router,
      ),
    );
  }
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', redirect: (_, __) => AppConstants.loginRoute),
    GoRoute(
      path: AppConstants.loginRoute,
      builder: (_, __) => const LoginPage(),
    ),
    GoRoute(
      path: AppConstants.registerRoute,
      builder: (_, __) => const RegisterPage(),
    ),
    GoRoute(
      path: AppConstants.verifyOtpRoute,
      builder: (_, state) => VerifyOtpPage(
        email: state.uri.queryParameters['email'] ?? '',
      ),
    ),
    GoRoute(
      path: AppConstants.homeRoute,
      builder: (_, __) => const HomePage(),
    ),
    GoRoute(
      path: AppConstants.matchNewRoute,
      builder: (_, __) => const MatchEntryPage(),
    ),
  ],
);
