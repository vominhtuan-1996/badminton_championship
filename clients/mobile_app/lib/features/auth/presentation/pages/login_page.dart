import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';
import '../widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          context.go(AppConstants.homeRoute);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.of(context).background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 768;
            return isWide
                ? _WideLayout(maxWidth: constraints.maxWidth)
                : const _MobileLayout();
          },
        ),
      ),
    );
  }
}

// ─── Wide / desktop: brand left + auth right ─────────────────────────────────
class _WideLayout extends StatelessWidget {
  final double maxWidth;
  const _WideLayout({required this.maxWidth});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _BrandPanel(wide: true)),
        Expanded(
          child: _AuthPanel(wide: true),
        ),
      ],
    );
  }
}

// ─── Mobile: compact brand strip top + auth below ────────────────────────────
class _MobileLayout extends StatelessWidget {
  const _MobileLayout();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _BrandPanel(wide: false),
        Expanded(child: _AuthPanel(wide: false)),
      ],
    );
  }
}

// ─── Brand panel (dark navy, lime accent) ─────────────────────────────────────
class _BrandPanel extends StatefulWidget {
  final bool wide;
  const _BrandPanel({required this.wide});

  @override
  State<_BrandPanel> createState() => _BrandPanelState();
}

class _BrandPanelState extends State<_BrandPanel> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  Timer? _countdownTimer;
  Duration _timeToEvent = const Duration(days: 17, hours: 6, minutes: 24);

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _timeToEvent.inSeconds > 0) {
        setState(() => _timeToEvent -= const Duration(seconds: 1));
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.wide ? _buildWide() : _buildCompact();
  }

  Widget _buildWide() {
    return Container(
      color: AppPalette.ink900,
      padding: const EdgeInsets.all(AppSpacing.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BrandLogo(),
          const Spacer(),
          _buildShuttle(),
          const Spacer(),
          _buildHeadline(),
          const SizedBox(height: AppSpacing.s4),
          _buildLede(),
          const Spacer(),
          _buildCountdown(),
        ],
      ),
    );
  }

  Widget _buildCompact() {
    return Container(
      color: AppPalette.ink900,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + AppSpacing.s5,
        bottom: AppSpacing.s6,
        left: AppSpacing.s5,
        right: AppSpacing.s5,
      ),
      child: Row(
        children: [
          _BrandLogo(),
          const Spacer(),
          _buildSmallShuttle(),
        ],
      ),
    );
  }

  Widget _buildHeadline() {
    return RichText(
      text: TextSpan(
        style: GoogleFonts.bebasNeue(
          fontSize: 80,
          height: 0.92,
          letterSpacing: 0.01 * 80,
          color: AppPalette.cream100,
        ),
        children: const [
          TextSpan(text: 'Vào trận.\nSẵn sàng. '),
          TextSpan(
            text: 'Đập.',
            style: TextStyle(color: AppPalette.lime500),
          ),
        ],
      ),
    );
  }

  Widget _buildLede() {
    return Text(
      'Đăng nhập để theo dõi cầu thủ yêu thích, lưu vé vào ví điện tử và nhận thông báo trận đấu trong suốt 7 ngày tại Hà Nội.',
      style: TextStyle(
        fontSize: 15,
        height: 1.55,
        color: AppPalette.cream100.withValues(alpha: 0.7),
        fontFamily: GoogleFonts.inter().fontFamily,
      ),
    );
  }

  // ignore: unused_element
  Widget _buildTag() {
    return Row(
      children: [
        AnimatedBuilder(
          animation: _pulseController,
          builder: (_, __) => Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppPalette.lime500,
              boxShadow: [
                BoxShadow(
                  color: AppPalette.lime500.withValues(alpha: 0.18 + 0.22 * _pulseController.value),
                  blurRadius: 0,
                  spreadRadius: 4 + 5 * _pulseController.value,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'VÉ · NHÁNH ĐẤU · TRỰC TIẾP',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 11,
            letterSpacing: 0.16 * 11,
            color: AppPalette.cream100.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }

  Widget _buildCountdown() {
    final days = _timeToEvent.inDays;
    final hours = _timeToEvent.inHours.remainder(24);
    final minutes = _timeToEvent.inMinutes.remainder(60);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'THÀNH LẬP 2009 · KỲ XVII',
          style: GoogleFonts.jetBrainsMono(
            fontSize: 10.5,
            letterSpacing: 0.14 * 10.5,
            color: AppPalette.cream100.withValues(alpha: 0.5),
          ),
        ),
        Row(
          children: [
            _CountdownUnit(value: days.toString().padLeft(2, '0'), label: 'Ngày'),
            const SizedBox(width: AppSpacing.s4),
            _CountdownUnit(value: hours.toString().padLeft(2, '0'), label: 'Giờ'),
            const SizedBox(width: AppSpacing.s4),
            _CountdownUnit(value: minutes.toString().padLeft(2, '0'), label: 'Phút'),
          ],
        ),
      ],
    );
  }

  Widget _buildShuttle() {
    return Align(
      alignment: Alignment.centerRight,
      child: Transform.rotate(
        angle: -0.21, // -12 degrees
        child: const _ShuttlecockIcon(size: 240),
      ),
    );
  }

  Widget _buildSmallShuttle() {
    return Transform.rotate(
      angle: -0.21,
      child: const _ShuttlecockIcon(size: 52),
    );
  }
}

class _CountdownUnit extends StatelessWidget {
  final String value;
  final String label;
  const _CountdownUnit({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: GoogleFonts.bebasNeue(
            fontSize: 28,
            color: AppPalette.cream100,
            height: 1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.jetBrainsMono(
            fontSize: 9,
            letterSpacing: 0.14 * 9,
            color: AppPalette.cream100.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}

// ─── Brand logo row ───────────────────────────────────────────────────────────
class _BrandLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Crest: lime circle with ink interior
        Container(
          width: 34,
          height: 34,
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
            border: Border.all(color: AppPalette.lime500, width: 1),
          ),
        ),
        const SizedBox(width: 12),
        Column(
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
        ),
      ],
    );
  }
}

