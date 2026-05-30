import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Timer? _cdTimer;
  Duration _remaining = Duration.zero;
  final _eventDate = DateTime(2026, 8, 4, 18, 0);

  @override
  void initState() {
    super.initState();
    _tick();
    _cdTimer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    final now = DateTime.now();
    final diff = _eventDate.difference(now);
    setState(() => _remaining = diff.isNegative ? Duration.zero : diff);
  }

  @override
  void dispose() {
    _cdTimer?.cancel();
    super.dispose();
  }

  String _pad(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.ink900,
      body: SingleChildScrollView(
        child: Column(
          children: [
            _Ticker(),
            _NavBar(onLogin: () => context.go(AppConstants.loginRoute)),
            _HeroSection(remaining: _remaining, pad: _pad),
            _FormatSection(),
            _FeaturedMatchSection(),
            _PlayersSection(),
            _TicketsSection(),
            _SponsorsSection(),
            _FooterSection(),
          ],
        ),
      ),
    );
  }
}

// ─── Ticker ───────────────────────────────────────────────────────────────────
class _Ticker extends StatefulWidget {
  @override
  State<_Ticker> createState() => _TickerState();
}

class _TickerState extends State<_Ticker> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  final _rowKey = GlobalKey();
  double _contentWidth = 3000; // fallback estimate until measured

  static const _items = [
    '● TRỰC TIẾP — TỨ KẾT · NGUYỄN T. MINH 21–18 GẶP HOÀNG N. HẢI',
    'NGÀY 04 / 07 — SÂN TRUNG TÂM',
    'KẾ TIẾP: BÁN KẾT ĐÔI NAM · 19:30',
    '128 CẦU THỦ · 32 QUỐC GIA · 1 NHÀ VÔ ĐỊCH',
    'TỔNG GIẢI THƯỞNG · 1,4 TRIỆU USD',
  ];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 38));
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    final box = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    if (box != null && mounted) {
      // Row has 2 copies — one copy = half total width
      setState(() => _contentWidth = box.size.width / 2);
      _ctrl.repeat();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = GoogleFonts.jetBrainsMono(
      fontSize: 11,
      letterSpacing: 0.14 * 11,
      color: AppPalette.cream100.withValues(alpha: 0.55),
    );

    final singleCopy = _items
        .expand((t) => [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(t, style: style),
              ),
            ])
        .toList();

    return Container(
      height: 34,
      decoration: const BoxDecoration(
        color: AppPalette.ink900,
        border: Border(bottom: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      // ClipRect clips visual overflow without layout warnings
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(-_ctrl.value * _contentWidth, 0),
              child: child,
            );
          },
          // OverflowBox lets Row be as wide as needed — no overflow assertion
          child: OverflowBox(
            maxWidth: double.infinity,
            alignment: Alignment.centerLeft,
            child: Row(
              key: _rowKey,
              mainAxisSize: MainAxisSize.min,
              children: [...singleCopy, ...singleCopy],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Nav Bar ──────────────────────────────────────────────────────────────────
class _NavBar extends StatelessWidget {
  final VoidCallback onLogin;
  const _NavBar({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: wide ? AppSpacing.gutterLg : AppSpacing.gutter,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: AppPalette.ink900.withValues(alpha: 0.92),
        border: const Border(bottom: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Row(
        children: [
          _Brand(),
          if (wide) ...[
            Expanded(
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _NavLinks(),
                ),
              ),
            ),
            _NavRight(onLogin: onLogin),
          ] else ...[
            const Spacer(),
            _NavRight(onLogin: onLogin),
          ],
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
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
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('OPEN SMASH',
              style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 0.04 * 22, color: AppPalette.cream100)),
            Text('GIẢI VÔ ĐỊCH QUỐC TẾ · MMXXVI',
              style: GoogleFonts.jetBrainsMono(
                fontSize: 9.5, letterSpacing: 0.22 * 9.5,
                color: AppPalette.cream100.withValues(alpha: 0.55))),
          ],
        ),
      ],
    );
  }
}

class _NavLinks extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const links = ['Lịch thi đấu', 'Cầu thủ', 'Bảng xếp hạng', 'Địa điểm', 'Xem trực tiếp'];
    final w = MediaQuery.of(context).size.width;
    final gap = w >= 1200 ? 17.0 : w >= 900 ? 10.0 : 6.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: links.map((l) => Padding(
        padding: EdgeInsets.symmetric(horizontal: gap),
        child: Text(l, style: TextStyle(
          fontSize: 13, letterSpacing: 0.04 * 13,
          color: AppPalette.cream100,
          fontFamily: GoogleFonts.inter().fontFamily,
        )),
      )).toList(),
    );
  }
}

class _NavRight extends StatelessWidget {
  final VoidCallback onLogin;
  const _NavRight({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onLogin,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              border: Border.all(color: AppPalette.cream100),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text('Đăng nhập', style: TextStyle(
              fontSize: 12, letterSpacing: 0.06 * 12, color: AppPalette.cream100,
              fontFamily: GoogleFonts.inter().fontFamily,
            )),
          ),
        ),
        const SizedBox(width: 14),
        GestureDetector(
          onTap: () => context.go(AppConstants.matchNewRoute),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              border: Border.all(color: AppPalette.cream100.withValues(alpha: 0.4)),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text('Lên lịch trận', style: TextStyle(
              fontSize: 12, letterSpacing: 0.06 * 12, color: AppPalette.cream100,
              fontFamily: GoogleFonts.inter().fontFamily,
            )),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: AppPalette.lime500,
            border: Border.all(color: AppPalette.lime500),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('Mua vé →', style: TextStyle(
            fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.06 * 12,
            color: AppPalette.ink900, fontFamily: GoogleFonts.inter().fontFamily,
          )),
        ),
      ],
    );
  }
}

