import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/app_constants.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/sign_up_usecase.dart';
import '../../features/auth/domain/usecases/verify_otp_usecase.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/auth/presentation/cubit/verify_otp_cubit.dart';
import '../network/dio_client.dart';
import '../../features/match/data/datasources/match_remote_datasource.dart';
import '../../features/match/data/repositories/match_repository_impl.dart';
import '../../features/match/domain/repositories/match_repository.dart';
import '../../features/match/domain/usecases/create_match_usecase.dart';
import '../../features/match/domain/usecases/get_courts_usecase.dart';
import '../../features/match/domain/usecases/get_players_usecase.dart';
import '../../features/match/presentation/cubit/match_entry_cubit.dart';

final getIt = GetIt.instance;

SupabaseClient _safeSupabaseClient() {
  try {
    return Supabase.instance.client;
  } catch (_) {
    // Supabase.initialize() was skipped (placeholder credentials) — create stub client
    return SupabaseClient(
      'https://placeholder.supabase.co',
      'placeholder-anon-key',
    );
  }
}

void setupDependencies() {
  // Secure Storage
  const secureStorage = FlutterSecureStorage();
  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  // Network - must pass secureStorage for auth interceptor
  getIt.registerSingleton<DioClient>(DioClient(secureStorage));

  // Supabase Client — fallback to direct client when Supabase.initialize() was skipped
  final supabaseClient = _safeSupabaseClient();
  getIt.registerSingleton<SupabaseClient>(supabaseClient);

  // Google Sign In
  // Web  : dùng clientId (serverClientId bị cấm trên web)
  // Mobile: dùng serverClientId để lấy idToken verify bởi Supabase
  getIt.registerSingleton<GoogleSignIn>(
    GoogleSignIn(
      scopes: ['email', 'profile'],
      clientId: kIsWeb ? AppConstants.googleWebClientId : null,
      serverClientId: kIsWeb ? null : AppConstants.googleWebClientId,
    ),
  );

  // Data Sources
  getIt.registerSingleton<AuthRemoteDatasource>(
    AuthRemoteDatasource(
      dio: getIt<DioClient>().dio,
      supabase: getIt<SupabaseClient>(),
      googleSignIn: getIt<GoogleSignIn>(),
    ),
  );

  // Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      remoteDatasource: getIt<AuthRemoteDatasource>(),
      secureStorage: getIt<FlutterSecureStorage>(),
    ),
  );

  // Use Cases
  getIt.registerSingleton<LoginUsecase>(
    LoginUsecase(getIt<AuthRepository>()),
  );
  getIt.registerSingleton<SignUpUsecase>(
    SignUpUsecase(getIt<AuthRepository>()),
  );
  getIt.registerSingleton<VerifyOtpUsecase>(
    VerifyOtpUsecase(getIt<AuthRepository>()),
  );

  // Cubits
  getIt.registerFactory<LoginCubit>(
    () => LoginCubit(getIt<LoginUsecase>()),
  );
  getIt.registerFactory<RegisterCubit>(
    () => RegisterCubit(getIt<SignUpUsecase>()),
  );
  getIt.registerFactory<VerifyOtpCubit>(
    () => VerifyOtpCubit(getIt<VerifyOtpUsecase>()),
  );

  // ─── Match feature ───────────────────────────────────────
  getIt.registerSingleton<MatchRemoteDatasource>(
    MatchRemoteDatasource(supabase: getIt<SupabaseClient>()),
  );
  getIt.registerSingleton<MatchRepository>(
    MatchRepositoryImpl(remoteDatasource: getIt<MatchRemoteDatasource>()),
  );
  getIt.registerSingleton<GetPlayersUsecase>(
    GetPlayersUsecase(getIt<MatchRepository>()),
  );
  getIt.registerSingleton<GetCourtsUsecase>(
    GetCourtsUsecase(getIt<MatchRepository>()),
  );
  getIt.registerSingleton<CreateMatchUsecase>(
    CreateMatchUsecase(getIt<MatchRepository>()),
  );
  getIt.registerFactory<MatchEntryCubit>(
    () => MatchEntryCubit(
      getPlayers: getIt<GetPlayersUsecase>(),
      getCourts: getIt<GetCourtsUsecase>(),
      createMatch: getIt<CreateMatchUsecase>(),
    ),
  );
}
