import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../tournament/domain/entities/court_entity.dart';
import '../../../tournament/domain/entities/match_entity.dart';
import '../../../tournament/domain/entities/player_entity.dart';
import '../cubit/match_entry_cubit.dart';
import '../cubit/match_entry_state.dart';

// ─── Semantic colors (always dark bg for admin panel) ────────────────────────
const _bg = AppPalette.ink900;
const _bgCard = AppPalette.ink800;
const _line = Color(0x2DF3EFE6);
const _muted = Color(0x8CF3EFE6);
const _cream = AppPalette.cream100;
const _lime = AppPalette.lime500;
const _rust = AppPalette.rust500;

// ─── Page ────────────────────────────────────────────────────────────────────
class MatchEntryPage extends StatefulWidget {
  const MatchEntryPage({super.key});

  @override
  State<MatchEntryPage> createState() => _MatchEntryPageState();
}

class _MatchEntryPageState extends State<MatchEntryPage> {
  bool _previewOpen = false;

  @override
  void initState() {
    super.initState();
    context.read<MatchEntryCubit>().init();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<MatchEntryCubit, MatchEntryState>(
      listener: (context, state) {
        if (state.status == MatchEntryStatus.success) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: _lime,
              content: Text(
                'Trận đấu đã được lưu! ID: ${state.createdMatchId}',
                style: TextStyle(color: _bg, fontFamily: GoogleFonts.inter().fontFamily),
              ),
            ),
          );
          context.go(AppConstants.homeRoute);
        }
        if (state.status == MatchEntryStatus.failure && state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: _rust,
              content: Text(state.errorMessage!, style: const TextStyle(color: _cream)),
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: _bg,
        body: LayoutBuilder(builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 1100;
          final isMedium = constraints.maxWidth >= 768;
          return Stack(
            children: [
              Column(
                children: [
                  _TopBar(onBack: () => context.go(AppConstants.homeRoute)),
                  _PageHeader(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: isWide ? 0 : 160),
                      child: isWide
                          ? _WideLayout()
                          : _NarrowLayout(isMedium: isMedium),
                    ),
                  ),
                ],
              ),
              // Mobile bottom sheet preview
              if (!isWide)
                _PreviewSheet(
                  open: _previewOpen,
                  onToggle: () => setState(() => _previewOpen = !_previewOpen),
                ),
              // Submit bar
              _SubmitBar(),
            ],
          );
        }),
      ),
    );
  }
}

