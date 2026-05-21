import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final FlutterSecureStorage secureStorage;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.secureStorage,
  });

  Future<void> _saveUserSession(UserEntity user) async {
    await secureStorage.write(key: AppConstants.tokenKey, value: user.token);
    if (user.refreshToken != null) {
      await secureStorage.write(key: AppConstants.refreshTokenKey, value: user.refreshToken!);
    }
    await secureStorage.write(key: AppConstants.userIdKey, value: user.id);
    await secureStorage.write(key: AppConstants.userEmailKey, value: user.email);
  }

  Future<void> _clearUserSession() async {
    await secureStorage.delete(key: AppConstants.tokenKey);
    await secureStorage.delete(key: AppConstants.refreshTokenKey);
    await secureStorage.delete(key: AppConstants.userIdKey);
    await secureStorage.delete(key: AppConstants.userEmailKey);
  }

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final response = await remoteDatasource.login(email: email, password: password);
    final user = response.toEntity();
    await _saveUserSession(user);
    return user;
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final response = await remoteDatasource.signInWithGoogle();
    final user = response.toEntity();
    await _saveUserSession(user);
    return user;
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDatasource.logout();
    } catch (e) {
      // Continue with local cleanup even if remote logout fails
    }
    await _clearUserSession();
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final token = await secureStorage.read(key: AppConstants.tokenKey);
      final refreshToken = await secureStorage.read(key: AppConstants.refreshTokenKey);
      final id = await secureStorage.read(key: AppConstants.userIdKey);
      final email = await secureStorage.read(key: AppConstants.userEmailKey);

      if (token == null || id == null || email == null) return null;

      return UserEntity(
        id: id,
        email: email,
        token: token,
        refreshToken: refreshToken,
      );
    } catch (e) {
      return null;
    }
  }
}
