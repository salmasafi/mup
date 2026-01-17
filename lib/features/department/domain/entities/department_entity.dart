import 'package:equatable/equatable.dart';

class Department extends Equatable {
  final int id;
  final String name;
  final String description;
  final int appId;
  final int managerId;

  const Department({
    required this.id,
    required this.name,
    required this.description,
    required this.appId,
    required this.managerId,
  });

  @override
  List<Object?> get props => [id, name, description, appId, managerId];
}
