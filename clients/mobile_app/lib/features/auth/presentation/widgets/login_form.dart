import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _emailHasFocus = false;
  bool _passwordHasFocus = false;

  @override
  void initState() {
    super.initState();
    _emailFocus.addListener(() => setState(() => _emailHasFocus = _emailFocus.hasFocus));
    _passwordFocus.addListener(() => setState(() => _passwordHasFocus = _passwordFocus.hasFocus));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  bool get _canSubmit =>
      _emailController.text.isNotEmpty && _passwordController.text.length >= 6;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LoginCubit, LoginState>(
      builder: (context, state) {
        final isLoading = state is LoginLoading;
        final colors = AppColors.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── SSO buttons ─────────────────────────────────────────────────
            _SsoButton(
              label: 'Đăng nhập bằng Apple',
              icon: _appleSvg,
              style: _SsoStyle.apple,
              loading: isLoading,
              onPressed: () => context.read<LoginCubit>().signInWithApple(),
            ),
            const SizedBox(height: AppSpacing.s2 + 2),
            _SsoButton(
              label: 'Đăng nhập bằng Google',
              icon: _googleSvg,
              style: _SsoStyle.google,
              loading: isLoading,
              onPressed: () => context.read<LoginCubit>().signInWithGoogle(),
            ),
            const SizedBox(height: AppSpacing.s2 + 2),
            _SsoButton(
              label: 'Đăng nhập bằng Microsoft',
              icon: _microsoftSvg,
              style: _SsoStyle.microsoft,
              loading: isLoading,
              onPressed: () {},
            ),

            // ── Divider ──────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s6),
              child: Row(
                children: [
                  Expanded(child: Divider(color: colors.borderSubtle, thickness: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
                    child: Text(
                      'HOẶC ĐĂNG NHẬP BẰNG EMAIL',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10,
                        letterSpacing: 0.1,
                        color: colors.textTertiary,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: colors.borderSubtle, thickness: 1)),
                ],
              ),
            ),

            // ── Email field ──────────────────────────────────────────────────
            _FloatingLabelField(
              controller: _emailController,
              focusNode: _emailFocus,
              hasFocus: _emailHasFocus,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              enabled: !isLoading,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => FocusScope.of(context).requestFocus(_passwordFocus),
            ),
            const SizedBox(height: AppSpacing.s4),

            // ── Password field ───────────────────────────────────────────────
            _FloatingLabelField(
              controller: _passwordController,
              focusNode: _passwordFocus,
              hasFocus: _passwordHasFocus,
              label: 'Mật khẩu',
              obscureText: _obscurePassword,
              enabled: !isLoading,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(context),
              suffix: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 18,
                  color: colors.textTertiary,
                ),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),

            const SizedBox(height: AppSpacing.s3),

            // ── Remember me + Forgot ─────────────────────────────────────────
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => setState(() => _rememberMe = !_rememberMe),
                  child: Row(
                    children: [
                      _Checkbox(checked: _rememberMe, colors: colors),
                      const SizedBox(width: AppSpacing.s2),
                      Text(
                        'Ghi nhớ đăng nhập',
                        style: TextStyle(fontSize: 13.5, color: colors.textSecondary),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {},
                  child: Text(
                    'Quên mật khẩu?',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w500,
                      color: colors.textLink,
                    ),
                  ),
                ),
              ],
            ),

            // ── Error message ────────────────────────────────────────────────
            if (state is LoginFailure) ...[
              const SizedBox(height: AppSpacing.s3),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s3,
                ),
                decoration: BoxDecoration(
                  color: colors.statusDanger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: colors.statusDanger.withValues(alpha: 0.25)),
                ),
                child: Text(
                  state.message,
                  style: TextStyle(fontSize: 13, color: colors.statusDanger),
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.s4 + 4),

            // ── Submit button ────────────────────────────────────────────────
            _SubmitButton(
              loading: isLoading,
              enabled: _canSubmit && !isLoading,
              onPressed: () => _submit(context),
            ),
          ],
        );
      },
    );
  }

  void _submit(BuildContext context) {
    if (!_canSubmit) return;
    context.read<LoginCubit>().login(
          _emailController.text.trim(),
          _passwordController.text,
        );
  }
}

