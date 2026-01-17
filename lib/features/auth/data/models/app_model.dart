import '../../domain/entities/app_entity.dart';

class AppModel extends AppEntity {
  const AppModel({
    required super.id,
    required super.name,
    required super.phoneNumber,
    required super.subdomain,
    required super.ownerId,
    required super.ownerName,
  });

  factory AppModel.fromJson(Map<String, dynamic> json) {
    return AppModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      subdomain: json['subdomain'] as String? ?? '',
      ownerId: json['owner_id'] as int? ?? 0,
      ownerName: json['owner_name'] as String? ?? '',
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
}
