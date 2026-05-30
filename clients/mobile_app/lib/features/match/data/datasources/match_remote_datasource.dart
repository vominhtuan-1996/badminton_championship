import 'package:supabase_flutter/supabase_flutter.dart' hide Session;

import '../../../tournament/domain/entities/match_entity.dart';
import '../models/court_model.dart';
import '../models/player_model.dart';

class MatchRemoteDatasource {
  final SupabaseClient supabase;

  MatchRemoteDatasource({required this.supabase});

  Future<List<PlayerModel>> getPlayers({String query = ''}) async {
    final data = await supabase.rpc(
      'get_players_list',
      params: {'search_query': query},
    ) as List<dynamic>;
    return data.map((e) => PlayerModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<CourtModel>> getCourts() async {
    final data = await supabase.rpc('get_courts_list') as List<dynamic>;
    return data.map((e) => CourtModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Map<String, int>> getScheduleStats() async {
    final data = await supabase.rpc('get_schedule_stats') as List<dynamic>;
    if (data.isEmpty) return {'players': 0, 'courts': 0, 'week': 0, 'drafts': 0};
    final row = data.first as Map<String, dynamic>;
    return {
      'players': (row['total_players'] as num?)?.toInt() ?? 0,
      'courts':  (row['total_courts']  as num?)?.toInt() ?? 0,
      'week':    (row['matches_week']   as num?)?.toInt() ?? 0,
      'drafts':  (row['draft_count']    as num?)?.toInt() ?? 0,
    };
  }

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
  }) async {
    final data = await supabase.rpc('create_match', params: {
      'p_player_a_id':    playerAId,
      'p_player_b_id':    playerBId,
      'p_court_id':       courtId,
      'p_discipline':     _disciplineToDb(discipline),
      'p_round':          _roundToDb(round),
      'p_scheduled_at':   scheduledAt.toIso8601String(),
      'p_best_of':        bestOf,
      'p_points_per_set': pointsPerSet,
      'p_hawkeye':        hawkeye,
      'p_broadcast':      broadcast,
      'p_coaching':       coaching,
      'p_session':        _sessionToDb(session),
      'p_duration_min':   durationMin,
      'p_referee':        referee,
      'p_line_judge':     lineJudge,
      'p_notes':          notes,
      'p_publish':        publish,
    }) as List<dynamic>;

    if (data.isEmpty) throw Exception('create_match returned empty');
    final row = data.first as Map<String, dynamic>;
    final status = row['status'] as String;
    if (status.startsWith('error:')) throw Exception(status);
    return row['match_id'] as String;
  }

  String _disciplineToDb(Discipline d) {
    switch (d) {
      case Discipline.mensSingles:   return 'MS';
      case Discipline.womensSingles: return 'WS';
      case Discipline.mensDoubles:   return 'MD';
      case Discipline.womensDoubles: return 'WD';
      case Discipline.mixedDoubles:  return 'XD';
    }
  }

  String _roundToDb(MatchRound r) {
    switch (r) {
      case MatchRound.r128:   return 'r128';
      case MatchRound.r64:    return 'r64';
      case MatchRound.r32:    return 'r32';
      case MatchRound.r16:    return 'r16';
      case MatchRound.qf:     return 'qf';
      case MatchRound.sf:     return 'sf';
      case MatchRound.final_: return 'final';
      case MatchRound.bronze: return 'bronze';
    }
  }

  String _sessionToDb(MatchSession s) {
    switch (s) {
      case MatchSession.morning:   return 'morning';
      case MatchSession.afternoon: return 'afternoon';
      case MatchSession.evening:   return 'evening';
    }
  }
}