// ─── Top bar ─────────────────────────────────────────────────────────────────
class _TopBar extends StatelessWidget {
  final VoidCallback onBack;
  const _TopBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutterLg, vertical: 14),
      decoration: const BoxDecoration(
        color: Color(0xEB0B1220),
        border: Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          // Brand
          Row(children: [
            Container(
              width: 28, height: 28,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: Alignment(-0.4, -0.4), radius: 1,
                  stops: [0.38, 0.39],
                  colors: [_lime, _bg],
                ),
              ),
              foregroundDecoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: _lime),
              ),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text('OPEN SMASH', style: GoogleFonts.bebasNeue(fontSize: 18, letterSpacing: 0.04 * 18, color: _cream)),
              Text('Quản trị · Vận hành giải đấu', style: GoogleFonts.jetBrainsMono(fontSize: 9, letterSpacing: 0.2 * 9, color: _muted)),
            ]),
          ]),
          const SizedBox(width: 24),
          // Breadcrumbs
          Expanded(
            child: Row(
              children: [
                Text('Bảng điều khiển', style: TextStyle(fontSize: 13, color: _muted, fontFamily: GoogleFonts.inter().fontFamily)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('/', style: TextStyle(color: Color(0x4DF3EFE6)))),
                Text('Lịch thi đấu', style: TextStyle(fontSize: 13, color: _muted, fontFamily: GoogleFonts.inter().fontFamily)),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('/', style: TextStyle(color: Color(0x4DF3EFE6)))),
                Text('Trận mới', style: TextStyle(fontSize: 13, color: _cream, fontWeight: FontWeight.w500, fontFamily: GoogleFonts.inter().fontFamily)),
              ],
            ),
          ),
          // Back
          GestureDetector(
            onTap: onBack,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(border: Border.all(color: _line), borderRadius: BorderRadius.circular(8)),
              child: Text('← Về trang chủ', style: TextStyle(fontSize: 12, color: _muted, fontFamily: GoogleFonts.inter().fontFamily)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Page header ─────────────────────────────────────────────────────────────
class _PageHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MatchEntryCubit, MatchEntryState>(
      builder: (context, state) {
        final stats = state.stats;
        return Container(
          padding: const EdgeInsets.fromLTRB(AppSpacing.gutterLg, 28, AppSpacing.gutterLg, 20),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _line))),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      _PulseDot(),
                      const SizedBox(width: 8),
                      Text('Ngày 04 · 07 Tháng 8 · 12 trận đã lên lịch',
                        style: GoogleFonts.jetBrainsMono(fontSize: 11, letterSpacing: 0.16 * 11, color: _lime)),
                    ]),
                    const SizedBox(height: 10),
                    RichText(text: TextSpan(
                      style: GoogleFonts.bebasNeue(fontSize: 60, height: 0.92, color: _cream),
                      children: [
                        const TextSpan(text: 'Lên lịch '),
                        TextSpan(text: 'một', style: TextStyle(
                          fontFamily: GoogleFonts.fraunces().fontFamily,
                          fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                          fontSize: 60 * 0.7, color: _lime,
                        )),
                        const TextSpan(text: ' trận đấu'),
                      ],
                    )),
                    const SizedBox(height: 10),
                    Text(
                      'Ghép hai cầu thủ, chọn sân và giờ, cài thể thức. Thẻ xem trước sẽ cập nhật tức thì.',
                      style: TextStyle(fontSize: 14, height: 1.5, color: _muted, fontFamily: GoogleFonts.inter().fontFamily),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 32),
              // Stat strip
              Container(
                decoration: BoxDecoration(border: Border.all(color: _line), borderRadius: BorderRadius.circular(16)),
                child: Row(
                  children: [
                    _StatCell(value: '${stats['players'] ?? 128}', label: 'Cầu thủ'),
                    _StatCell(value: '${stats['courts'] ?? 12}', label: 'Sân'),
                    _StatCell(value: '${stats['week'] ?? 37}', label: 'Tuần này'),
                    _StatCell(value: '${stats['drafts'] ?? 4}', label: 'Bản nháp', last: true),
                  ],
                ),
              ),
            ],
          ),
        );
      },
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
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _anim,
    builder: (_, __) => Container(
      width: 7, height: 7,
      decoration: BoxDecoration(
        shape: BoxShape.circle, color: _lime,
        boxShadow: [BoxShadow(color: _lime.withValues(alpha: 0.25), blurRadius: _anim.value, spreadRadius: _anim.value / 2)],
      ),
    ),
  );
}

class _StatCell extends StatelessWidget {
  final String value, label;
  final bool last;
  const _StatCell({required this.value, required this.label, this.last = false});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
    decoration: BoxDecoration(
      border: last ? null : const Border(right: BorderSide(color: _line)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: GoogleFonts.bebasNeue(fontSize: 26, color: _cream)),
        Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 9, letterSpacing: 0.14 * 9, color: _muted)),
      ],
    ),
  );
}

// ─── Layouts ─────────────────────────────────────────────────────────────────
class _WideLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.gutterLg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 13, child: _FormColumn()),
          const SizedBox(width: AppSpacing.gutterLg),
          Expanded(flex: 9, child: _PreviewColumn()),
        ],
      ),
    );
  }
}

class _NarrowLayout extends StatelessWidget {
  final bool isMedium;
  const _NarrowLayout({required this.isMedium});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(isMedium ? AppSpacing.gutter : AppSpacing.s4),
    child: _FormColumn(),
  );
}

// ─── Form column ─────────────────────────────────────────────────────────────
class _FormColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    children: [
      _Section01Players(),
      const SizedBox(height: AppSpacing.s5),
      _Section02Format(),
      const SizedBox(height: AppSpacing.s5),
      _Section03CourtTime(),
      const SizedBox(height: AppSpacing.s5),
      _Section04Officials(),
      const SizedBox(height: 100), // space for sticky submit bar
    ],
  );
}

