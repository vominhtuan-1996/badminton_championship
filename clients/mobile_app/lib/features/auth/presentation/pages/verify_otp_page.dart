import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../cubit/verify_otp_cubit.dart';
import '../cubit/verify_otp_state.dart';

class VerifyOtpPage extends StatefulWidget {
  final String email;
  const VerifyOtpPage({super.key, required this.email});

  @override
  State<VerifyOtpPage> createState() => _VerifyOtpPageState();
}

class _VerifyOtpPageState extends State<VerifyOtpPage> {
  // 6 controllers + focus nodes
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  // Countdown resend (60 giây)
  int _countdown = 60;
  Timer? _timer;
  bool _canResend = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    for (final c in _controllers) { c.dispose(); }
    for (final f in _focusNodes) { f.dispose(); }
    _timer?.cancel();
    super.dispose();
  }

  void _startCountdown() {
    _canResend = false;
    _countdown = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() {
        if (_countdown > 0) {
          _countdown--;
        } else {
          _canResend = true;
          t.cancel();
        }
      });
    });
  }

  String get _otp => _controllers.map((c) => c.text).join();
  bool get _otpComplete => _otp.length == 6;

  void _onDigitChanged(int index, String value) {
    // Handle paste: value có nhiều hơn 1 ký tự
    if (value.length > 1) {
      _handlePaste(value);
      return;
    }
    if (value.isEmpty) {
      if (index > 0) _focusNodes[index - 1].requestFocus();
      setState(() {});
      return;
    }
    // Nhập 1 ký tự → focus next
    if (index < 5) _focusNodes[index + 1].requestFocus();
    // Auto submit khi nhập đủ 6 số
    setState(() {});
    if (_otpComplete) {
      _focusNodes[index].unfocus();
      _submit(context);
    }
  }

  void _handlePaste(String text) {
    final digits = text.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 6) {
      for (int i = 0; i < 6; i++) { _controllers[i].text = digits[i]; }
      _focusNodes[5].requestFocus();
      setState(() {});
      if (_otpComplete) _submit(context);
    }
  }

  void _submit(BuildContext context) {
    if (!_otpComplete) return;
    context.read<VerifyOtpCubit>().verify(
          email: widget.email,
          token: _otp,
        );
  }

  void _clearOtp() {
    for (final c in _controllers) c.clear();
    _focusNodes[0].requestFocus();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<VerifyOtpCubit, VerifyOtpState>(
      listener: (context, state) {
        if (state is VerifyOtpSuccess) {
          context.go(AppConstants.homeRoute);
        }
        if (state is ResendOtpSuccess) {
          _startCountdown();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Đã gửi lại mã OTP đến ${widget.email}'),
              backgroundColor: AppColors.of(context).statusSuccess,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        if (state is VerifyOtpFailure) {
          _clearOtp();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.of(context).background,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s6,
                vertical: AppSpacing.s8,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: _buildContent(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final colors = AppColors.of(context);

    return BlocBuilder<VerifyOtpCubit, VerifyOtpState>(
      builder: (context, state) {
        final isLoading = state is VerifyOtpLoading;
        final isResending = state is ResendOtpLoading;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            // ── Icon ────────────────────────────────────────────────────────
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppPalette.ink900,
                shape: BoxShape.circle,
                border: Border.all(color: AppPalette.lime500, width: 2),
              ),
              child: const Icon(Icons.mark_email_unread_outlined,
                  size: 32, color: AppPalette.lime500),
            ),
            const SizedBox(height: AppSpacing.s6),

            // ── Title ────────────────────────────────────────────────────────
            Text(
              'Xác nhận email',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.02 * 28,
                color: colors.textPrimary,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  height: 1.55,
                  color: colors.textSecondary,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
                children: [
                  const TextSpan(text: 'Nhập mã 6 chữ số đã được gửi đến\n'),
                  TextSpan(
                    text: widget.email,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s8),

            // ── 6-digit OTP input ───────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (i) => _OtpBox(
                controller: _controllers[i],
                focusNode: _focusNodes[i],
                isLoading: isLoading,
                hasError: state is VerifyOtpFailure,
                onChanged: (v) => _onDigitChanged(i, v),
              )),
            ),

            // ── Error message ────────────────────────────────────────────────
            if (state is VerifyOtpFailure) ...[
              const SizedBox(height: AppSpacing.s3),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s3,
                ),
                decoration: BoxDecoration(
                  color: colors.statusDanger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: colors.statusDanger.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline_rounded, size: 15, color: colors.statusDanger),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        state.message,
                        style: TextStyle(fontSize: 13, color: colors.statusDanger),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.s6),

            // ── Verify button ────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 50,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                decoration: BoxDecoration(
                  color: _otpComplete && !isLoading
                      ? AppPalette.lime500
                      : colors.textDisabled,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
                child: TextButton(
                  onPressed: _otpComplete && !isLoading ? () => _submit(context) : null,
                  child: isLoading
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF0B1220),
                          ),
                        )
                      : Text(
                          'Xác nhận',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: _otpComplete
                                ? AppPalette.ink900
                                : colors.textTertiary,
                            fontFamily: GoogleFonts.inter().fontFamily,
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.s6),

            // ── Resend OTP ───────────────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Không nhận được mã? ',
                  style: TextStyle(fontSize: 13, color: colors.textSecondary),
                ),
                if (isResending)
                  SizedBox(
                    width: 14, height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      color: colors.textLink,
                    ),
                  )
                else if (_canResend)
                  GestureDetector(
                    onTap: () => context
                        .read<VerifyOtpCubit>()
                        .resend(email: widget.email),
                    child: Text(
                      'Gửi lại',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.textLink,
                      ),
                    ),
                  )
                else
                  Text(
                    'Gửi lại sau ${_countdown}s',
                    style: TextStyle(fontSize: 13, color: colors.textTertiary),
                  ),
              ],
            ),

            const SizedBox(height: AppSpacing.s4),

            // ── Back to register ─────────────────────────────────────────────
            TextButton(
              onPressed: () => context.go(AppConstants.registerRoute),
              child: Text(
                '← Đổi email đăng ký',
                style: TextStyle(fontSize: 13, color: colors.textSecondary),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ─── Single OTP digit box ─────────────────────────────────────────────────────
class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isLoading;
  final bool hasError;
  final ValueChanged<String> onChanged;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.isLoading,
    required this.hasError,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors    = AppColors.of(context);
    final isFocused = focusNode.hasFocus;
    final filled    = controller.text.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (_, __) => AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 46,
          height: 56,
          decoration: BoxDecoration(
            color: filled
                ? (hasError
                    ? colors.statusDanger.withValues(alpha: 0.08)
                    : colors.accent.withValues(alpha: 0.08))
                : colors.fieldBg,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: hasError
                  ? colors.statusDanger
                  : isFocused
                      ? colors.fieldBorderFocus
                      : filled
                          ? colors.accent
                          : colors.fieldBorder,
              width: isFocused ? 2 : 1.5,
            ),
          ),
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: !isLoading,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6), // cho phép paste 6 số
            ],
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: hasError ? colors.statusDanger : colors.textPrimary,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              counterText: '',
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }
}
