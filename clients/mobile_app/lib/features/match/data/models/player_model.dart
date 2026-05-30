import '../../../tournament/domain/entities/player_entity.dart';

class PlayerModel {
  final String id;
  final String fullName;
  final String country;
  final int seed;
  final int worldRank;
  final String handedness;
  final int age;

  const PlayerModel({
    required this.id,
    required this.fullName,
    required this.country,
    required this.seed,
    required this.worldRank,
    required this.handedness,
    required this.age,
  });

  factory PlayerModel.fromJson(Map<String, dynamic> json) => PlayerModel(
        id: json['id'] as String,
        fullName: json['full_name'] as String,
        country: json['country'] as String,
        seed: (json['seed'] as num?)?.toInt() ?? 0,
        worldRank: (json['world_rank'] as num?)?.toInt() ?? 0,
        handedness: json['handedness'] as String? ?? 'right',
        age: (json['age'] as num?)?.toInt() ?? 0,
      );

  PlayerEntity toEntity() => PlayerEntity(
        id: id,
        fullName: fullName,
        country: country,
        seed: seed,
        worldRank: worldRank,
        handedness: handedness == 'left' ? Handedness.left : Handedness.right,
        age: age,
      );
}