// ─── Geometric shuttlecock ────────────────────────────────────────────────────
class _ShuttlecockIcon extends StatelessWidget {
  final double size;
  const _ShuttlecockIcon({required this.size});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 1.1),
      painter: _ShuttlecockPainter(),
    );
  }
}

class _ShuttlecockPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = AppPalette.cream100.withValues(alpha: 0.88);

    // Skirt (inverted triangle)
    final skirt = Path()
      ..moveTo(w * 0.5, h * 0.04)
      ..lineTo(w * 0.0, h * 0.65)
      ..lineTo(w * 1.0, h * 0.65)
      ..close();
    canvas.drawPath(skirt, paint);

    // Head (circle)
    canvas.drawCircle(Offset(w * 0.5, h * 0.78), w * 0.22, paint);

    // Feather lines
    final featherPaint = Paint()
      ..color = AppPalette.ink900.withValues(alpha: 0.18)
      ..strokeWidth = w * 0.012
      ..style = PaintingStyle.stroke;

    final angles = [-0.45, -0.23, 0.0, 0.23, 0.45];
    for (final angle in angles) {
      canvas.save();
      canvas.translate(w * 0.5, h * 0.65);
      canvas.rotate(angle);
      canvas.drawLine(
        Offset(0, 0),
        Offset(0, -h * 0.62),
        featherPaint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
                // "Lần đầu?"
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Lần đầu đến với Open Smash?',
                      style: TextStyle(fontSize: 13, color: colors.textSecondary),
                    ),
                    GestureDetector(
                      onTap: () => context.go(AppConstants.registerRoute),
                      child: Text(
                        'Tạo tài khoản →',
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

                // Title
                Text(
                  'Đăng nhập vào\ntài khoản',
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
                  'Dùng đăng nhập một lần (SSO), hoặc email và mật khẩu của bạn.',
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.45,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 28),

                // Login form with SSO
                const LoginForm(),

                const SizedBox(height: AppSpacing.s6),

                // Footer
                Text(
                  'Bằng cách đăng nhập, bạn đồng ý với Điều khoản dịch vụ và Chính sách quyền riêng tư của chúng tôi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.55,
                    color: colors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppSpacing.s4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _FooterLink('Điều khoản', colors),
                    const SizedBox(width: AppSpacing.s4),
                    _FooterLink('Quyền riêng tư', colors),
                    const SizedBox(width: AppSpacing.s4),
                    _FooterLink('Hỗ trợ', colors),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String text;
  final AppColors colors;
  const _FooterLink(this.text, this.colors);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12.5,
          color: colors.textSecondary,
          decoration: TextDecoration.underline,
          decorationColor: colors.borderDefault,
        ),
      ),
    );
  }
}