// ─── Section 01: Players ─────────────────────────────────────────────────────
class _Section01Players extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      number: '01',
      title: 'Cặp đấu',
      subtitle: 'Chọn hai cầu thủ hoặc hai cặp đôi',
      badge: 'Bắt buộc',
      child: Column(
        children: [
          LayoutBuilder(builder: (context, constraints) {
            final wide = constraints.maxWidth >= 600;
            if (wide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _PlayerSlot(isA: true)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s5, vertical: AppSpacing.s6),
                    child: Text('với', style: TextStyle(
                      fontFamily: GoogleFonts.fraunces().fontFamily,
                      fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                      fontSize: 44, color: _lime,
                    )),
                  ),
                  Expanded(child: _PlayerSlot(isA: false)),
                ],
              );
            }
            return Column(children: [
              _PlayerSlot(isA: true),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
                child: Text('với', style: TextStyle(
                  fontFamily: GoogleFonts.fraunces().fontFamily,
                  fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                  fontSize: 32, color: _lime,
                )),
              ),
              _PlayerSlot(isA: false),
            ]);
          }),
          const SizedBox(height: AppSpacing.s5),
          Row(children: [
            Expanded(child: _FormField(
              label: 'Nội dung',
              required: true,
              child: BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
                return _SegmentedControl<Discipline>(
                  options: Discipline.values,
                  selected: state.discipline,
                  label: (d) => d.label,
                  onSelect: context.read<MatchEntryCubit>().setDiscipline,
                );
              }),
            )),
            const SizedBox(width: AppSpacing.s4),
            Expanded(child: _FormField(
              label: 'Vòng đấu',
              required: true,
              child: BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
                return _StyledDropdown<MatchRound>(
                  value: state.round,
                  items: MatchRound.values,
                  label: (r) => r.label,
                  onChanged: context.read<MatchEntryCubit>().setRound,
                );
              }),
            )),
          ]),
        ],
      ),
    );
  }
}

class _PlayerSlot extends StatefulWidget {
  final bool isA;
  const _PlayerSlot({required this.isA});
  @override
  State<_PlayerSlot> createState() => _PlayerSlotState();
}

class _PlayerSlotState extends State<_PlayerSlot> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  bool _open = false;

  @override
  void dispose() {
    _ctrl.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<MatchEntryCubit>().searchPlayers(q);
      setState(() => _open = q.isNotEmpty);
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
      final player = widget.isA ? state.playerA : state.playerB;

      if (player != null) {
        return _FilledPlayerCard(
          player: player,
          onRemove: () {
            if (widget.isA) {
              context.read<MatchEntryCubit>().clearPlayerA();
            } else {
              context.read<MatchEntryCubit>().clearPlayerB();
            }
          },
        );
      }

      return Column(
        children: [
          GestureDetector(
            onTap: () { _ctrl.clear(); setState(() => _open = true); },
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.s5),
              decoration: BoxDecoration(
                border: Border.all(color: _line, style: BorderStyle.solid),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: _line),
                    color: _bgCard,
                  ),
                  child: const Center(child: Text('+', style: TextStyle(fontSize: 18, color: _muted))),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(widget.isA ? 'Chọn cầu thủ A' : 'Chọn cầu thủ B',
                  style: TextStyle(fontSize: 13, color: _muted, fontFamily: GoogleFonts.inter().fontFamily)),
              ]),
            ),
          ),
          if (_open) ...[
            const SizedBox(height: AppSpacing.s2),
            _PlayerSearch(
              controller: _ctrl,
              options: state.playerOptions,
              onSearch: _onSearch,
              onSelect: (p) {
                setState(() => _open = false);
                _ctrl.clear();
                if (widget.isA) {
                  context.read<MatchEntryCubit>().selectPlayerA(p);
                } else {
                  context.read<MatchEntryCubit>().selectPlayerB(p);
                }
              },
            ),
          ],
        ],
      );
    });
  }
}

class _FilledPlayerCard extends StatelessWidget {
  final PlayerEntity player;
  final VoidCallback onRemove;
  const _FilledPlayerCard({required this.player, required this.onRemove});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.s4),
    decoration: BoxDecoration(
      color: _bgCard,
      border: Border.all(color: _lime.withValues(alpha: 0.4)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          width: 52, height: 52,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(colors: [_lime, _rust]),
          ),
          child: Center(child: Text(player.initials,
            style: GoogleFonts.bebasNeue(fontSize: 22, color: _bg))),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('#${player.seed}', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: _lime)),
            Text(player.fullName, style: GoogleFonts.bebasNeue(fontSize: 26, color: _cream, height: 1)),
            Text('${player.country} · Thế giới #${player.worldRank}',
              style: GoogleFonts.jetBrainsMono(fontSize: 10, color: _muted)),
          ],
        )),
        GestureDetector(
          onTap: onRemove,
          child: Container(
            width: 24, height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _line),
              color: _bgCard,
            ),
            child: const Center(child: Text('×', style: TextStyle(color: _muted, fontSize: 14))),
          ),
        ),
      ],
    ),
  );
}

