import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/exceptions/oauth_redirect_exception.dart';
import '../models/login_request_model.dart';
import '../models/login_response_model.dart';

class AuthRemoteDatasource {
  final Dio dio;
  final SupabaseClient supabase;
  final GoogleSignIn googleSignIn;

  AuthRemoteDatasource({
    required this.dio,
    required this.supabase,
    required this.googleSignIn,
  });

  // ── Sign Up ───────────────────────────────────────────────────────────────
  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final response = await supabase.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': displayName},
      emailRedirectTo: 'http://localhost:3000',
    );
    if (response.user == null) {
      throw Exception('Đăng ký thất bại. Vui lòng thử lại.');
    }
  }

  // ── OTP Verification ─────────────────────────────────────────────────────
  Future<LoginResponseModel> verifyOtp({
    required String email,
    required String token,
  }) async {
    final response = await supabase.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.signup,
    );
    return _sessionToModel(response, provider: 'email');
  }

  Future<void> resendOtp({required String email}) async {
    await supabase.auth.resend(
      type: OtpType.signup,
      email: email,
    );
  }

  // ── Email / Password ──────────────────────────────────────────────────────
  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    final request = LoginRequestModel(email: email, password: password);
    final response = await dio.post('/api/auth/login', data: request.toJson());
    return LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
  }

  // ── Google Sign-In ────────────────────────────────────────────────────────
  Future<LoginResponseModel> signInWithGoogle() async {
    if (kIsWeb) {
      return await _signInWithGoogleWeb();
    }
    return await _signInWithGoogleMobile();
  }

  /// Web: dùng Supabase OAuth redirect — browser điều hướng sang Google,
  /// session trở về qua onAuthStateChange.
  Future<LoginResponseModel> _signInWithGoogleWeb() async {
    await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: 'http://localhost:3000',
    );
    // Browser đang redirect — throw sentinel để cubit biết dừng lại
    throw const OAuthRedirectException();
  }

  /// Mobile (Android / iOS): dùng google_sign_in → idToken → Supabase
  Future<LoginResponseModel> _signInWithGoogleMobile() async {
    final googleUser = await googleSignIn.signIn();
    if (googleUser == null) throw Exception('Đã huỷ đăng nhập Google');

    final googleAuth = await googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) {
      throw Exception(
        'Không lấy được Google ID token. '
        'Kiểm tra serverClientId trong GoogleSignIn.',
      );
    }

    final response = await supabase.auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: googleAuth.accessToken,
    );

    return _sessionToModel(response, provider: 'google');
  }

  // ── Apple Sign-In ─────────────────────────────────────────────────────────
  Future<LoginResponseModel> signInWithApple() async {
    final rawNonce = _generateNonce();
    final nonce = _sha256ofString(rawNonce);

    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
    );

    final idToken = credential.identityToken;
    if (idToken == null) throw Exception('Không lấy được Apple ID token');

    final response = await supabase.auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: rawNonce,
    );

    return _sessionToModel(response, provider: 'apple');
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    if (!kIsWeb) await googleSignIn.signOut();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  LoginResponseModel _sessionToModel(AuthResponse response, {required String provider}) {
    final session = response.session;
    final user = response.user;
    if (session == null || user == null) throw Exception('Xác thực thất bại');

    final meta = user.userMetadata ?? {};
    return LoginResponseModel(
      id: user.id,
      email: user.email ?? '',
      token: session.accessToken,
      refreshToken: session.refreshToken,
      name: meta['full_name'] as String? ?? meta['name'] as String?,
      avatarUrl: meta['avatar_url'] as String? ?? meta['picture'] as String?,
      provider: provider,
    );
  }

  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String _sha256ofString(String input) {
    final bytes = utf8.encode(input);
    return sha256.convert(bytes).toString();
  }
}
