import 'package:equatable/equatable.dart';

class AppEntity extends Equatable {
  final int id;
  final String name;
  final String phoneNumber;
  final String subdomain;
  final int ownerId;
  final String ownerName;

  const AppEntity({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.subdomain,
    required this.ownerId,
    required this.ownerName,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    phoneNumber,
    subdomain,
    ownerId,
    ownerName,
  ];
}
