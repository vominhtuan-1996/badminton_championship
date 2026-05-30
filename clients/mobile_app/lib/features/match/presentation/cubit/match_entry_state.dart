import 'package:equatable/equatable.dart';
import '../../../tournament/domain/entities/court_entity.dart';
import '../../../tournament/domain/entities/match_entity.dart';
import '../../../tournament/domain/entities/player_entity.dart';

enum MatchEntryStatus { initial, loading, ready, submitting, success, failure }

class MatchEntryState extends Equatable {
  final MatchEntryStatus status;

  // Form data
  final PlayerEntity? playerA;
  final PlayerEntity? playerB;
  final Discipline discipline;
  final MatchRound round;
  final CourtEntity? court;
  final DateTime scheduledAt;
  final int bestOf;
  final int pointsPerSet;
  final bool hawkeye;
  final bool broadcast;
  final bool coaching;
  final MatchSession session;
  final int durationMin;
  final String referee;
  final String lineJudge;
  final String notes;

  // Search / dropdowns
  final List<PlayerEntity> playerOptions;
  final List<CourtEntity> courtOptions;
  final Map<String, int> stats;

  // Submission
  final String? createdMatchId;
  final String? errorMessage;

  const MatchEntryState({
    this.status = MatchEntryStatus.initial,
    this.playerA,
    this.playerB,
    this.discipline = Discipline.mensSingles,
    this.round = MatchRound.r16,
    this.court,
    required this.scheduledAt,
    this.bestOf = 3,
    this.pointsPerSet = 21,
    this.hawkeye = true,
    this.broadcast = true,
    this.coaching = false,
    this.session = MatchSession.afternoon,
    this.durationMin = 75,
    this.referee = '',
    this.lineJudge = '',
    this.notes = '',
    this.playerOptions = const [],
    this.courtOptions = const [],
    this.stats = const {},
    this.createdMatchId,
    this.errorMessage,
  });

  bool get isValid => playerA != null && playerB != null && court != null;

  MatchEntryState copyWith({
    MatchEntryStatus? status,
    PlayerEntity? playerA,
    bool clearPlayerA = false,
    PlayerEntity? playerB,
    bool clearPlayerB = false,
    Discipline? discipline,
    MatchRound? round,
    CourtEntity? court,
    DateTime? scheduledAt,
    int? bestOf,
    int? pointsPerSet,
    bool? hawkeye,
    bool? broadcast,
    bool? coaching,
    MatchSession? session,
    int? durationMin,
    String? referee,
    String? lineJudge,
    String? notes,
    List<PlayerEntity>? playerOptions,
    List<CourtEntity>? courtOptions,
    Map<String, int>? stats,
    String? createdMatchId,
    String? errorMessage,
    bool clearError = false,
  }) =>
      MatchEntryState(
        status: status ?? this.status,
        playerA: clearPlayerA ? null : (playerA ?? this.playerA),
        playerB: clearPlayerB ? null : (playerB ?? this.playerB),
        discipline: discipline ?? this.discipline,
        round: round ?? this.round,
        court: court ?? this.court,
        scheduledAt: scheduledAt ?? this.scheduledAt,
        bestOf: bestOf ?? this.bestOf,
        pointsPerSet: pointsPerSet ?? this.pointsPerSet,
        hawkeye: hawkeye ?? this.hawkeye,
        broadcast: broadcast ?? this.broadcast,
        coaching: coaching ?? this.coaching,
        session: session ?? this.session,
        durationMin: durationMin ?? this.durationMin,
        referee: referee ?? this.referee,
        lineJudge: lineJudge ?? this.lineJudge,
        notes: notes ?? this.notes,
        playerOptions: playerOptions ?? this.playerOptions,
        courtOptions: courtOptions ?? this.courtOptions,
        stats: stats ?? this.stats,
        createdMatchId: createdMatchId ?? this.createdMatchId,
        errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      );

  @override
  List<Object?> get props => [
        status, playerA, playerB, discipline, round, court,
        scheduledAt, bestOf, pointsPerSet, hawkeye, broadcast, coaching,
        session, durationMin, referee, lineJudge, notes,
        playerOptions, courtOptions, stats, createdMatchId, errorMessage,
      ];
}
