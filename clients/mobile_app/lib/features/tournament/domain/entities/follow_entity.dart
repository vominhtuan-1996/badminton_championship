import 'package:equatable/equatable.dart';

// Composite PK: userId + playerId
class FollowEntity extends Equatable {
  final String userId;
  final String playerId;
  final DateTime createdAt;

  const FollowEntity({
    required this.userId,
    required this.playerId,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [userId, playerId];
}
