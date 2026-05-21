import 'package:flutter_secure_storage/flutter_secure_storage.dart';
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

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final response = await remoteDatasource.login(email: email, password: password);
    await secureStorage.write(key: 'token', value: response.token);
    await secureStorage.write(key: 'user_id', value: response.id);
    await secureStorage.write(key: 'user_email', value: response.email);
    return response.toEntity();
  }

  @override
  Future<void> logout() async {
    await remoteDatasource.logout();
    await secureStorage.delete(key: 'token');
    await secureStorage.delete(key: 'user_id');
    await secureStorage.delete(key: 'user_email');
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      final token = await secureStorage.read(key: 'token');
      final id = await secureStorage.read(key: 'user_id');
      final email = await secureStorage.read(key: 'user_email');

      if (token == null || id == null || email == null) return null;

      return UserEntity(id: id, email: email, token: token);
    } catch (e) {
      return null;
    }
  }
}
