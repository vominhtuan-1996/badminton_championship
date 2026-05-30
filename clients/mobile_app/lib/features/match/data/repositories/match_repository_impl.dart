import '../../../tournament/domain/entities/court_entity.dart';
import '../../../tournament/domain/entities/match_entity.dart';
import '../../../tournament/domain/entities/player_entity.dart';
import '../../domain/repositories/match_repository.dart';
import '../datasources/match_remote_datasource.dart';

class MatchRepositoryImpl implements MatchRepository {
  final MatchRemoteDatasource remoteDatasource;

  MatchRepositoryImpl({required this.remoteDatasource});

  @override
  Future<List<PlayerEntity>> getPlayers({String query = ''}) async {
    final models = await remoteDatasource.getPlayers(query: query);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<CourtEntity>> getCourts() async {
    final models = await remoteDatasource.getCourts();
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Map<String, int>> getScheduleStats() =>
      remoteDatasource.getScheduleStats();

  @override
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
  }) =>
      remoteDatasource.createMatch(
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