// ─── Hero ─────────────────────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  final Duration remaining;
  final String Function(int) pad;
  const _HeroSection({required this.remaining, required this.pad});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    final px = wide ? AppSpacing.gutterLg : AppSpacing.gutter;

    return Container(
      padding: EdgeInsets.fromLTRB(px, 64, px, 48),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(flex: 11, child: _HeroLeft()),
                const SizedBox(width: 48),
                Expanded(flex: 9, child: _HeroRight(remaining: remaining, pad: pad)),
              ],
            )
          : Column(
              children: [
                _HeroLeft(),
                const SizedBox(height: 32),
                _HeroRight(remaining: remaining, pad: pad),
              ],
            ),
    );
  }
}

class _HeroLeft extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final titleSize = (w * 0.112).clamp(64.0, 178.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Eyebrow
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0x2DF3EFE6)),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _PulseDot(),
              const SizedBox(width: 10),
              Text('04 — 10 THÁNG 8 · 2026 · HÀ NỘI',
                style: GoogleFonts.jetBrainsMono(
                  fontSize: 11, letterSpacing: 0.14 * 11,
                  color: AppPalette.cream100.withValues(alpha: 0.55))),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Big title
        RichText(
          text: TextSpan(
            style: GoogleFonts.bebasNeue(fontSize: titleSize, height: 0.86, color: AppPalette.cream100),
            children: [
              const TextSpan(text: 'ĐẬP'),
              TextSpan(text: ' & ', style: TextStyle(
                fontFamily: GoogleFonts.fraunces().fontFamily,
                fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                fontSize: titleSize * 0.42, color: AppPalette.lime500,
              )),
              const TextSpan(text: '\nCẦU', style: TextStyle(color: Color(0xFFD9FF3A))),
              const TextSpan(text: '\n'),
              TextSpan(text: 'VÔ ĐỊCH', style: TextStyle(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 1.5
                  ..color = AppPalette.cream100,
              )),
              TextSpan(text: " '26", style: TextStyle(
                fontFamily: GoogleFonts.fraunces().fontFamily,
                fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                fontSize: titleSize * 0.4, color: AppPalette.cream100,
              )),
            ],
          ),
        ),
        const SizedBox(height: 42),

        // Meta stats
        Container(
          padding: const EdgeInsets.only(top: 22),
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
          ),
          child: Wrap(
            spacing: 36, runSpacing: 16,
            children: const [
              _MetaStat(label: 'Kỳ thứ', value: 'XVII', sub: 'Lần thứ 17'),
              _MetaStat(label: 'Cầu thủ', value: '128', sub: 'Từ 32 quốc gia'),
              _MetaStat(label: 'Tổng giải thưởng', value: '1,4Tr', sub: 'USD · Đơn & đôi'),
              _MetaStat(label: 'Phát sóng', value: '112', sub: 'Quốc gia toàn cầu'),
            ],
          ),
        ),
        const SizedBox(height: 38),

        // CTA row
        Wrap(
          spacing: 14, runSpacing: 10, crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _PrimaryBtn(label: 'Xem trực tiếp →'),
            _GhostBtn(label: 'Xem nhánh đấu đầy đủ'),
            Text('THÀNH LẬP 2009', style: GoogleFonts.jetBrainsMono(
              fontSize: 11, letterSpacing: 0.14 * 11,
              color: AppPalette.cream100.withValues(alpha: 0.55))),
          ],
        ),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
    _anim = Tween<double>(begin: 4, end: 9).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, __) => Container(
        width: 7, height: 7,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppPalette.lime500,
          boxShadow: [BoxShadow(color: AppPalette.lime500.withValues(alpha: 0.18), blurRadius: _anim.value, spreadRadius: _anim.value / 2)],
        ),
      ),
    );
  }
}

class _MetaStat extends StatelessWidget {
  final String label, value, sub;
  const _MetaStat({required this.label, required this.value, required this.sub});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: GoogleFonts.jetBrainsMono(
          fontSize: 11, letterSpacing: 0.14 * 11,
          color: AppPalette.cream100.withValues(alpha: 0.55))),
        const SizedBox(height: 8),
        Text(value, style: GoogleFonts.bebasNeue(fontSize: 34, letterSpacing: 0.02 * 34, color: AppPalette.cream100)),
        Text(sub, style: TextStyle(
          fontSize: 12, letterSpacing: 0.04 * 12,
          color: AppPalette.cream100.withValues(alpha: 0.55),
          fontFamily: GoogleFonts.inter().fontFamily,
        )),
      ],
    );
  }
}

class _PrimaryBtn extends StatelessWidget {
  final String label;
  const _PrimaryBtn({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 18, 38, 18),
      color: AppPalette.lime500,
      child: Text(label, style: GoogleFonts.bebasNeue(
        fontSize: 20, letterSpacing: 0.08 * 20, color: AppPalette.ink900)),
    );
  }
}

class _GhostBtn extends StatelessWidget {
  final String label;
  const _GhostBtn({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(border: Border.all(color: const Color(0x2DF3EFE6))),
      child: Text(label, style: TextStyle(
        fontSize: 13, letterSpacing: 0.05 * 13, color: AppPalette.cream100,
        fontFamily: GoogleFonts.inter().fontFamily,
      )),
    );
  }
}

class _HeroRight extends StatelessWidget {
  final Duration remaining;
  final String Function(int) pad;
  const _HeroRight({required this.remaining, required this.pad});

