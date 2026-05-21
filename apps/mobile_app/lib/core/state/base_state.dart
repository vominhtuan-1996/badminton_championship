import 'package:equatable/equatable.dart';

/// Base state class for all state management
abstract class BaseState extends Equatable {
  const BaseState();

  @override
  List<Object?> get props => [];
}
