import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_radius.dart';
import '../../../../app/theme/app_spacing.dart';
import '../cubit/register_cubit.dart';
import '../cubit/register_state.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _nameController     = TextEditingController();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController  = TextEditingController();

  final _nameFocus     = FocusNode();
  final _emailFocus    = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus  = FocusNode();

  bool _nameFocused     = false;
  bool _emailFocused    = false;
  bool _passwordFocused = false;
  bool _confirmFocused  = false;

  // Theo dõi field đã blur ít nhất 1 lần → show lỗi ngay khi rời field
  bool _nameTouched     = false;
  bool _emailTouched    = false;
  bool _passwordTouched = false;
  bool _confirmTouched  = false;

  bool _obscurePassword = true;
  bool _obscureConfirm  = true;
  bool _agreeTerms      = false;

  // true sau lần bấm submit đầu tiên → hiện tất cả lỗi
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _nameFocus.addListener(() {
      setState(() {
        _nameFocused = _nameFocus.hasFocus;
        if (!_nameFocus.hasFocus) _nameTouched = true;
      });
    });
    _emailFocus.addListener(() {
      setState(() {
        _emailFocused = _emailFocus.hasFocus;
        if (!_emailFocus.hasFocus) _emailTouched = true;
      });
    });
    _passwordFocus.addListener(() {
      setState(() {
        _passwordFocused = _passwordFocus.hasFocus;
        if (!_passwordFocus.hasFocus) _passwordTouched = true;
      });
    });
    _confirmFocus.addListener(() {
      setState(() {
        _confirmFocused = _confirmFocus.hasFocus;
        if (!_confirmFocus.hasFocus) _confirmTouched = true;
      });
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  // ── Validation (hiện khi field đã touched hoặc đã submit) ─────────────────
  bool get _showNameError     => _submitted || _nameTouched;
  bool get _showEmailError    => _submitted || _emailTouched;
  bool get _showPasswordError => _submitted || _passwordTouched;
  bool get _showConfirmError  => _submitted || _confirmTouched;

  String? get _nameError {
    if (!_showNameError) return null;
    final v = _nameController.text.trim();
    if (v.isEmpty)   return 'Vui lòng nhập tên hiển thị';
    if (v.length < 2) return 'Tên phải có ít nhất 2 ký tự';
    return null;
  }

  String? get _emailError {
    if (!_showEmailError) return null;
    final v = _emailController.text.trim();
    if (v.isEmpty) return 'Vui lòng nhập email';
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) return 'Địa chỉ email không hợp lệ';
    return null;
  }

  String? get _passwordError {
    if (!_showPasswordError) return null;
    if (_passwordController.text.isEmpty)   return 'Vui lòng nhập mật khẩu';
    if (_passwordController.text.length < 6) return 'Mật khẩu phải có ít nhất 6 ký tự';
    return null;
  }

  String? get _confirmError {
    if (!_showConfirmError) return null;
    if (_confirmController.text.isEmpty) return 'Vui lòng xác nhận mật khẩu';
    if (_confirmController.text != _passwordController.text) return 'Mật khẩu xác nhận không khớp';
    return null;
  }

  bool get _canSubmit =>
      _nameController.text.trim().length >= 2 &&
      _emailController.text.trim().isNotEmpty &&
      _passwordController.text.length >= 6 &&
      _confirmController.text == _passwordController.text &&
      _agreeTerms;

  void _submit(BuildContext context) {
    setState(() {
      _submitted      = true;
      _nameTouched    = true;
      _emailTouched   = true;
      _passwordTouched = true;
      _confirmTouched  = true;
    });
    if (!_canSubmit) return;
    context.read<RegisterCubit>().register(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          displayName: _nameController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final isLoading = state is RegisterLoading;
        final colors    = AppColors.of(context);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // ── Tên hiển thị ───────────────────────────────────────────────
            _LabeledField(
              title: 'Tên hiển thị',
              hint: 'VD: Nguyễn Văn A',
              controller: _nameController,
              focusNode: _nameFocus,
              hasFocus: _nameFocused,
              keyboardType: TextInputType.name,
              enabled: !isLoading,
              errorText: _nameError,
              helperText: 'Tên này sẽ hiển thị công khai trên bảng xếp hạng.',
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => FocusScope.of(context).requestFocus(_emailFocus),
            ),
            const SizedBox(height: AppSpacing.s4),

            // ── Email ──────────────────────────────────────────────────────
            _LabeledField(
              title: 'Địa chỉ email',
              hint: 'example@email.com',
              controller: _emailController,
              focusNode: _emailFocus,
              hasFocus: _emailFocused,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              enabled: !isLoading,
              errorText: _emailError,
              helperText: 'Chúng tôi sẽ gửi link xác nhận đến email này.',
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => FocusScope.of(context).requestFocus(_passwordFocus),
            ),
            const SizedBox(height: AppSpacing.s4),

            // ── Mật khẩu ──────────────────────────────────────────────────
            _LabeledField(
              title: 'Mật khẩu',
              hint: 'Tối thiểu 6 ký tự',
              controller: _passwordController,
              focusNode: _passwordFocus,
              hasFocus: _passwordFocused,
              obscureText: _obscurePassword,
              enabled: !isLoading,
              errorText: _passwordError,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => FocusScope.of(context).requestFocus(_confirmFocus),
              suffix: _EyeToggle(
                obscure: _obscurePassword,
                onTap: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),

            // ── Password strength ──────────────────────────────────────────
            if (_passwordController.text.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.s2),
              _PasswordStrength(password: _passwordController.text),
            ],
            const SizedBox(height: AppSpacing.s4),

            // ── Xác nhận mật khẩu ─────────────────────────────────────────
            _LabeledField(
              title: 'Xác nhận mật khẩu',
              hint: 'Nhập lại mật khẩu',
              controller: _confirmController,
              focusNode: _confirmFocus,
              hasFocus: _confirmFocused,
              obscureText: _obscureConfirm,
              enabled: !isLoading,
              errorText: _confirmError,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _submit(context),
              suffix: _EyeToggle(
                obscure: _obscureConfirm,
                onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),

            // ── Terms checkbox ─────────────────────────────────────────────
            GestureDetector(
              onTap: () => setState(() => _agreeTerms = !_agreeTerms),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Checkbox(checked: _agreeTerms, colors: colors),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.textSecondary,
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(text: 'Tôi đồng ý với '),
                          TextSpan(
                            text: 'Điều khoản dịch vụ',
                            style: TextStyle(
                              color: colors.textLink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const TextSpan(text: ' và '),
                          TextSpan(
                            text: 'Chính sách quyền riêng tư',
                            style: TextStyle(
                              color: colors.textLink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Lỗi khi chưa tick terms
            if (_submitted && !_agreeTerms) ...[
              const SizedBox(height: AppSpacing.s1),
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.s1),
                child: Text(
                  'Bạn cần đồng ý với điều khoản để tiếp tục',
                  style: TextStyle(fontSize: 12, color: colors.statusDanger),
                ),
              ),
            ],

            // ── API error (từ Supabase) ────────────────────────────────────
            if (state is RegisterFailure) ...[
              const SizedBox(height: AppSpacing.s3),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s3,
                ),
                decoration: BoxDecoration(
                  color: colors.statusDanger.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: colors.statusDanger.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        Icons.error_outline_rounded,
                        size: 16,
                        color: colors.statusDanger,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        state.message,
                        style: TextStyle(
                          fontSize: 13,
                          color: colors.statusDanger,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: AppSpacing.s5),

            // ── Submit ─────────────────────────────────────────────────────
            _SubmitButton(
              label: 'Tạo tài khoản',
              loading: isLoading,
              enabled: !isLoading,
              onPressed: () => _submit(context),
            ),
          ],
        );
      },
    );
  }
}

// ─── Labeled field: title trên + input + error dưới ──────────────────────────
class _LabeledField extends StatelessWidget {
  final String title;
  final String hint;
  final String? helperText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasFocus;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool autocorrect;
  final bool enabled;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;

  const _LabeledField({
    required this.title,
    required this.hint,
    required this.controller,
    required this.focusNode,
    required this.hasFocus,
    this.helperText,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.autocorrect = true,
    this.enabled = true,
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
  });

  @override
  Widget build(BuildContext context) {
    final colors   = AppColors.of(context);
    final hasError = errorText != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Title label ────────────────────────────────────────────────────
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: hasError ? colors.statusDanger : colors.textPrimary,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
              TextSpan(
                text: '  *',
                style: TextStyle(
                  fontSize: 12,
                  color: colors.statusDanger,
                  fontFamily: GoogleFonts.inter().fontFamily,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.s2),

        // ── Input field ────────────────────────────────────────────────────
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: enabled ? colors.fieldBg : colors.backgroundSunken,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: hasError
                  ? colors.statusDanger
                  : hasFocus
                      ? colors.fieldBorderFocus
                      : colors.fieldBorder,
              width: hasFocus ? 1.5 : 1,
            ),
            boxShadow: hasFocus && !hasError
                ? [
                    BoxShadow(
                      color: colors.fieldBorderFocus.withValues(alpha: 0.15),
                      blurRadius: 0,
                      spreadRadius: 4,
                    )
                  ]
                : null,
          ),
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
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                fontSize: 15,
                color: colors.textTertiary,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: suffix != null ? 0 : AppSpacing.s4,
              ),
              suffixIcon: suffix,
              constraints: const BoxConstraints(minHeight: 50),
            ),
          ),
        ),

        // ── Error / Helper text ────────────────────────────────────────────
        if (hasError) ...[
          const SizedBox(height: AppSpacing.s1),
          Row(
            children: [
              Icon(Icons.info_outline_rounded, size: 13, color: colors.statusDanger),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  errorText!,
                  style: TextStyle(fontSize: 12, color: colors.statusDanger, height: 1.4),
                ),
              ),
            ],
          ),
        ] else if (helperText != null && hasFocus) ...[
          const SizedBox(height: AppSpacing.s1),
          Text(
            helperText!,
            style: TextStyle(fontSize: 12, color: colors.textTertiary, height: 1.4),
          ),
        ],
      ],
    );
  }
}