// ─── Floating-label text field ────────────────────────────────────────────────
class _FloatingLabelField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasFocus;
  final String label;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool autocorrect;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  const _FloatingLabelField({
    required this.controller,
    required this.focusNode,
    required this.hasFocus,
    required this.label,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.autocorrect = true,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasValue = controller.text.isNotEmpty;
    final showLabel = hasFocus || hasValue;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: colors.fieldBg,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: hasFocus ? colors.fieldBorderFocus : colors.fieldBorder,
          width: hasFocus ? 1.5 : 1,
        ),
        boxShadow: hasFocus
            ? [BoxShadow(color: colors.fieldBorderFocus.withValues(alpha: 0.15), blurRadius: 0, spreadRadius: 4)]
            : null,
      ),
      height: 54,
      child: Stack(
        children: [
          // Animated floating label
          AnimatedPositioned(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            left: 14,
            top: showLabel ? 6 : 16,
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              style: TextStyle(
                fontSize: showLabel ? 11 : 15,
                color: hasFocus ? colors.fieldBorderFocus : colors.textTertiary,
                height: 1,
              ),
              child: Text(label),
            ),
          ),
          // Input
          Positioned.fill(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: keyboardType,
              obscureText: obscureText,
              autocorrect: autocorrect,
              enabled: enabled,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: TextStyle(
                fontSize: 15,
                color: colors.textPrimary,
                height: 1,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.fromLTRB(
                  14, showLabel ? 20 : 14, suffix != null ? 44 : 14, 6,
                ),
                suffixIcon: suffix,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Checkbox ─────────────────────────────────────────────────────────────────
class _Checkbox extends StatelessWidget {
  final bool checked;
  final AppColors colors;
  const _Checkbox({required this.checked, required this.colors});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: checked ? colors.textLink : colors.backgroundElevated,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(
          color: checked ? colors.textLink : colors.borderDefault,
        ),
      ),
      child: checked
          ? const Icon(Icons.check, size: 12, color: Colors.white)
          : null,
    );
  }
}

// ─── Submit button ────────────────────────────────────────────────────────────
class _SubmitButton extends StatelessWidget {
  final bool loading;
  final bool enabled;
  final VoidCallback onPressed;

  const _SubmitButton({
    required this.loading,
    required this.enabled,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return GestureDetector(
      onTap: enabled ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 50,
        decoration: BoxDecoration(
          color: enabled ? colors.textLink : colors.textDisabled,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  'Đăng nhập',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.01 * 15,
                    color: Colors.white,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
        ),
      ),
    );
  }
}

// ─── SSO Button ───────────────────────────────────────────────────────────────
enum _SsoStyle { apple, google, microsoft }

class _SsoButton extends StatefulWidget {
  final String label;
  final Widget icon;
  final _SsoStyle style;
  final bool loading;
  final VoidCallback onPressed;

  const _SsoButton({
    required this.label,
    required this.icon,
    required this.style,
    required this.loading,
    required this.onPressed,
  });

  @override
  State<_SsoButton> createState() => _SsoButtonState();
}

class _SsoButtonState extends State<_SsoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bg;
    Color fg;
    Color border;

    switch (widget.style) {
      case _SsoStyle.apple:
        bg = isDark ? const Color(0xFF1A1A1A) : Colors.black;
        fg = Colors.white;
        border = isDark ? Colors.white.withValues(alpha: 0.22) : Colors.transparent;
      case _SsoStyle.google:
        bg = isDark ? const Color(0xFF1F1F1F) : Colors.white;
        fg = isDark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F);
        border = isDark ? const Color(0xFF3C4043) : const Color(0xFF747775);
      case _SsoStyle.microsoft:
        bg = isDark ? const Color(0xFF1F1F1F) : Colors.white;
        fg = isDark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F);
        border = isDark
            ? Colors.white.withValues(alpha: 0.18)
            : const Color(0xFFD2D2D7);
    }

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        if (!widget.loading) widget.onPressed();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? 0.985 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              widget.icon,
              const SizedBox(width: 10),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.01 * 15,
                  color: fg,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── SVG icons ────────────────────────────────────────────────────────────────
