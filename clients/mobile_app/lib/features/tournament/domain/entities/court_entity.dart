import 'package:equatable/equatable.dart';

class CourtEntity extends Equatable {
  final String id;
  final String name;
  final int capacity;
  final bool isCentre;

  const CourtEntity({
    required this.id,
    required this.name,
    required this.capacity,
    required this.isCentre,
  });

  @override
  List<Object?> get props => [id, name, capacity, isCentre];
}