  @override
  Widget build(BuildContext context) {
    final days = remaining.inDays;
    final hours = remaining.inHours % 24;
    final mins = remaining.inMinutes % 60;
    final secs = remaining.inSeconds % 60;

    return Column(
      children: [
        // Shuttlecock stage
        Container(
          height: 340,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0x2DF3EFE6)),
            gradient: const LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF101A2D), AppPalette.ink900],
            ),
          ),
          child: Stack(
            children: [
              // Grid background
              Positioned.fill(child: CustomPaint(painter: _GridPainter())),
              // Court lines
              Positioned(
                left: 24, right: 24, top: 24, bottom: 24,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: AppPalette.cream100.withValues(alpha: 0.25)),
                  ),
                ),
              ),
              // Motion trail
              Positioned(
                left: 0, bottom: 80,
                child: Transform.rotate(
                  angle: -0.38,
                  child: Container(
                    width: 200, height: 2,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [Colors.transparent, AppPalette.lime500]),
                    ),
                  ),
                ),
              ),
              // Shuttlecock icon
              Positioned(
                right: 30, top: 20,
                child: _ShuttlecockWidget(),
              ),
              // Label
              Positioned(
                left: 24, bottom: 16,
                child: Row(
                  children: [
                    Container(width: 24, height: 1, color: AppPalette.cream100.withValues(alpha: 0.55)),
                    const SizedBox(width: 10),
                    Text('HÌNH 01 — Quỹ đạo · Cú đập 332 km/h',
                      style: GoogleFonts.jetBrainsMono(
                        fontSize: 10, letterSpacing: 0.14 * 10,
                        color: AppPalette.cream100.withValues(alpha: 0.55))),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // Countdown
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0x2DF3EFE6)),
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [AppPalette.lime500.withValues(alpha: 0.06), Colors.transparent],
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lễ khai mạc', style: GoogleFonts.jetBrainsMono(
                      fontSize: 11, letterSpacing: 0.14 * 11, color: AppPalette.lime500)),
                    const SizedBox(height: 6),
                    Text('Sân Trung tâm · 04 tháng 8 · 18:00 ICT',
                      style: GoogleFonts.bebasNeue(fontSize: 20, letterSpacing: 0.04 * 20, color: AppPalette.cream100)),
                  ],
                ),
              ),
              Row(
                children: [
                  _CdCell(num: pad(days), label: 'Ngày'),
                  const SizedBox(width: 14),
                  _CdCell(num: pad(hours), label: 'Giờ'),
                  const SizedBox(width: 14),
                  _CdCell(num: pad(mins), label: 'Phút'),
                  const SizedBox(width: 14),
                  _CdCell(num: pad(secs), label: 'Giây'),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CdCell extends StatelessWidget {
  final String num, label;
  const _CdCell({required this.num, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(num, style: GoogleFonts.bebasNeue(fontSize: 44, height: 1, color: AppPalette.cream100)),
        const SizedBox(height: 6),
        Text(label, style: GoogleFonts.jetBrainsMono(
          fontSize: 9, letterSpacing: 0.16 * 9,
          color: AppPalette.cream100.withValues(alpha: 0.55))),
      ],
    );
  }
}

class _ShuttlecockWidget extends StatefulWidget {
  @override
  State<_ShuttlecockWidget> createState() => _ShuttlecockWidgetState();
}

class _ShuttlecockWidgetState extends State<_ShuttlecockWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat(reverse: true);
    _anim = Tween<double>(begin: 0, end: -12).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (_, child) => Transform.translate(offset: Offset(0, _anim.value), child: child),
      child: CustomPaint(size: const Size(100, 100), painter: _ShuttlePainter()),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x2DF3EFE6)
      ..strokeWidth = 1;
    const step = 34.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShuttlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final creamPaint = Paint()..color = AppPalette.cream100;
    final skirtPaint = Paint()..color = AppPalette.cream100.withValues(alpha: 0.85);
    final featherPaint = Paint()
      ..color = AppPalette.ink900.withValues(alpha: 0.18)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Skirt (cone)
    final skirtPath = Path()
      ..moveTo(size.width * 0.1, size.height * 0.3)
      ..lineTo(size.width * 0.5, size.height * 0.95)
      ..lineTo(size.width * 0.9, size.height * 0.3)
      ..close();
    canvas.drawPath(skirtPath, skirtPaint);

    // Feather lines
    final center = Offset(size.width / 2, size.height * 0.95);
    for (int i = -2; i <= 2; i++) {
      canvas.drawLine(center, Offset(center.dx + i * 12, center.dy - 60), featherPaint);
    }

    // Head (cork)
    canvas.drawCircle(Offset(size.width / 2, size.height * 0.95), 18, creamPaint);
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.95), 18,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.08)
        ..style = PaintingStyle.fill
        ..blendMode = BlendMode.multiply,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Format section ───────────────────────────────────────────────────────────
