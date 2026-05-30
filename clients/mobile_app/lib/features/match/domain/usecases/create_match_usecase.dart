import '../../../tournament/domain/entities/match_entity.dart';
import '../repositories/match_repository.dart';

class CreateMatchUsecase {
  final MatchRepository repository;
  CreateMatchUsecase(this.repository);

  Future<String> call({
    required String playerAId,
    required String playerBId,
    required String courtId,
    required Discipline discipline,
    required MatchRound round,
    required DateTime scheduledAt,
    required int bestOf,
    required int pointsPerSet,
    required bool hawkeye,
    required bool broadcast,
    required bool coaching,
    required MatchSession session,
    required int durationMin,
    String? referee,
    String? lineJudge,
    String? notes,
    bool publish = false,
  }) =>
      repository.createMatch(
        playerAId: playerAId,
        playerBId: playerBId,
        courtId: courtId,
        discipline: discipline,
        round: round,
        scheduledAt: scheduledAt,
        bestOf: bestOf,
        pointsPerSet: pointsPerSet,
        hawkeye: hawkeye,
        broadcast: broadcast,
        coaching: coaching,
        session: session,
        durationMin: durationMin,
        referee: referee,
        lineJudge: lineJudge,
        notes: notes,
        publish: publish,
      );
}
