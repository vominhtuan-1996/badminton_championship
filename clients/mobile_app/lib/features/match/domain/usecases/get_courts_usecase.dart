import '../../../tournament/domain/entities/court_entity.dart';
import '../repositories/match_repository.dart';

class GetCourtsUsecase {
  final MatchRepository repository;
  GetCourtsUsecase(this.repository);

  Future<List<CourtEntity>> call() => repository.getCourts();
}
