import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  // ── Session persistence ───────────────────────────────────────────────────
  Future<void> _saveUserSession(UserEntity user) async {
    await Future.wait([
      secureStorage.write(key: AppConstants.tokenKey,        value: user.token),
      secureStorage.write(key: AppConstants.userIdKey,       value: user.id),
      secureStorage.write(key: AppConstants.userEmailKey,    value: user.email),
      if (user.refreshToken != null)
        secureStorage.write(key: AppConstants.refreshTokenKey, value: user.refreshToken!),
      if (user.name != null)
        secureStorage.write(key: AppConstants.userNameKey,   value: user.name!),
      if (user.provider != null)
        secureStorage.write(key: AppConstants.userProviderKey, value: user.provider!),
    ]);
  }

  Future<void> _clearUserSession() async {
    await Future.wait([
      secureStorage.delete(key: AppConstants.tokenKey),
      secureStorage.delete(key: AppConstants.refreshTokenKey),
      secureStorage.delete(key: AppConstants.userIdKey),
      secureStorage.delete(key: AppConstants.userEmailKey),
      secureStorage.delete(key: AppConstants.userNameKey),
      secureStorage.delete(key: AppConstants.userProviderKey),
    ]);
  }

  // ── Sign Up ───────────────────────────────────────────────────────────────
  @override
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    await remoteDatasource.signUp(
      email: email,
      password: password,
      displayName: displayName,
    );
  }

  // ── OTP Verification ─────────────────────────────────────────────────────
  @override
  Future<UserEntity> verifyOtp({
    required String email,
    required String token,
  }) async {
    final response = await remoteDatasource.verifyOtp(email: email, token: token);
    final user = response.toEntity();
    await _saveUserSession(user);
    await _upsertUserToDb();
    return user;
  }

  @override
  Future<void> resendOtp({required String email}) async {
    await remoteDatasource.resendOtp(email: email);
  }

  // ── Login flows ───────────────────────────────────────────────────────────
  @override
  Future<UserEntity> login({required String email, required String password}) async {
    final response = await remoteDatasource.login(email: email, password: password);
    final user = response.toEntity();
    await _saveUserSession(user);
    await _upsertUserToDb();
    return user;
  }

  @override
  Future<UserEntity> signInWithGoogle() async {
    final response = await remoteDatasource.signInWithGoogle();
    final user = response.toEntity();
    await _saveUserSession(user);
    await _upsertUserToDb();
    return user;
  }

  @override
  Future<UserEntity> signInWithApple() async {
    final response = await remoteDatasource.signInWithApple();
    final user = response.toEntity();
    await _saveUserSession(user);
    await _upsertUserToDb();
    return user;
  }

  // ── Logout ────────────────────────────────────────────────────────────────
  @override
  Future<void> logout() async {
    try {
      await remoteDatasource.logout();
    } catch (_) {}
    await _clearUserSession();
  }

  // ── Get current user (with token refresh if expired) ─────────────────────
  @override
  Future<UserEntity?> getCurrentUser() async {
    try {
      // Ưu tiên dùng Supabase session (tự refresh khi hết hạn)
      final session = _safeCurrentSession();
      if (session != null) {
        final user = session.user;
        final meta = user.userMetadata ?? {};
        final entity = UserEntity(
          id:           user.id,
          email:        user.email ?? '',
          token:        session.accessToken,
          refreshToken: session.refreshToken,
          name: meta['full_name'] as String? ?? meta['name'] as String?,
          avatarUrl: meta['avatar_url'] as String? ?? meta['picture'] as String?,
          provider: user.appMetadata['provider'] as String?,
        );
        // Đồng bộ lại storage
        await _saveUserSession(entity);
        return entity;
      }

      // Fallback: đọc từ secure storage
      final token   = await secureStorage.read(key: AppConstants.tokenKey);
      final id      = await secureStorage.read(key: AppConstants.userIdKey);
      final email   = await secureStorage.read(key: AppConstants.userEmailKey);
      if (token == null || id == null || email == null) return null;

      // Kiểm tra token còn hạn không (JWT expiry 8h)
      if (_isTokenExpired(token)) {
        await _clearUserSession();
        return null;
      }

      return UserEntity(
        id:           id,
        email:        email,
        token:        token,
        refreshToken: await secureStorage.read(key: AppConstants.refreshTokenKey),
        name:         await secureStorage.read(key: AppConstants.userNameKey),
        provider:     await secureStorage.read(key: AppConstants.userProviderKey),
      );
    } catch (_) {
      return null;
    }
  }

  // ── Upsert user vào public.user sau mỗi lần login ────────────────────────
  Future<void> _upsertUserToDb() async {
    try {
      await Supabase.instance.client.rpc('upsert_current_user');
    } catch (_) {
      // Không block login nếu RPC lỗi
    }
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Session? _safeCurrentSession() {
    try {
      return Supabase.instance.client.auth.currentSession;
    } catch (_) {
      return null;
    }
  }

  /// Decode JWT payload và kiểm tra `exp` claim
  bool _isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      // Base64url decode payload
      var payload = parts[1];
      payload += '=' * ((4 - payload.length % 4) % 4);
      final decoded = String.fromCharCodes(
        Uri.parse('data:;base64,$payload').data!.contentAsBytes(),
      );

      final exp = RegExp(r'"exp":(\d+)').firstMatch(decoded)?.group(1);
      if (exp == null) return false;

      final expTime = DateTime.fromMillisecondsSinceEpoch(int.parse(exp) * 1000);
      // Coi là expired nếu còn < 5 phút
      return DateTime.now().isAfter(expTime.subtract(const Duration(minutes: 5)));
    } catch (_) {
      return false;
    }
  }
}
