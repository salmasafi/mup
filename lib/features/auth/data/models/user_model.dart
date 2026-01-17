import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.name,
    required super.email,
    super.phoneNumber,
    super.nationality,
    super.departmentId,
    super.extensionNumber,
    super.homeAddress,
    super.personalEmail,
    required super.appId,
    required super.role,
    required super.deleted,
    required super.verified,
    super.signatureMime,
    super.signaturePath,
    super.signatureUploadedAt,
    super.departmentName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String?,
      nationality: json['nationality'] as String?,
      departmentId: json['department_id'] as int?,
      extensionNumber: json['extension_number'] as String?,
      homeAddress: json['Home_Address'] as String?,
      personalEmail: json['Personal_Email'] as String?,
      appId: json['app_id'] as int? ?? 0,
      role: json['role'] as String? ?? 'user',
      deleted: json['deleted'] as bool? ?? false,
      verified: json['verified'] as bool? ?? false,
      signatureMime: json['signature_mime'] as String?,
      signaturePath: json['signature_path'] as String?,
      signatureUploadedAt: json['signature_uploaded_at'] != null
          ? DateTime.tryParse(json['signature_uploaded_at'] as String)
          : null,
      departmentName: json['department_name'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      'nationality': nationality,
      'department_id': departmentId,
      'extension_number': extensionNumber,
      'Home_Address': homeAddress,
      'Personal_Email': personalEmail,
      'app_id': appId,
      'role': role,
      'deleted': deleted,
      'verified': verified,
      'signature_mime': signatureMime,
      'signature_path': signaturePath,
      'signature_uploaded_at': signatureUploadedAt?.toIso8601String(),
      'department_name': departmentName,
    };
  }
}