class _PlayerSearch extends StatelessWidget {
  final TextEditingController controller;
  final List<PlayerEntity> options;
  final ValueChanged<String> onSearch;
  final ValueChanged<PlayerEntity> onSelect;
  const _PlayerSearch({
    required this.controller, required this.options,
    required this.onSearch, required this.onSelect,
  });

  @override
  Widget build(BuildContext context) => Column(
    children: [
      TextField(
        controller: controller,
        onChanged: onSearch,
        autofocus: true,
        style: TextStyle(color: _cream, fontSize: 14, fontFamily: GoogleFonts.inter().fontFamily),
        decoration: InputDecoration(
          hintText: 'Tìm theo tên, quốc gia, hạt giống…',
          hintStyle: TextStyle(color: _muted, fontSize: 14),
          prefixIcon: const Icon(Icons.search, color: _muted, size: 18),
          filled: true,
          fillColor: _bgCard,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _line)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _lime)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
      ),
      if (options.isNotEmpty) ...[
        const SizedBox(height: 4),
        Container(
          constraints: const BoxConstraints(maxHeight: 240),
          decoration: BoxDecoration(
            color: _bgCard,
            border: Border.all(color: _line),
            borderRadius: BorderRadius.circular(10),
          ),
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: options.length,
            itemBuilder: (_, i) {
              final p = options[i];
              return InkWell(
                onTap: () => onSelect(p),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Row(children: [
                    Container(
                      width: 32, height: 32,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [_lime, _rust]),
                      ),
                      child: Center(child: Text(p.initials, style: GoogleFonts.bebasNeue(fontSize: 13, color: _bg))),
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.fullName, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: _cream, fontFamily: GoogleFonts.inter().fontFamily)),
                      Text('${p.country} · #${p.seed}', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: _muted)),
                    ])),
                    Text('#${p.worldRank}', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: _muted)),
                  ]),
                ),
              );
            },
          ),
        ),
      ],
    ],
  );
}

// ─── Section 02: Format ───────────────────────────────────────────────────────
class _Section02Format extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      number: '02',
      title: 'Thể thức trận đấu',
      subtitle: 'Luật và tính điểm',
      badge: 'Chuẩn BWF',
      child: BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
        final cubit = context.read<MatchEntryCubit>();
        return Column(children: [
          Row(children: [
            Expanded(child: _FormField(label: 'Số ván thắng', child: _SegmentedControl<int>(
              options: const [1, 3, 5], selected: state.bestOf,
              label: (v) => '$v ván',
              onSelect: cubit.setBestOf,
            ))),
            const SizedBox(width: AppSpacing.s4),
            Expanded(child: _FormField(label: 'Điểm thắng ván', child: _SegmentedControl<int>(
              options: const [11, 15, 21, 30], selected: state.pointsPerSet,
              label: (v) => '$v',
              onSelect: cubit.setPointsPerSet,
            ))),
          ]),
          const SizedBox(height: AppSpacing.s4),
          _ToggleRow(label: 'Mắt diều hâu (Hawk-Eye)', desc: '3 lượt khiếu nại mỗi bên, mỗi trận.', value: state.hawkeye, onToggle: cubit.toggleHawkeye),
          _ToggleRow(label: 'Phát sóng trực tiếp', desc: 'Stream lên hệ thống toàn cầu và các đài đối tác (112 quốc gia).', value: state.broadcast, onToggle: cubit.toggleBroadcast),
          _ToggleRow(label: 'Cho phép coach trong sân', desc: 'Mở 1 cửa sổ chỉ đạo 60 giây giữa các ván.', value: state.coaching, onToggle: cubit.toggleCoaching),
        ]);
      }),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label, desc;
  final bool value;
  final VoidCallback onToggle;
  const _ToggleRow({required this.label, required this.desc, required this.value, required this.onToggle});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12),
    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _line))),
    child: Row(
      children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: _cream, fontFamily: GoogleFonts.inter().fontFamily)),
          const SizedBox(height: 3),
          Text(desc, style: TextStyle(fontSize: 12.5, color: _muted, fontFamily: GoogleFonts.inter().fontFamily)),
        ])),
        const SizedBox(width: AppSpacing.s4),
        GestureDetector(
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44, height: 26,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              color: value ? _lime : const Color(0x4DF3EFE6),
            ),
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: value ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.all(2),
                width: 22, height: 22,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white,
                  boxShadow: [BoxShadow(color: Color(0x22000000), blurRadius: 4)],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

