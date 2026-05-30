import '../../../tournament/domain/entities/court_entity.dart';

class CourtModel {
  final String id;
  final String name;
  final int capacity;
  final bool isCentre;

  const CourtModel({
    required this.id,
    required this.name,
    required this.capacity,
    required this.isCentre,
  });

  factory CourtModel.fromJson(Map<String, dynamic> json) => CourtModel(
        id: json['id'] as String,
        name: json['name'] as String,
        capacity: (json['capacity'] as num?)?.toInt() ?? 0,
        isCentre: json['is_centre'] as bool? ?? false,
      );

  CourtEntity toEntity() => CourtEntity(
        id: id,
        name: name,
        capacity: capacity,
        isCentre: isCentre,
      );
}
