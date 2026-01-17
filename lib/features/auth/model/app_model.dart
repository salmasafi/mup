import 'package:equatable/equatable.dart';

class AppModel extends Equatable {
  final int id;
  final String name;
  final String phoneNumber;
  final String subdomain;
  final int ownerId;
  final String ownerName;

  const AppModel({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.subdomain,
    required this.ownerId,
    required this.ownerName,
  });

  factory AppModel.fromJson(Map<String, dynamic> json) {
    return AppModel(
      id: json['id'] as int,
      name: json['name'] as String,
      phoneNumber: json['phone_number'] as String,
      subdomain: json['subdomain'] as String,
      ownerId: json['owner_id'] as int,
      ownerName: json['owner_name'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone_number': phoneNumber,
      'subdomain': subdomain,
      'owner_id': ownerId,
      'owner_name': ownerName,
    };
  }

  @override
  List<Object> get props => [
    id,
    name,
    phoneNumber,
    subdomain,
    ownerId,
    ownerName,
  ];
}