// ─── Section 03: Court & Time ─────────────────────────────────────────────────
class _Section03CourtTime extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      number: '03',
      title: 'Sân & giờ',
      subtitle: 'Nơi và thời gian diễn ra trận đấu',
      badge: 'Không xung đột',
      child: BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
        final cubit = context.read<MatchEntryCubit>();
        return Column(children: [
          Row(children: [
            Expanded(child: _FormField(
              label: 'Sân', required: true,
              child: state.courtOptions.isEmpty
                  ? _StyledInput(hint: 'Đang tải sân…', readOnly: true)
                  : _StyledDropdown<CourtEntity>(
                      value: state.court ?? state.courtOptions.first,
                      items: state.courtOptions,
                      label: (c) => '${c.name} · ${c.capacity}',
                      onChanged: cubit.setCourt,
                    ),
            )),
            const SizedBox(width: AppSpacing.s4),
            Expanded(child: _FormField(label: 'Buổi', child: _SegmentedControl<MatchSession>(
              options: MatchSession.values, selected: state.session,
              label: (s) => switch (s) { MatchSession.morning => '☀ Sáng', MatchSession.afternoon => '⛅ Chiều', MatchSession.evening => '🌙 Tối' },
              onSelect: cubit.setSession,
            ))),
          ]),
          const SizedBox(height: AppSpacing.s4),
          Row(children: [
            Expanded(child: _FormField(label: 'Ngày', required: true, child: _DateInput(
              value: state.scheduledAt,
              onChanged: (dt) => cubit.setScheduledAt(DateTime(dt.year, dt.month, dt.day, state.scheduledAt.hour, state.scheduledAt.minute)),
            ))),
            const SizedBox(width: AppSpacing.s4),
            Expanded(child: _FormField(label: 'Giờ bắt đầu', required: true, child: _TimeInput(
              value: state.scheduledAt,
              onChanged: (dt) => cubit.setScheduledAt(DateTime(state.scheduledAt.year, state.scheduledAt.month, state.scheduledAt.day, dt.hour, dt.minute)),
            ))),
            const SizedBox(width: AppSpacing.s4),
            Expanded(child: _FormField(label: 'Thời lượng ước tính', child: _StyledDropdown<int>(
              value: state.durationMin,
              items: const [45, 75, 105, 150],
              label: (v) => switch (v) { 45 => '45 phút', 75 => '1g 15ph', 105 => '1g 45ph', _ => '2g 30ph' },
              onChanged: cubit.setDurationMin,
            ))),
          ]),
          const SizedBox(height: AppSpacing.s4),
          // Mini court diagram
          Container(
            height: 110,
            decoration: BoxDecoration(
              color: AppPalette.court700,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _line),
            ),
            child: Stack(children: [
              Positioned(left: 12, right: 12, top: 12, bottom: 12,
                child: Container(decoration: BoxDecoration(
                  border: Border.all(color: _cream.withValues(alpha: 0.3), width: 1.5),
                  borderRadius: BorderRadius.circular(2),
                ))),
              Positioned(top: 12, bottom: 12, left: 0, right: 0,
                child: Center(child: Container(width: 1.5, color: _cream.withValues(alpha: 0.3)))),
              Positioned(top: 8, bottom: 8, left: 0, right: 0,
                child: Center(child: Container(width: 3, color: _lime.withValues(alpha: 0.7)))),
              Positioned(left: 14, bottom: 10,
                child: Text(
                  state.court != null ? '${state.court!.name} · Sức chứa ${state.court!.capacity}' : 'Chưa chọn sân',
                  style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: _cream.withValues(alpha: 0.7)),
                )),
            ]),
          ),
        ]);
      }),
    );
  }
}

// ─── Section 04: Officials ────────────────────────────────────────────────────
class _Section04Officials extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      number: '04',
      title: 'Trọng tài & Ghi chú',
      subtitle: 'Tuỳ chọn — chỉ hiển thị cho đội ngũ phát sóng',
      badge: 'Tuỳ chọn',
      child: BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
        final cubit = context.read<MatchEntryCubit>();
        return Column(children: [
          Row(children: [
            Expanded(child: _FormField(label: 'Trọng tài chính', child: _StyledInput(
              hint: 'ví dụ Nguyễn Văn Hùng',
              onChanged: cubit.setReferee,
            ))),
            const SizedBox(width: AppSpacing.s4),
            Expanded(child: _FormField(label: 'Trọng tài giao cầu', child: _StyledInput(
              hint: 'ví dụ Lê Thị Lan',
              onChanged: cubit.setLineJudge,
            ))),
          ]),
          const SizedBox(height: AppSpacing.s4),
          _FormField(label: 'Ghi chú nội bộ', child: _StyledInput(
            hint: 'ví dụ Cả hai cầu thủ xin chung khung khởi động…',
            maxLines: 3,
            onChanged: cubit.setNotes,
          )),
        ]);
      }),
    );
  }
}

