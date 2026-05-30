import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../tournament/domain/entities/court_entity.dart';
import '../../../tournament/domain/entities/match_entity.dart';
import '../../../tournament/domain/entities/player_entity.dart';
import '../../domain/usecases/create_match_usecase.dart';
import '../../domain/usecases/get_courts_usecase.dart';
import '../../domain/usecases/get_players_usecase.dart';
import 'match_entry_state.dart';

class MatchEntryCubit extends Cubit<MatchEntryState> {
  final GetPlayersUsecase _getPlayers;
  final GetCourtsUsecase _getCourts;
  final CreateMatchUsecase _createMatch;

  MatchEntryCubit({
    required GetPlayersUsecase getPlayers,
    required GetCourtsUsecase getCourts,
    required CreateMatchUsecase createMatch,
  })  : _getPlayers = getPlayers,
        _getCourts = getCourts,
        _createMatch = createMatch,
        super(MatchEntryState(scheduledAt: _defaultDate()));

  static DateTime _defaultDate() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1, 20, 0);
  }

  Future<void> init() async {
    emit(state.copyWith(status: MatchEntryStatus.loading));
    try {
      final courts = await _getCourts();
      emit(state.copyWith(
        status: MatchEntryStatus.ready,
        courtOptions: courts,
        court: courts.isNotEmpty ? courts.first : null,
      ));
    } catch (e) {
      emit(state.copyWith(status: MatchEntryStatus.ready));
    }
  }

  Future<void> searchPlayers(String query) async {
    try {
      final players = await _getPlayers(query: query);
      emit(state.copyWith(playerOptions: players));
    } catch (_) {}
  }

  void selectPlayerA(PlayerEntity player) =>
      emit(state.copyWith(playerA: player, playerOptions: []));

  void selectPlayerB(PlayerEntity player) =>
      emit(state.copyWith(playerB: player, playerOptions: []));

  void clearPlayerA() => emit(state.copyWith(clearPlayerA: true));
  void clearPlayerB() => emit(state.copyWith(clearPlayerB: true));

  void setDiscipline(Discipline d) => emit(state.copyWith(discipline: d));
  void setRound(MatchRound r) => emit(state.copyWith(round: r));
  void setCourt(CourtEntity c) => emit(state.copyWith(court: c));
  void setScheduledAt(DateTime dt) => emit(state.copyWith(scheduledAt: dt));
  void setBestOf(int v) => emit(state.copyWith(bestOf: v));
  void setPointsPerSet(int v) => emit(state.copyWith(pointsPerSet: v));
  void toggleHawkeye() => emit(state.copyWith(hawkeye: !state.hawkeye));
  void toggleBroadcast() => emit(state.copyWith(broadcast: !state.broadcast));
  void toggleCoaching() => emit(state.copyWith(coaching: !state.coaching));
  void setSession(MatchSession s) => emit(state.copyWith(session: s));
  void setDurationMin(int v) => emit(state.copyWith(durationMin: v));
  void setReferee(String v) => emit(state.copyWith(referee: v));
  void setLineJudge(String v) => emit(state.copyWith(lineJudge: v));
  void setNotes(String v) => emit(state.copyWith(notes: v));

  Future<void> submit({bool publish = false}) async {
    if (!state.isValid) return;
    emit(state.copyWith(status: MatchEntryStatus.submitting, clearError: true));
    try {
      final id = await _createMatch(
        playerAId: state.playerA!.id,
        playerBId: state.playerB!.id,
        courtId: state.court!.id,
        discipline: state.discipline,
        round: state.round,
        scheduledAt: state.scheduledAt,
        bestOf: state.bestOf,
        pointsPerSet: state.pointsPerSet,
        hawkeye: state.hawkeye,
        broadcast: state.broadcast,
        coaching: state.coaching,
        session: state.session,
        durationMin: state.durationMin,
        referee: state.referee.isEmpty ? null : state.referee,
        lineJudge: state.lineJudge.isEmpty ? null : state.lineJudge,
        notes: state.notes.isEmpty ? null : state.notes,
        publish: publish,
      );
      emit(state.copyWith(
        status: MatchEntryStatus.success,
        createdMatchId: id,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MatchEntryStatus.failure,
        errorMessage: e.toString(),
      ));
    }
  }
}
