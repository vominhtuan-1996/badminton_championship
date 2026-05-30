import 'package:equatable/equatable.dart';

enum OfficialRole { umpire, serviceJudge, technicalSupport }

class OfficialEntity extends Equatable {
  final String id;
  final String fullName;
  final OfficialRole role;
  final String certification;

  const OfficialEntity({
    required this.id,
    required this.fullName,
    required this.role,
    required this.certification,
  });

  @override
  List<Object?> get props => [id, fullName, role, certification];
}
