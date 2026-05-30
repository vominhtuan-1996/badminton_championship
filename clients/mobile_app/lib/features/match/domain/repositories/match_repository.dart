import '../../../tournament/domain/entities/court_entity.dart';
import '../../../tournament/domain/entities/match_entity.dart';
import '../../../tournament/domain/entities/player_entity.dart';

abstract class MatchRepository {
  Future<List<PlayerEntity>> getPlayers({String query = ''});
  Future<List<CourtEntity>> getCourts();
  Future<Map<String, int>> getScheduleStats();
  Future<String> createMatch({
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
  });
}