const _appleSvg = _SvgIcon('''
<svg width="16" height="18" viewBox="0 0 16 18" xmlns="http://www.w3.org/2000/svg">
  <path fill="white" d="M13.36 9.55c-.02-2.18 1.78-3.23 1.86-3.28-1.02-1.49-2.6-1.69-3.16-1.72-1.34-.14-2.62.79-3.31.79-.69 0-1.74-.77-2.86-.75-1.47.02-2.83.85-3.59 2.17-1.53 2.65-.39 6.57 1.1 8.73.73 1.06 1.6 2.24 2.74 2.2 1.1-.04 1.51-.71 2.84-.71 1.32 0 1.7.71 2.86.69 1.18-.02 1.93-1.07 2.65-2.13.84-1.22 1.18-2.41 1.2-2.47-.03-.01-2.3-.88-2.33-3.52zM11.18 3.16c.6-.73 1.01-1.74.9-2.74-.87.04-1.93.58-2.55 1.3-.55.64-1.04 1.68-.91 2.66.97.08 1.96-.49 2.56-1.22z"/>
</svg>
''');

const _googleSvg = _GoogleIcon();
const _microsoftSvg = _MicrosoftIcon();

class _SvgIcon extends StatelessWidget {
  // ignore: unused_field
  final String _svgString;
  const _SvgIcon(this._svgString);

  @override
  Widget build(BuildContext context) {
    // Apple icon — white on black
    return const Icon(Icons.apple, color: Colors.white, size: 20);
  }
}

class _GoogleIcon extends StatelessWidget {
  const _GoogleIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Blue segment
    final blue = Paint()..color = const Color(0xFF4285F4);
    final path1 = Path()
      ..moveTo(w, h * 0.51)
      ..lineTo(w, h * 0.31)
      ..lineTo(w * 0.5, h * 0.31)
      ..lineTo(w * 0.5, h * 0.5)
      ..lineTo(w * 0.77, h * 0.5)
      ..arcToPoint(Offset(w, h * 0.51), radius: Radius.circular(w));
    canvas.drawPath(path1, blue);

    // Green
    canvas.drawArc(
      Rect.fromLTWH(0, 0, w, h),
      0.35,
      1.05,
      true,
      Paint()..color = const Color(0xFF34A853),
    );
    // Yellow
    canvas.drawArc(
      Rect.fromLTWH(0, 0, w, h),
      1.4,
      1.0,
      true,
      Paint()..color = const Color(0xFFFBBC05),
    );
    // Red
    canvas.drawArc(
      Rect.fromLTWH(0, 0, w, h),
      2.4,
      1.1,
      true,
      Paint()..color = const Color(0xFFEA4335),
    );

    // Center white circle to create G shape
    canvas.drawCircle(
      Offset(w * 0.5, h * 0.5),
      w * 0.32,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MicrosoftIcon extends StatelessWidget {
  const _MicrosoftIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 18,
      height: 18,
      child: CustomPaint(painter: _MicrosoftLogoPainter()),
    );
  }
}

class _MicrosoftLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final half = size.width / 2 - 1;
    final gap = 2.0;
    final squares = [
      [Offset(0, 0), const Color(0xFFF25022)],
      [Offset(half + gap, 0), const Color(0xFF7FBA00)],
      [Offset(0, half + gap), const Color(0xFF00A4EF)],
      [Offset(half + gap, half + gap), const Color(0xFFFFB900)],
    ];
    for (final sq in squares) {
      canvas.drawRect(
        Rect.fromLTWH((sq[0] as Offset).dx, (sq[0] as Offset).dy, half, half),
        Paint()..color = sq[1] as Color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
