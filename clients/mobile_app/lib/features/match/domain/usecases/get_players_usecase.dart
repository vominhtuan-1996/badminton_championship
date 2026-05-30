import '../../../tournament/domain/entities/player_entity.dart';
import '../repositories/match_repository.dart';

class GetPlayersUsecase {
  final MatchRepository repository;
  GetPlayersUsecase(this.repository);

  Future<List<PlayerEntity>> call({String query = ''}) =>
      repository.getPlayers(query: query);
}