class _FormatSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    final px = wide ? AppSpacing.gutterLg : AppSpacing.gutter;
    const items = [
      ('N · 01', 'ĐƠN', 'Đơn nam', 'Bảng 64 loại trực tiếp. 3 ván đấu 21 điểm, cách biệt 2 điểm, tối đa 30 điểm.'),
      ('N · 02', 'ĐƠN', 'Đơn nữ', 'Bảng 64 loại trực tiếp. Tám hạt giống hàng đầu được bảo vệ đến vòng 32.'),
      ('N · 03', 'ĐÔI', 'Đôi nam', 'Vòng bảng 4 cặp, hai đội dẫn đầu vào nhánh loại trực tiếp.'),
      ('N · 04', 'ĐÔI', 'Đôi nữ', 'Mỗi đội được quyền yêu cầu Hawk-Eye ba lần mỗi trận.'),
      ('N · 05', 'ĐÔI', 'Đôi nam nữ', 'Ra mắt năm 2014, nội dung có lượng khán giả cao nhất từ 2022.'),
      ('N · 06', 'ĐỘI', 'Cúp các quốc gia', 'Tám quốc gia được mời. Thể thức 5 trận một đêm dưới cuống sân duy nhất.'),
      ('N · 07', 'U-21', 'Giải trẻ mở rộng', 'Bốn cầu thủ dẫn đầu nhận vé wildcard dự giải chính 2027.'),
      ('N · 08', 'GIAO HỮU', 'Đêm huyền thoại', 'Các nhà vô địch cũ tái xuất tối thứ Bảy — quyên góp cho chương trình trẻ.'),
    ];
    final cols = wide ? 4 : 2;

    return Container(
      padding: EdgeInsets.fromLTRB(px, 80, px, 80),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(no: '01', title: 'Thể thức ', titleAccent: '&', titleEnd: ' Nội dung',
            aside: 'Bảy ngày. Năm nội dung. Loại trực tiếp sau vòng bảng — mỗi pha cầu là một quyết định.'),
          const SizedBox(height: 56),
          _SectionBorderGrid(
            cols: cols,
            children: items.map((item) => _FormatCell(
              index: item.$1, tag: item.$2, title: item.$3, desc: item.$4,
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String no, title, titleAccent, titleEnd, aside;
  const _SectionHeader({
    required this.no, required this.title,
    required this.titleAccent, required this.titleEnd,
    required this.aside,
  });

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    final titleSize = (MediaQuery.of(context).size.width * 0.05).clamp(48.0, 82.0);

    return wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(no, style: GoogleFonts.bebasNeue(fontSize: 46, color: AppPalette.lime500, letterSpacing: 0.04 * 46)),
              const SizedBox(width: 36),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: GoogleFonts.bebasNeue(fontSize: titleSize, letterSpacing: 0.01 * titleSize, height: 0.95, color: AppPalette.cream100),
                    children: [
                      TextSpan(text: title),
                      TextSpan(text: titleAccent, style: TextStyle(
                        fontFamily: GoogleFonts.fraunces().fontFamily,
                        fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                        fontSize: titleSize * 0.7, color: AppPalette.lime500,
                      )),
                      TextSpan(text: titleEnd),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 36),
              SizedBox(
                width: 280,
                child: Text(aside, style: TextStyle(
                  fontSize: 13.5, height: 1.6, color: AppPalette.cream100.withValues(alpha: 0.55),
                  fontFamily: GoogleFonts.inter().fontFamily,
                )),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(no, style: GoogleFonts.bebasNeue(fontSize: 40, color: AppPalette.lime500)),
              RichText(
                text: TextSpan(
                  style: GoogleFonts.bebasNeue(fontSize: 52, height: 0.95, color: AppPalette.cream100),
                  children: [
                    TextSpan(text: title),
                    TextSpan(text: titleAccent, style: TextStyle(
                      fontFamily: GoogleFonts.fraunces().fontFamily,
                      fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                      fontSize: 52 * 0.7, color: AppPalette.lime500,
                    )),
                    TextSpan(text: titleEnd),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(aside, style: TextStyle(
                fontSize: 13, height: 1.6, color: AppPalette.cream100.withValues(alpha: 0.55),
                fontFamily: GoogleFonts.inter().fontFamily,
              )),
            ],
          );
  }
}

class _SectionBorderGrid extends StatelessWidget {
  final int cols;
  final List<Widget> children;
  const _SectionBorderGrid({required this.cols, required this.children});

  @override
  Widget build(BuildContext context) {
    final rows = (children.length / cols).ceil();
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Column(
        children: List.generate(rows, (r) {
          final start = r * cols;
          final end = (start + cols).clamp(0, children.length);
          final rowItems = children.sublist(start, end);
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rowItems.asMap().entries.map((e) {
                final isLast = e.key == rowItems.length - 1;
                return Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      border: Border(
                        right: isLast ? BorderSide.none : const BorderSide(color: Color(0x2DF3EFE6)),
                        bottom: const BorderSide(color: Color(0x2DF3EFE6)),
                      ),
                    ),
                    child: e.value,
                  ),
                );
              }).toList(),
            ),
          );
        }),
      ),
    );
  }
}

class _FormatCell extends StatelessWidget {
  final String index, tag, title, desc;
  const _FormatCell({required this.index, required this.tag, required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(26),
      constraints: const BoxConstraints(minHeight: 200),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(index, style: GoogleFonts.jetBrainsMono(
                fontSize: 10, letterSpacing: 0.16 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
              const SizedBox(height: 32),
              Text(title, style: GoogleFonts.bebasNeue(fontSize: 32, letterSpacing: 0.02 * 32, color: AppPalette.cream100)),
              const SizedBox(height: 14),
              Text(desc, style: TextStyle(
                fontSize: 13, height: 1.6, color: AppPalette.cream100.withValues(alpha: 0.55),
                fontFamily: GoogleFonts.inter().fontFamily,
              )),
            ],
          ),
          Positioned(
            top: 0, right: 0,
            child: Text(tag, style: GoogleFonts.jetBrainsMono(
              fontSize: 10, letterSpacing: 0.14 * 10, color: AppPalette.lime500)),
          ),
        ],
      ),
    );
  }
}

