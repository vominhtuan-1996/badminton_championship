import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../network/dio_client.dart';

final getIt = GetIt.instance;

void setupDependencies() {
  // Network
  getIt.registerSingleton<DioClient>(DioClient());

  // Secure Storage
  const secureStorage = FlutterSecureStorage();
  getIt.registerSingleton<FlutterSecureStorage>(secureStorage);

  // Data Sources
  getIt.registerSingleton<AuthRemoteDatasource>(
    AuthRemoteDatasource(getIt<DioClient>().dio),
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
