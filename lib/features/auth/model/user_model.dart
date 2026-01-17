import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final int id;
  final String name;
  final String email;
  final String? phoneNumber;
  final String? nationality;
  final int? departmentId;
  final String? extensionNumber;
  final String? homeAddress;
  final String? personalEmail;
  final int appId;
  final String role;
  final bool deleted;
  final bool verified;
  final String? signatureMime;
  final String? signaturePath;
  final DateTime? signatureUploadedAt;
  final String? departmentName;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phoneNumber,
    this.nationality,
    this.departmentId,
    this.extensionNumber,
    this.homeAddress,
    this.personalEmail,
    required this.appId,
    required this.role,
    required this.deleted,
    required this.verified,
    this.signatureMime,
    this.signaturePath,
    this.signatureUploadedAt,
    this.departmentName,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      phoneNumber: json['phone_number'] as String?,
      nationality: json['nationality'] as String?,
      departmentId: json['department_id'] as int?,
      extensionNumber: json['extension_number'] as String?,
      homeAddress: json['Home_Address'] as String?,
      personalEmail: json['Personal_Email'] as String?,
      appId: json['app_id'] as int,
      role: json['role'] as String,
      deleted: json['deleted'] as bool,
      verified: json['verified'] as bool,
      signatureMime: json['signature_mime'] as String?,
      signaturePath: json['signature_path'] as String?,
      signatureUploadedAt: json['signature_uploaded_at'] != null
          ? DateTime.parse(json['signature_uploaded_at'] as String)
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

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phoneNumber,
    nationality,
    departmentId,
    extensionNumber,
    homeAddress,
    personalEmail,
    appId,
    role,
    deleted,
    verified,
    signatureMime,
    signaturePath,
    signatureUploadedAt,
    departmentName,
  ];
}