// ─── Featured Match ───────────────────────────────────────────────────────────
class _FeaturedMatchSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    final px = wide ? AppSpacing.gutterLg : AppSpacing.gutter;

    return Container(
      padding: EdgeInsets.fromLTRB(px, 80, px, 80),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(no: '02', title: 'Trận đấu ', titleAccent: 'tâm điểm', titleEnd: '',
            aside: 'Màn tái đấu sau bốn năm. Hai tay vợt số một thế giới đứng ở hai phía của một sân cầu.'),
          const SizedBox(height: 18),
          Container(
            padding: EdgeInsets.all(wide ? 42 : 24),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x2DF3EFE6)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0x1AD9FF3A), Colors.transparent],
              ),
            ),
            child: Column(
              children: [
                Container(
                  alignment: Alignment.centerLeft,
                  margin: const EdgeInsets.only(bottom: 24),
                  child: Text('CHUNG KẾT · SÂN TRUNG TÂM · 09 THÁNG 8',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 10, letterSpacing: 0.18 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
                ),
                wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: _PlayerCard(seed: 'HẠT GIỐNG · 01 · VN', name: 'Nguyễn\nTiến Minh', meta: 'Thuận tay phải · 27 tuổi · Hà Nội', titles: '52', wins: '412', h2h: '07', rtl: false)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 30),
                            child: Column(
                              children: [
                                Text('với', style: TextStyle(
                                  fontFamily: GoogleFonts.fraunces().fontFamily,
                                  fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                                  fontSize: 72, color: AppPalette.lime500, height: 1,
                                )),
                                const SizedBox(height: 8),
                                Text('09 THÁNG 8 · 20:00 ICT', style: GoogleFonts.jetBrainsMono(
                                  fontSize: 10, letterSpacing: 0.18 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
                              ],
                            ),
                          ),
                          Expanded(child: _PlayerCard(seed: 'HẠT GIỐNG · 02 · DEN', name: 'Mikkel\nHolst', meta: 'Thuận tay trái · 25 tuổi · Copenhagen', titles: '38', wins: '298', h2h: '06', rtl: true)),
                        ],
                      )
                    : Column(
                        children: [
                          _PlayerCard(seed: 'HẠT GIỐNG · 01 · VN', name: 'Nguyễn\nTiến Minh', meta: 'Thuận tay phải · 27 tuổi · Hà Nội', titles: '52', wins: '412', h2h: '07', rtl: false),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text('với', style: TextStyle(
                              fontFamily: GoogleFonts.fraunces().fontFamily,
                              fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                              fontSize: 56, color: AppPalette.lime500,
                            )),
                          ),
                          _PlayerCard(seed: 'HẠT GIỐNG · 02 · DEN', name: 'Mikkel\nHolst', meta: 'Thuận tay trái · 25 tuổi · Copenhagen', titles: '38', wins: '298', h2h: '06', rtl: false),
                        ],
                      ),
              ],
            ),
          ),
          // Schedule
          const SizedBox(height: 48),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
            ),
            child: Column(
              children: const [
                _ScheduleRow(day: '04', dow: 'Thứ 3 · Th 8', round: 'NGÀY 01', matchup: 'Lễ khai mạc · Vòng bảng bắt đầu', venue: 'Sân Trung tâm · Cung Thể thao', time: '18:00 — 23:00'),
                _ScheduleRow(day: '06', dow: 'Thứ 5 · Th 8', round: 'NGÀY 03', matchup: 'Vòng 32 · Toàn nội dung', venue: 'Sân 1–6', time: '10:00 — 22:00'),
                _ScheduleRow(day: '07', dow: 'Thứ 6 · Th 8', round: 'NGÀY 04', matchup: 'Vòng 16 · Tứ kết đôi nam nữ', venue: 'Sân 1–4', time: '11:00 — 22:30'),
                _ScheduleRow(day: '08', dow: 'Thứ 7 · Th 8', round: 'NGÀY 05', matchup: 'Tứ kết · Đêm huyền thoại', venue: 'Sân Trung tâm', time: '13:00 — 23:00'),
                _ScheduleRow(day: '09', dow: 'Chủ nhật', round: 'NGÀY 06', matchup: 'Bán kết · Đơn & Đôi', venue: 'Sân Trung tâm', time: '14:00 — 22:00'),
                _ScheduleRow(day: '10', dow: 'CHUNG KẾT', round: 'NGÀY 07', matchup: 'Chung kết · Lễ trao cúp', venue: 'Sân Trung tâm · 7.200 chỗ', time: '16:00 — 22:30'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  final String seed, name, meta, titles, wins, h2h;
  final bool rtl;
  const _PlayerCard({required this.seed, required this.name, required this.meta, required this.titles, required this.wins, required this.h2h, required this.rtl});

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: rtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(seed, style: GoogleFonts.jetBrainsMono(fontSize: 11, letterSpacing: 0.16 * 11, color: AppPalette.lime500)),
        const SizedBox(height: 12),
        Text(name, textAlign: rtl ? TextAlign.right : TextAlign.left,
          style: GoogleFonts.bebasNeue(fontSize: 56, letterSpacing: 0.02 * 56, height: 0.9, color: AppPalette.cream100)),
        const SizedBox(height: 10),
        Text(meta, style: TextStyle(fontSize: 13, letterSpacing: 0.04 * 13, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 22,
          children: [
            _PStat(n: titles, l: 'Danh hiệu'),
            _PStat(n: wins, l: 'Trận thắng'),
            _PStat(n: h2h, l: 'Thắng đối đầu'),
          ],
        ),
      ],
    );
    return content;
  }
}

