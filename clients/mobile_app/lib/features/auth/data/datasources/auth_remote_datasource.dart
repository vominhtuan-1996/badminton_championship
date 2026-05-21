import 'package:dio/dio.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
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

  Future<LoginResponseModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final request = LoginRequestModel(email: email, password: password);
      final response = await dio.post(
        '/api/auth/login',
        data: request.toJson(),
      );

      return LoginResponseModel.fromJson(response.data as Map<String, dynamic>);
    } catch (e) {
      rethrow;
    }
  }

  Future<LoginResponseModel> signInWithGoogle() async {
    try {
      // Trigger Google Sign-In
      final googleUser = await googleSignIn.signIn();
      if (googleUser == null) {
        throw Exception('Google sign-in cancelled');
      }

      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw Exception('Failed to get Google ID token');
      }

      // Authenticate with Supabase using Google ID token
      final response = await supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      // Get session data
      final session = response.session;
      final user = response.user;

      if (session == null || user == null) {
        throw Exception('Failed to authenticate with Supabase');
      }

      // Convert to LoginResponseModel
      final userMetadata = user.userMetadata ?? {};
      return LoginResponseModel(
        id: user.id,
        email: user.email ?? '',
        token: session.accessToken,
        refreshToken: session.refreshToken,
        name: userMetadata['full_name'] as String?,
        avatarUrl: userMetadata['avatar_url'] as String?,
        provider: 'google',
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      await supabase.auth.signOut();
      await googleSignIn.signOut();
      await dio.post('/api/auth/logout');
    } catch (e) {
      rethrow;
    }
  }
}