// ─── Preview column ───────────────────────────────────────────────────────────
class _PreviewColumn extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('XEM TRƯỚC TRỰC TIẾP', style: GoogleFonts.jetBrainsMono(fontSize: 11, letterSpacing: 0.16 * 11, color: _muted)),
            Row(children: [
              Container(width: 6, height: 6, decoration: BoxDecoration(shape: BoxShape.circle, color: _lime,
                boxShadow: [BoxShadow(color: _lime.withValues(alpha: 0.3), blurRadius: 6)])),
              const SizedBox(width: 6),
              Text('cập nhật theo thao tác', style: GoogleFonts.jetBrainsMono(fontSize: 9.5, letterSpacing: 0.16 * 9.5, color: _lime)),
            ]),
          ]),
          const SizedBox(height: AppSpacing.s3),
          _MatchPreviewCard(state: state),
          const SizedBox(height: AppSpacing.s4),
          _ValidationCard(state: state),
        ],
      );
    });
  }
}

class _MatchPreviewCard extends StatelessWidget {
  final MatchEntryState state;
  const _MatchPreviewCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final dt = state.scheduledAt;
    final dateStr = '${dt.day.toString().padLeft(2, '0')} Th ${dt.month}';
    final timeStr = '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.gutter),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _line),
        gradient: const LinearGradient(
          begin: Alignment.topRight, end: Alignment.bottomLeft,
          colors: [Color(0x1FD9FF3A), Colors.transparent],
        ),
        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 24, offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('${state.round.label} · ${state.discipline.label}',
              style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: _muted)),
            Text(state.court?.name ?? 'Chưa chọn sân',
              style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.14 * 10, color: _muted)),
          ]),
          const SizedBox(height: AppSpacing.s5),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(child: _PreviewPlayer(player: state.playerA, placeholder: 'Cầu thủ A')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('vs', style: TextStyle(
                  fontFamily: GoogleFonts.fraunces().fontFamily,
                  fontStyle: FontStyle.italic, fontWeight: FontWeight.w500,
                  fontSize: 40, color: _lime, height: 1,
                )),
              ),
              Expanded(child: _PreviewPlayer(player: state.playerB, placeholder: 'Cầu thủ B', rtl: true)),
            ],
          ),
          const SizedBox(height: AppSpacing.s5),
          Container(
            padding: const EdgeInsets.only(top: AppSpacing.s4),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: _line))),
            child: Row(children: [
              Expanded(child: _PreviewStat(value: dateStr, label: 'Ngày')),
              Expanded(child: _PreviewStat(value: timeStr, label: 'ICT')),
              Expanded(child: _PreviewStat(value: 'Bo${state.bestOf}', label: 'Thể thức')),
              Expanded(child: _PreviewStat(value: '${state.durationMin}ph', label: 'Ước tính')),
            ]),
          ),
        ],
      ),
    );
  }
}

class _PreviewPlayer extends StatelessWidget {
  final PlayerEntity? player;
  final String placeholder;
  final bool rtl;
  const _PreviewPlayer({this.player, required this.placeholder, this.rtl = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: rtl ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(player != null ? '#${player!.seed}' : '—',
        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: _lime, letterSpacing: 0.14 * 10)),
      Text(player?.fullName ?? placeholder,
        textAlign: rtl ? TextAlign.right : TextAlign.left,
        style: GoogleFonts.bebasNeue(fontSize: 30, color: _cream, height: 0.92, letterSpacing: 0.02 * 30)),
      Text(player != null ? '${player!.country} · #${player!.worldRank}' : '—',
        style: GoogleFonts.jetBrainsMono(fontSize: 10, color: _muted)),
    ],
  );
}

class _PreviewStat extends StatelessWidget {
  final String value, label;
  const _PreviewStat({required this.value, required this.label});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(value, style: GoogleFonts.bebasNeue(fontSize: 18, color: _cream)),
      Text(label, style: GoogleFonts.jetBrainsMono(fontSize: 9.5, letterSpacing: 0.14 * 9.5, color: _muted)),
    ],
  );
}

class _ValidationCard extends StatelessWidget {
  final MatchEntryState state;
  const _ValidationCard({required this.state});

