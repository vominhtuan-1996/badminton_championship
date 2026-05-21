import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../network/dio_client.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Secure Storage
  const secureStorage = FlutterSecureStorage();
  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  // Network - must pass secureStorage for auth interceptor
  getIt.registerSingleton<DioClient>(DioClient(secureStorage));

  // Supabase Client
  getIt.registerSingleton<SupabaseClient>(Supabase.instance.client);

  // Google Sign In
  getIt.registerSingleton<GoogleSignIn>(
    GoogleSignIn(
      scopes: ['email', 'profile'],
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

  // Cubits
  getIt.registerFactory<LoginCubit>(
    () => LoginCubit(getIt<LoginUsecase>()),
  );
}