// ─── Eye toggle ───────────────────────────────────────────────────────────────
class _EyeToggle extends StatelessWidget {
  final bool obscure;
  final VoidCallback onTap;
  const _EyeToggle({required this.obscure, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(
        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 18,
        color: AppColors.of(context).textTertiary,
      ),
      onPressed: onTap,
    );
  }
}

// ─── Password strength ────────────────────────────────────────────────────────
class _PasswordStrength extends StatelessWidget {
  final String password;
  const _PasswordStrength({required this.password});

  int get _score {
    int s = 0;
    if (password.length >= 6)                            s++;
    if (password.length >= 10)                           s++;
    if (RegExp(r'[A-Z]').hasMatch(password))             s++;
    if (RegExp(r'[0-9]').hasMatch(password))             s++;
    if (RegExp(r'[!@#\$%^&*()_+\-=\[\]{}]').hasMatch(password)) s++;
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final score  = _score;

    final (label, color) = switch (score) {
      1 => ('Rất yếu',    colors.statusDanger),
      2 => ('Yếu',        colors.statusDanger),
      3 => ('Trung bình', colors.statusWarning),
      4 => ('Mạnh',       colors.statusSuccess),
      5 => ('Rất mạnh',   colors.statusSuccess),
      _ => ('',           colors.borderSubtle),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(5, (i) => Expanded(
            child: Container(
              height: 3,
              margin: EdgeInsets.only(right: i < 4 ? 3 : 0),
              decoration: BoxDecoration(
                color: i < score ? color : colors.borderSubtle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          )),
        ),
        if (score > 0) ...[
          const SizedBox(height: 4),
          Text(
            'Độ mạnh: $label',
            style: TextStyle(fontSize: 11.5, color: color),
          ),
        ],
      ],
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
      width: 18, height: 18,
      margin: const EdgeInsets.only(top: 2),
      decoration: BoxDecoration(
        color: checked ? colors.textLink : colors.backgroundElevated,
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: checked ? colors.textLink : colors.borderDefault),
      ),
      child: checked
          ? const Icon(Icons.check, size: 12, color: Colors.white)
          : null,
    );
  }
}

// ─── Submit button ────────────────────────────────────────────────────────────
class _SubmitButton extends StatelessWidget {
  final String label;
  final bool loading;
  final bool enabled;
  final VoidCallback onPressed;

  const _SubmitButton({
    required this.label,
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
          color: enabled ? colors.accent : colors.textDisabled,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Center(
          child: loading
              ? const SizedBox(
                  width: 20, height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF0B1220),
                  ),
                )
              : Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppPalette.ink900,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
        ),
      ),
    );
  }
}
