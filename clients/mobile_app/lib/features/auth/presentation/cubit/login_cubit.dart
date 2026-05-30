import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../../core/exceptions/oauth_redirect_exception.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/login_usecase.dart';
import 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginUsecase loginUsecase;
  StreamSubscription<AuthState>? _authSub;

  LoginCubit(this.loginUsecase) : super(const LoginInitial()) {
    _subscribeToWebAuthState();
  }

  // ── Web: lắng nghe Supabase session sau OAuth redirect ───────────────────
  void _subscribeToWebAuthState() {
    if (!kIsWeb) return;
    try {
      _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
        if (data.event == AuthChangeEvent.signedIn && data.session != null) {
          final s = data.session!;
          final meta = s.user.userMetadata ?? {};

          // Upsert user vào public.user
          try {
            await Supabase.instance.client.rpc('upsert_current_user');
          } catch (_) {}

          emit(LoginSuccess(UserEntity(
            id: s.user.id,
            email: s.user.email ?? '',
            token: s.accessToken,
            refreshToken: s.refreshToken,
            name: meta['full_name'] as String? ?? meta['name'] as String?,
            avatarUrl: meta['avatar_url'] as String? ?? meta['picture'] as String?,
            provider: s.user.appMetadata['provider'] as String? ?? 'google',
          )));
        }
      });
    } catch (_) {
      // Supabase chưa initialize (placeholder mode) — bỏ qua
    }
  }

  // ── Email / Password ─────────────────────────────────────────────────────
  Future<void> login(String email, String password) async {
    emit(const LoginLoading());
    try {
      final user = await loginUsecase(email: email, password: password);
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginFailure(_friendlyError(e)));
    }
  }

  // ── Google ───────────────────────────────────────────────────────────────
  Future<void> signInWithGoogle() async {
    emit(const LoginLoading());
    try {
      final user = await loginUsecase.signInWithGoogle();
      emit(LoginSuccess(user));
    } on OAuthRedirectException {
      // Web: browser đang redirect sang Google.
      // Giữ LoginLoading — onAuthStateChange sẽ emit LoginSuccess khi quay lại.
    } catch (e) {
      emit(LoginFailure(_friendlyError(e)));
    }
  }

  // ── Apple ────────────────────────────────────────────────────────────────
  Future<void> signInWithApple() async {
    emit(const LoginLoading());
    try {
      final user = await loginUsecase.signInWithApple();
      emit(LoginSuccess(user));
    } catch (e) {
      emit(LoginFailure(_friendlyError(e)));
    }
  }

  void reset() => emit(const LoginInitial());

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }

  // ── Helper: thông báo lỗi thân thiện ─────────────────────────────────────
  String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('cancelled') || msg.contains('huỷ')) {
      return 'Đã huỷ đăng nhập.';
    }
    if (msg.contains('network') || msg.contains('SocketException')) {
      return 'Không có kết nối mạng. Vui lòng thử lại.';
    }
    if (msg.contains('invalid_grant') || msg.contains('Invalid login')) {
      return 'Email hoặc mật khẩu không đúng.';
    }
    if (msg.contains('Email not confirmed')) {
      return 'Email chưa được xác nhận. Kiểm tra hộp thư.';
    }
    return 'Đăng nhập thất bại. Vui lòng thử lại.';
  }
}
