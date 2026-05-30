import 'package:equatable/equatable.dart';

enum Handedness { left, right }

class PlayerEntity extends Equatable {
  final String id;
  final String fullName;
  final String country;
  final int seed;
  final int worldRank;
  final Handedness handedness;
  final int age;

  const PlayerEntity({
    required this.id,
    required this.fullName,
    required this.country,
    required this.seed,
    required this.worldRank,
    required this.handedness,
    required this.age,
  });

  String get initials {
    final parts = fullName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.substring(0, fullName.length.clamp(0, 2)).toUpperCase();
  }

  @override
  List<Object?> get props => [id, fullName, country, seed, worldRank, handedness, age];
}
