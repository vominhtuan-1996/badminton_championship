import 'package:equatable/equatable.dart';

enum NotificationKind { matchReminder, resultUpdate, scheduleChange }

class NotificationEntity extends Equatable {
  final String id;
  final String userId;
  final String matchId;
  final NotificationKind kind;
  final DateTime sentAt;

  const NotificationEntity({
    required this.id,
    required this.userId,
    required this.matchId,
    required this.kind,
    required this.sentAt,
  });

  @override
  List<Object?> get props => [id, userId, matchId, kind, sentAt];
}
