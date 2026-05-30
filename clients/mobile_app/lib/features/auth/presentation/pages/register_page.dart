import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';
import '../widgets/register_form.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterState>(
      listener: (context, state) {
        if (state is RegisterSuccess) {
          context.go(
            '${AppConstants.verifyOtpRoute}?email=${Uri.encodeComponent(state.email)}',
          );
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.of(context).background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return constraints.maxWidth >= 768
                ? _WideLayout()
                : const _MobileLayout();
          },
        ),
      ),
    );
  }

}

// ─── Wide layout ──────────────────────────────────────────────────────────────
class _WideLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _BrandPanel()),
        Expanded(child: _AuthPanel(wide: true)),
      ],
    );
  }
}

// ─── Mobile layout ────────────────────────────────────────────────────────────
class _MobileLayout extends StatelessWidget {
  const _MobileLayout();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _BrandPanel(compact: true),
        Expanded(child: _AuthPanel(wide: false)),
      ],
    );
  }
}

// ─── Brand panel ──────────────────────────────────────────────────────────────
class _BrandPanel extends StatelessWidget {
  final bool compact;
  const _BrandPanel({this.compact = false});

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Container(
        color: AppPalette.ink900,
        padding: EdgeInsets.only(
          top: MediaQuery.of(context).padding.top + AppSpacing.s5,
          bottom: AppSpacing.s6,
          left: AppSpacing.s5,
          right: AppSpacing.s5,
        ),
        child: Row(
          children: [_crest(), const SizedBox(width: 12), _brandText()],
        ),
      );
    }

    return Container(
      color: AppPalette.ink900,
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [_crest(), const SizedBox(width: 12), _brandText()]),
          const Spacer(),
          RichText(
            text: TextSpan(
              style: GoogleFonts.bebasNeue(
                fontSize: 80,
                height: 0.92,
                color: AppPalette.cream100,
              ),
              children: const [
                TextSpan(text: 'Tham gia\ncùng '),
                TextSpan(text: 'chúng tôi.', style: TextStyle(color: AppPalette.lime500)),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
          Text(
            'Tạo tài khoản miễn phí để theo dõi cầu thủ, nhận thông báo trận đấu và lưu vé của bạn.',
            style: TextStyle(
              fontSize: 15,
              height: 1.55,
              color: AppPalette.cream100.withValues(alpha: 0.7),
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          const Spacer(),
          // Benefits list
          ...[
            ('🏸', 'Theo dõi 128 cầu thủ từ 32 quốc gia'),
            ('🎫', 'Lưu vé điện tử, nhận QR code'),
            ('🔔', 'Thông báo kết quả trực tiếp'),
          ].map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s3),
              child: Row(
                children: [
                  Text(item.$1, style: const TextStyle(fontSize: 16)),
                  const SizedBox(width: AppSpacing.s3),
                  Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppPalette.cream100.withValues(alpha: 0.75),
                      fontFamily: GoogleFonts.inter().fontFamily,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s8),
        ],
      ),
    );
  }

  Widget _crest() => Container(
        width: 34, height: 34,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: Alignment(-0.4, -0.4),
            radius: 1,
            stops: [0.38, 0.39],
            colors: [AppPalette.lime500, AppPalette.ink900],
          ),
        ),
        foregroundDecoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppPalette.lime500),
        ),
      );

  Widget _brandText() => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'OPEN SMASH',
            style: GoogleFonts.bebasNeue(
              fontSize: 20,
              letterSpacing: 0.06 * 20,
              color: AppPalette.cream100,
            ),
          ),
          Text(
            'GIẢI VÔ ĐỊCH QUỐC TẾ · MMXXVI',
            style: GoogleFonts.jetBrainsMono(
              fontSize: 9.5,
              letterSpacing: 0.22 * 9.5,
              color: AppPalette.cream100.withValues(alpha: 0.55),
            ),
          ),
        ],
      );
}

// ─── Auth panel ───────────────────────────────────────────────────────────────
class _AuthPanel extends StatelessWidget {
  final bool wide;
  const _AuthPanel({required this.wide});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      color: colors.background,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          wide ? AppSpacing.s12 : AppSpacing.s5,
          wide ? AppSpacing.s12 : AppSpacing.s6,
          wide ? AppSpacing.s12 : AppSpacing.s5,
          wide ? AppSpacing.s12 : (bottom + AppSpacing.s8),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // "Đã có tài khoản?"
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Đã có tài khoản?',
                        style: TextStyle(fontSize: 13, color: colors.textSecondary)),
                    GestureDetector(
                      onTap: () => context.go(AppConstants.loginRoute),
                      child: Text(
                        'Đăng nhập →',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: colors.textLink,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),

                Text(
                  'Tạo tài khoản\nmới',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.022 * 32,
                    height: 1.1,
                    color: colors.textPrimary,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  'Miễn phí. Không cần thẻ tín dụng.',
                  style: TextStyle(fontSize: 15, height: 1.45, color: colors.textSecondary),
                ),
                const SizedBox(height: 28),

                const RegisterForm(),

                const SizedBox(height: AppSpacing.s6),
                Text(
                  'Bằng cách tạo tài khoản, bạn đồng ý với Điều khoản dịch vụ và Chính sách quyền riêng tư.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, height: 1.55, color: colors.textTertiary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