class _PStat extends StatelessWidget {
  final String n, l;
  const _PStat({required this.n, required this.l});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(n, style: GoogleFonts.bebasNeue(fontSize: 28, color: AppPalette.cream100)),
        Text(l, style: GoogleFonts.jetBrainsMono(fontSize: 9.5, letterSpacing: 0.14 * 9.5, color: AppPalette.cream100.withValues(alpha: 0.55))),
      ],
    );
  }
}

class _ScheduleRow extends StatelessWidget {
  final String day, dow, round, matchup, venue, time;
  const _ScheduleRow({required this.day, required this.dow, required this.round, required this.matchup, required this.venue, required this.time});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: wide
          ? Row(
              children: [
                SizedBox(width: 80, child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(day, style: GoogleFonts.bebasNeue(fontSize: 32, height: 1, color: AppPalette.cream100)),
                    Text(dow, style: GoogleFonts.jetBrainsMono(fontSize: 9, letterSpacing: 0.16 * 9, color: AppPalette.cream100.withValues(alpha: 0.55))),
                  ],
                )),
                const SizedBox(width: 22),
                SizedBox(width: 90,
                  child: Text(round, style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: AppPalette.lime500))),
                Expanded(child: Text(matchup, style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 0.02 * 22, color: AppPalette.cream100))),
                SizedBox(width: 180, child: Text(venue, style: TextStyle(fontSize: 13, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily))),
                SizedBox(width: 120, child: Text(time, style: GoogleFonts.jetBrainsMono(fontSize: 11, color: AppPalette.cream100))),
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0x2DF3EFE6)),
                  ),
                  child: const Center(child: Text('→', style: TextStyle(color: AppPalette.cream100, fontSize: 14))),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Text(day, style: GoogleFonts.bebasNeue(fontSize: 28, color: AppPalette.cream100)),
                  const SizedBox(width: 12),
                  Text(dow, style: GoogleFonts.jetBrainsMono(fontSize: 9, color: AppPalette.cream100.withValues(alpha: 0.55))),
                  const Spacer(),
                  Text(round, style: GoogleFonts.jetBrainsMono(fontSize: 10, color: AppPalette.lime500)),
                ]),
                Text(matchup, style: GoogleFonts.bebasNeue(fontSize: 20, color: AppPalette.cream100)),
                Text('$venue · $time', style: TextStyle(fontSize: 12, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily)),
              ],
            ),
    );
  }
}

// ─── Players ──────────────────────────────────────────────────────────────────
class _PlayersSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    final px = wide ? AppSpacing.gutterLg : AppSpacing.gutter;
    const players = [
      ('#01', 'VN', 'Nguyễn\nTiến Minh', 'ĐƠN NAM', '1'),
      ('#02', 'DEN', 'Mikkel\nHolst', 'ĐƠN NAM', '2'),
      ('#03', 'CHN', 'Lín\nWèi', 'ĐƠN NAM', '3'),
      ('#04', 'KOR', 'Kim\nJi-Hoon', 'ĐƠN NAM', '4'),
    ];
    final cols = wide ? 4 : 2;

    return Container(
      padding: EdgeInsets.fromLTRB(px, 80, px, 80),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(no: '03', title: 'Các nhà vô địch ', titleAccent: 'hàng đầu', titleEnd: '',
            aside: '128 cầu thủ. 32 quốc gia. Một chiếc cúp.'),
          const SizedBox(height: 56),
          LayoutBuilder(builder: (context, constraints) {
            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: cols, crossAxisSpacing: 22, mainAxisSpacing: 22, childAspectRatio: 0.8,
              ),
              itemCount: players.length,
              itemBuilder: (_, i) {
                final p = players[i];
                return _PlayerCard2(seed: p.$1, flag: p.$2, name: p.$3, role: p.$4, rank: p.$5);
              },
            );
          }),
        ],
      ),
    );
  }
}

class _PlayerCard2 extends StatelessWidget {
  final String seed, flag, name, role, rank;
  const _PlayerCard2({required this.seed, required this.flag, required this.name, required this.role, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0x2DF3EFE6)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF101A2D), AppPalette.ink900],
        ),
      ),
      child: Stack(
        children: [
          // Hatch pattern
          Positioned.fill(child: CustomPaint(painter: _HatchPainter())),
          // Seed & flag
          Positioned(top: 14, left: 14,
            child: Text(seed, style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: AppPalette.lime500))),
          Positioned(top: 14, right: 14,
            child: Text(flag, style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: AppPalette.cream100.withValues(alpha: 0.55)))),
          // Name & role
          Positioned(left: 14, right: 14, bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: GoogleFonts.bebasNeue(fontSize: 28, letterSpacing: 0.02 * 28, height: 1, color: AppPalette.cream100)),
                const SizedBox(height: 6),
                Text(role, style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
              ],
            ),
          ),
          // Rank
          Positioned(right: 14, bottom: 14,
            child: Text(rank, style: TextStyle(
              fontFamily: GoogleFonts.fraunces().fontFamily,
              fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
              fontSize: 44, color: AppPalette.lime500, height: 1,
            ))),
        ],
      ),
    );
  }
}

class _HatchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x0DF3EFE6)
      ..strokeWidth = 1;
    for (double i = -size.height; i < size.width + size.height; i += 18) {
      canvas.drawLine(Offset(i, 0), Offset(i + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ─── Tickets ──────────────────────────────────────────────────────────────────
class _TicketsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;
    final px = wide ? AppSpacing.gutterLg : AppSpacing.gutter;

    return Container(
      padding: EdgeInsets.fromLTRB(px, 80, px, 80),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(no: '04', title: 'Vé &amp; ', titleAccent: 'Địa điểm', titleEnd: '',
            aside: 'Cung Thể thao Quần ngựa – 7.200 chỗ – ngay trung tâm Hà Nội.'),
          const SizedBox(height: 48),
          wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 11, child: _TicketList()),
                    const SizedBox(width: 48),
                    Expanded(flex: 9, child: _VenueCard()),
                  ],
                )
              : Column(children: [_TicketList(), const SizedBox(height: 32), _VenueCard()]),
        ],
      ),
    );
  }
}

