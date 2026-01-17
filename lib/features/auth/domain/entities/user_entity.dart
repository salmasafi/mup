import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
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

  const UserEntity({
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