  @override
  Widget build(BuildContext context) {
    final missing = <String>[];
    if (state.playerA == null) missing.add('Chưa chọn cầu thủ A');
    if (state.playerB == null) missing.add('Chưa chọn cầu thủ B');
    if (state.court == null) missing.add('Chưa chọn sân');
    final ok = missing.isEmpty;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: (ok ? AppPalette.success500 : AppPalette.warning500).withValues(alpha: 0.12),
        border: Border.all(color: (ok ? AppPalette.success500 : AppPalette.warning500).withValues(alpha: 0.35)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 24, height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ok ? AppPalette.success500 : AppPalette.warning500,
          ),
          child: Center(child: Text(ok ? '✓' : '!',
            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700))),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(ok ? 'Sẵn sàng công bố' : 'Còn thiếu thông tin',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5, color: _cream, fontFamily: GoogleFonts.inter().fontFamily)),
          const SizedBox(height: 3),
          if (ok) Text('Tất cả thông tin bắt buộc đã điền đủ.',
            style: TextStyle(fontSize: 12.5, color: _muted, fontFamily: GoogleFonts.inter().fontFamily))
          else ...missing.map((m) => Text('· $m',
            style: TextStyle(fontSize: 12.5, color: _muted, fontFamily: GoogleFonts.inter().fontFamily))),
        ])),
      ]),
    );
  }
}

// ─── Mobile preview sheet ─────────────────────────────────────────────────────
class _PreviewSheet extends StatelessWidget {
  final bool open;
  final VoidCallback onToggle;
  const _PreviewSheet({required this.open, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 0, right: 0,
      bottom: 72,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, open ? 0 : 300, 0),
        child: BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: _bgCard,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
              border: Border.all(color: _line),
              boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 24)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Drag handle + toggle
                GestureDetector(
                  onTap: onToggle,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Column(children: [
                      Container(width: 36, height: 4, decoration: BoxDecoration(color: _line, borderRadius: BorderRadius.circular(2))),
                      const SizedBox(height: 8),
                      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        Text('XEM TRƯỚC', style: GoogleFonts.jetBrainsMono(fontSize: 10, color: _muted)),
                        Text(open ? '▾ đóng' : '▴ xem trước', style: GoogleFonts.jetBrainsMono(fontSize: 9.5, color: _muted)),
                      ]),
                    ]),
                  ),
                ),
                if (open)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: _MatchPreviewCard(state: state),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

// ─── Submit bar ───────────────────────────────────────────────────────────────
class _SubmitBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 16, right: 16, bottom: 16,
      child: BlocBuilder<MatchEntryCubit, MatchEntryState>(builder: (context, state) {
        final cubit = context.read<MatchEntryCubit>();
        final ready = state.isValid;
        final loading = state.status == MatchEntryStatus.submitting;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s5, vertical: 14),
          decoration: BoxDecoration(
            color: _bgCard,
            border: Border.all(color: _line),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x44000000), blurRadius: 20, offset: Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ready ? AppPalette.success500 : AppPalette.warning500,
              )),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  ready ? 'Sẵn sàng · đã lưu nháp tự động' : 'Thiếu ${[if (state.playerA == null) 1, if (state.playerB == null) 1, if (state.court == null) 1].length} trường · đã lưu nháp tự động',
                  style: TextStyle(fontSize: 13.5, color: _cream, fontFamily: GoogleFonts.inter().fontFamily),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              // Lưu nháp
              GestureDetector(
                onTap: loading ? null : () => cubit.submit(publish: false),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    border: Border.all(color: _line),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('Lưu nháp', style: TextStyle(fontSize: 13, color: _muted, fontFamily: GoogleFonts.inter().fontFamily)),
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              // Công bố
              GestureDetector(
                onTap: (ready && !loading) ? () => cubit.submit(publish: true) : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    color: ready ? _lime : _lime.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: loading
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                      : Text('Công bố →', style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: ready ? _bg : _bg.withValues(alpha: 0.5),
                          fontFamily: GoogleFonts.inter().fontFamily,
                        )),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

// ─── Shared UI primitives ─────────────────────────────────────────────────────
class _SectionCard extends StatelessWidget {
  final String number, title, subtitle, badge;
  final Widget child;
  const _SectionCard({required this.number, required this.title, required this.subtitle, required this.badge, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: _bgCard,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.gutter, vertical: 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _line))),
          child: Row(children: [
            Container(
              width: 30, height: 30,
              decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(8)),
              child: Center(child: Text(number, style: GoogleFonts.jetBrainsMono(fontSize: 11, color: _muted))),
            ),
            const SizedBox(width: AppSpacing.s4),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: _cream, fontFamily: GoogleFonts.inter().fontFamily)),
              Text(subtitle, style: TextStyle(fontSize: 12.5, color: _muted, fontFamily: GoogleFonts.inter().fontFamily)),
            ])),
            Text(badge, style: GoogleFonts.jetBrainsMono(fontSize: 10, letterSpacing: 0.12 * 10, color: _muted)),
          ]),
        ),
        Padding(padding: const EdgeInsets.all(AppSpacing.gutter), child: child),
      ],
    ),
  );
}

