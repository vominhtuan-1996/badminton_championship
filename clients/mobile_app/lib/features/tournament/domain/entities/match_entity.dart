import 'package:equatable/equatable.dart';
import 'player_entity.dart';
import 'court_entity.dart';

enum Discipline { mensSingles, womensSingles, mensDoubles, womensDoubles, mixedDoubles }

enum MatchRound { r128, r64, r32, r16, qf, sf, final_, bronze }

enum MatchStatus { draft, scheduled, live, completed, postponed, cancelled }

enum MatchSession { morning, afternoon, evening }

extension DisciplineLabel on Discipline {
  String get label {
    switch (this) {
      case Discipline.mensSingles:    return 'Đơn nam';
      case Discipline.womensSingles:  return 'Đơn nữ';
      case Discipline.mensDoubles:    return 'Đôi nam';
      case Discipline.womensDoubles:  return 'Đôi nữ';
      case Discipline.mixedDoubles:   return 'Đôi nam nữ';
    }
  }

  String get code {
    switch (this) {
      case Discipline.mensSingles:    return 'MS';
      case Discipline.womensSingles:  return 'WS';
      case Discipline.mensDoubles:    return 'MD';
      case Discipline.womensDoubles:  return 'WD';
      case Discipline.mixedDoubles:   return 'XD';
    }
  }
}

extension MatchRoundLabel on MatchRound {
  String get label {
    switch (this) {
      case MatchRound.r128:   return 'Vòng 128';
      case MatchRound.r64:    return 'Vòng 64';
      case MatchRound.r32:    return 'Vòng 32';
      case MatchRound.r16:    return 'Vòng 16';
      case MatchRound.qf:     return 'Tứ kết';
      case MatchRound.sf:     return 'Bán kết';
      case MatchRound.final_: return 'Chung kết';
      case MatchRound.bronze: return 'Tranh hạng 3';
    }
  }
}

class MatchEntity extends Equatable {
  final String id;
  final PlayerEntity playerA;
  final PlayerEntity playerB;
  final Discipline discipline;
  final MatchRound round;
  final CourtEntity court;
  final DateTime scheduledAt;
  final int bestOf;
  final int pointsPerSet;
  final MatchStatus status;
  final bool hawkeye;
  final bool broadcast;
  final bool coaching;
  final MatchSession session;
  final int durationMin;
  final String? referee;
  final String? lineJudge;
  final String? notes;

  const MatchEntity({
    required this.id,
    required this.playerA,
    required this.playerB,
    required this.discipline,
    required this.round,
    required this.court,
    required this.scheduledAt,
    required this.bestOf,
    required this.pointsPerSet,
    required this.status,
    required this.hawkeye,
    required this.broadcast,
    required this.coaching,
    required this.session,
    required this.durationMin,
    this.referee,
    this.lineJudge,
    this.notes,
  });

  @override
  List<Object?> get props => [
    id, playerA, playerB, discipline, round, court,
    scheduledAt, bestOf, pointsPerSet, status,
    hawkeye, broadcast, coaching, session, durationMin,
    referee, lineJudge, notes,
  ];
}