class _TicketList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const tix = [
      (false, 'A', 'Hạng A', 'Đấu trường · Hàng 1–10 · Kèm đồ uống', '1.200.000', 'VND'),
      (true, 'B', 'Hạng B', 'Tầng trên · Hàng 11–25 · Phổ biến nhất', '750.000', 'VND'),
      (false, 'C', 'Hạng C', 'Khu vực đứng · Cổ vũ sôi nổi nhất', '350.000', 'VND'),
    ];

    return Column(
      children: tix.map((t) {
        final featured = t.$1;
        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            border: Border.all(color: featured ? AppPalette.lime500 : const Color(0x2DF3EFE6)),
            color: featured ? AppPalette.lime500.withValues(alpha: 0.04) : Colors.transparent,
          ),
          child: Row(
            children: [
              SizedBox(width: 60, child: Text(t.$2, style: GoogleFonts.bebasNeue(fontSize: 32, color: AppPalette.cream100))),
              const SizedBox(width: 22),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.$3, style: GoogleFonts.bebasNeue(fontSize: 22, letterSpacing: 0.02 * 22, color: AppPalette.cream100)),
                    const SizedBox(height: 4),
                    Text(t.$4, style: TextStyle(fontSize: 12.5, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily)),
                  ],
                ),
              ),
              const SizedBox(width: 22),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(t.$5, style: GoogleFonts.bebasNeue(fontSize: 28, color: AppPalette.lime500)),
                  Text(t.$6, style: TextStyle(fontSize: 11, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily)),
                ],
              ),
              const SizedBox(width: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: featured ? AppPalette.lime500 : Colors.transparent,
                  border: featured ? null : Border.all(color: const Color(0x2DF3EFE6)),
                ),
                child: Text('Mua', style: TextStyle(
                  fontSize: 12, letterSpacing: 0.06 * 12,
                  fontFamily: GoogleFonts.inter().fontFamily,
                  fontWeight: FontWeight.w600,
                  color: featured ? AppPalette.ink900 : AppPalette.cream100,
                )),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _VenueCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0x2DF3EFE6)),
        gradient: LinearGradient(
          begin: Alignment.topRight, end: Alignment.bottomLeft,
          colors: [AppPalette.lime500.withValues(alpha: 0.10), Colors.transparent],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CUNG THỂ THAO\nQUẦN NGỰA', style: GoogleFonts.bebasNeue(fontSize: 42, height: 0.95, letterSpacing: 0.02 * 42, color: AppPalette.cream100)),
          const SizedBox(height: 14),
          Text('Hà Nội, Việt Nam · 7.200 chỗ · Điều hoà trung tâm · 12 sân phụ',
            style: TextStyle(fontSize: 13.5, height: 1.6, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily)),
          const SizedBox(height: 24),
          Row(
            children: [
              _VenueStatCell(n: '7.200', l: 'SỨC CHỨA'),
              const SizedBox(width: 18),
              _VenueStatCell(n: '13', l: 'SÂN ĐẤU'),
              const SizedBox(width: 18),
              _VenueStatCell(n: '1956', l: 'THÀNH LẬP'),
            ],
          ),
          const SizedBox(height: 32),
          // Mini court diagram
          Container(
            height: 140,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x2DF3EFE6)),
              color: AppPalette.ink900,
            ),
            child: Stack(
              children: [
                Positioned(left: 14, right: 14, top: 14, bottom: 14,
                  child: Container(decoration: BoxDecoration(border: Border.all(color: AppPalette.cream100.withValues(alpha: 0.3))))),
                Positioned(left: 14, right: 14, top: 0, bottom: 0,
                  child: Center(child: Container(height: 1, color: AppPalette.cream100.withValues(alpha: 0.3)))),
                Positioned(top: 14, bottom: 14, left: 0, right: 0,
                  child: Center(child: Container(width: 2, color: AppPalette.lime500.withValues(alpha: 0.7)))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VenueStatCell extends StatelessWidget {
  final String n, l;
  const _VenueStatCell({required this.n, required this.l});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x2DF3EFE6)))),
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(n, style: GoogleFonts.bebasNeue(fontSize: 30, color: AppPalette.cream100)),
              Text(l, style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Sponsors ─────────────────────────────────────────────────────────────────
class _SponsorsSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    final px = wide ? AppSpacing.gutterLg : AppSpacing.gutter;
    const sponsors = ['YONEX', 'VICTOR', 'LI-NING', 'BABOLAT', 'HEAD', 'ADIDAS'];

    return Container(
      padding: EdgeInsets.fromLTRB(px, 80, px, 80),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ĐỐI TÁC & NHÀ TÀI TRỢ',
            style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.18 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
          const SizedBox(height: 24),
          Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x2DF3EFE6)), left: BorderSide(color: Color(0x2DF3EFE6))),
            ),
            child: _SponsorGrid(sponsors: sponsors, cols: wide ? 6 : 3),
          ),
          // Newsletter
          const SizedBox(height: 48),
          Container(
            padding: const EdgeInsets.only(top: 48),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
            ),
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: RichText(
                          text: TextSpan(
                            style: GoogleFonts.bebasNeue(fontSize: 72, height: 0.92, color: AppPalette.cream100),
                            children: [
                              const TextSpan(text: 'ĐĂNG KÝ\nNHẬN '),
                              TextSpan(text: 'TIN TỨC', style: TextStyle(
                                fontFamily: GoogleFonts.fraunces().fontFamily,
                                fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                                fontSize: 72 * 0.7, color: AppPalette.lime500,
                              )),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                      Expanded(child: _NewsletterForm()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: GoogleFonts.bebasNeue(fontSize: 52, height: 0.92, color: AppPalette.cream100),
                          children: [
                            const TextSpan(text: 'ĐĂNG KÝ '),
                            TextSpan(text: 'TIN TỨC', style: TextStyle(
                              fontFamily: GoogleFonts.fraunces().fontFamily,
                              fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                              fontSize: 52 * 0.7, color: AppPalette.lime500,
                            )),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      _NewsletterForm(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _SponsorGrid extends StatelessWidget {
  final List<String> sponsors;
  final int cols;
  const _SponsorGrid({required this.sponsors, required this.cols});

  @override
  Widget build(BuildContext context) {
    final rows = (sponsors.length / cols).ceil();
    return Column(
      children: List.generate(rows, (r) {
        final start = r * cols;
        final items = sponsors.sublist(start, (start + cols).clamp(0, sponsors.length));
        return Row(
          children: items.map((s) => Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              decoration: const BoxDecoration(
                border: Border(right: BorderSide(color: Color(0x2DF3EFE6)), bottom: BorderSide(color: Color(0x2DF3EFE6))),
              ),
              child: Center(
                child: Text(s, style: GoogleFonts.bebasNeue(
                  fontSize: 20, letterSpacing: 0.04 * 20,
                  color: AppPalette.cream100.withValues(alpha: 0.55))),
              ),
            ),
          )).toList(),
        );
      }),
    );
  }
}

class _NewsletterForm extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(border: Border.all(color: AppPalette.cream100)),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  style: TextStyle(color: AppPalette.cream100, fontSize: 14, fontFamily: GoogleFonts.inter().fontFamily),
                  decoration: InputDecoration(
                    hintText: 'địa chỉ email của bạn',
                    hintStyle: TextStyle(color: AppPalette.cream100.withValues(alpha: 0.55), fontSize: 14),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                    border: InputBorder.none,
                  ),
                ),
              ),
              Container(
                color: AppPalette.cream100,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
                child: Text('ĐĂNG KÝ', style: GoogleFonts.bebasNeue(fontSize: 16, letterSpacing: 0.06 * 16, color: AppPalette.ink900)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text('Không spam. Chỉ kết quả, tin giải đấu và bán vé sớm.',
          style: TextStyle(fontSize: 12, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily)),
      ],
    );
  }
}