class _FormField extends StatelessWidget {
  final String label;
  final bool required;
  final Widget child;
  const _FormField({required this.label, required this.child, this.required = false});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      RichText(text: TextSpan(
        text: label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: _muted, fontFamily: GoogleFonts.inter().fontFamily),
        children: required ? [const TextSpan(text: ' *', style: TextStyle(color: _rust))] : [],
      )),
      const SizedBox(height: 6),
      child,
    ],
  );
}

class _SegmentedControl<T> extends StatelessWidget {
  final List<T> options;
  final T selected;
  final String Function(T) label;
  final ValueChanged<T> onSelect;
  const _SegmentedControl({required this.options, required this.selected, required this.label, required this.onSelect});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: _bg,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(10),
    ),
    child: Wrap(
      children: options.map((opt) {
        final active = opt == selected;
        return GestureDetector(
          onTap: () => onSelect(opt),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: active ? _bgCard : Colors.transparent,
              borderRadius: BorderRadius.circular(7),
              boxShadow: active ? [const BoxShadow(color: Color(0x22000000), blurRadius: 4)] : null,
            ),
            child: Text(label(opt), style: TextStyle(
              fontSize: 12.5, fontWeight: FontWeight.w500,
              color: active ? _cream : _muted,
              fontFamily: GoogleFonts.inter().fontFamily,
            )),
          ),
        );
      }).toList(),
    ),
  );
}

class _StyledDropdown<T> extends StatelessWidget {
  final T value;
  final List<T> items;
  final String Function(T) label;
  final ValueChanged<T> onChanged;
  const _StyledDropdown({required this.value, required this.items, required this.label, required this.onChanged});

  @override
  Widget build(BuildContext context) => DropdownButtonFormField<T>(
    value: value,
    dropdownColor: _bgCard,
    style: TextStyle(color: _cream, fontSize: 14, fontFamily: GoogleFonts.inter().fontFamily),
    decoration: InputDecoration(
      filled: true, fillColor: _bg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _lime)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
    items: items.map((i) => DropdownMenuItem<T>(value: i, child: Text(label(i)))).toList(),
    onChanged: (v) { if (v != null) onChanged(v); },
  );
}

class _StyledInput extends StatelessWidget {
  final String hint;
  final bool readOnly;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  const _StyledInput({required this.hint, this.readOnly = false, this.maxLines = 1, this.onChanged});

  @override
  Widget build(BuildContext context) => TextField(
    readOnly: readOnly,
    maxLines: maxLines,
    onChanged: onChanged,
    style: TextStyle(color: _cream, fontSize: 14, fontFamily: GoogleFonts.inter().fontFamily),
    decoration: InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: _muted, fontSize: 14),
      filled: true, fillColor: _bg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _line)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _line)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: _lime)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    ),
  );
}

class _DateInput extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  const _DateInput({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () async {
      final picked = await showDatePicker(
        context: context,
        initialDate: value,
        firstDate: DateTime.now(),
        lastDate: DateTime(2027),
        builder: (ctx, child) => Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: _lime, onPrimary: _bg, surface: _bgCard),
          ),
          child: child!,
        ),
      );
      if (picked != null) onChanged(picked);
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _bg, border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}',
        style: TextStyle(color: _cream, fontSize: 14, fontFamily: GoogleFonts.inter().fontFamily),
      ),
    ),
  );
}

class _TimeInput extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  const _TimeInput({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () async {
      final picked = await showTimePicker(
        context: context,
        initialTime: TimeOfDay(hour: value.hour, minute: value.minute),
        builder: (ctx, child) => Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: _lime, onPrimary: _bg, surface: _bgCard),
          ),
          child: child!,
        ),
      );
      if (picked != null) onChanged(DateTime(value.year, value.month, value.day, picked.hour, picked.minute));
    },
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _bg, border: Border.all(color: _line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}',
        style: TextStyle(color: _cream, fontSize: 14, fontFamily: GoogleFonts.inter().fontFamily),
      ),
    ),
  );
}
