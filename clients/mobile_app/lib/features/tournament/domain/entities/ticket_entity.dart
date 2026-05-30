import 'package:equatable/equatable.dart';
import 'court_entity.dart';

enum TicketTier { a, b, c, d, e }

class TicketEntity extends Equatable {
  final String id;
  final String userId;
  final TicketTier tier;
  final List<DateTime> validDates;
  final CourtEntity court;
  final String seat;
  final double priceUsd;
  final String qrCode;

  const TicketEntity({
    required this.id,
    required this.userId,
    required this.tier,
    required this.validDates,
    required this.court,
    required this.seat,
    required this.priceUsd,
    required this.qrCode,
  });

  @override
  List<Object?> get props => [id, userId, tier, validDates, court, seat, priceUsd, qrCode];
}