// ─── Footer ───────────────────────────────────────────────────────────────────
class _FooterSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 768;
    final px = wide ? AppSpacing.gutterLg : AppSpacing.gutter;

    return Container(
      padding: EdgeInsets.fromLTRB(px, 54, px, 32),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x2DF3EFE6))),
      ),
      child: Column(
        children: [
          wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _FooterBrand()),
                    Expanded(child: _FooterCol(title: 'GIẢI ĐẤU', links: ['Lịch thi đấu', 'Kết quả', 'Nhánh đấu', 'Quy định'])),
                    Expanded(child: _FooterCol(title: 'CẦU THỦ', links: ['Bảng xếp hạng', 'Hồ sơ', 'Thống kê'])),
                    Expanded(child: _FooterCol(title: 'THAM DỰ', links: ['Mua vé', 'Địa điểm', 'Ăn & Giải khát', 'Đi lại'])),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _FooterBrand(),
                    const SizedBox(height: 32),
                    Wrap(
                      spacing: 32, runSpacing: 24,
                      children: [
                        _FooterCol(title: 'GIẢI ĐẤU', links: ['Lịch thi đấu', 'Kết quả', 'Nhánh đấu']),
                        _FooterCol(title: 'CẦU THỦ', links: ['Bảng xếp hạng', 'Hồ sơ']),
                        _FooterCol(title: 'THAM DỰ', links: ['Mua vé', 'Địa điểm']),
                      ],
                    ),
                  ],
                ),
          const SizedBox(height: 40),
          Container(
            padding: const EdgeInsets.only(top: 22),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0x2DF3EFE6)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('© 2026 OPEN SMASH CHAMPIONSHIP. ALL RIGHTS RESERVED.',
                  style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.16 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
                Text('MADE WITH FLUTTER',
                  style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.16 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterBrand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('OPEN\nSMASH', style: GoogleFonts.bebasNeue(fontSize: 56, height: 0.9, color: AppPalette.cream100)),
        const SizedBox(height: 14),
        Text('Giải Vô Địch Cầu Lông Quốc Tế Hà Nội 2026.\nChính thức. Không chính thức. Chỉ là truyền thuyết.',
          style: TextStyle(fontSize: 13, height: 1.6, color: AppPalette.cream100.withValues(alpha: 0.55), fontFamily: GoogleFonts.inter().fontFamily)),
      ],
    );
  }
}

class _FooterCol extends StatelessWidget {
  final String title;
  final List<String> links;
  const _FooterCol({required this.title, required this.links});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.18 * 10, color: AppPalette.cream100.withValues(alpha: 0.55))),
        const SizedBox(height: 18),
        ...links.map((l) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(l, style: TextStyle(fontSize: 13, letterSpacing: 0.02 * 13, color: AppPalette.cream100, fontFamily: GoogleFonts.inter().fontFamily)),
        )),
      ],
    );
  }
}
