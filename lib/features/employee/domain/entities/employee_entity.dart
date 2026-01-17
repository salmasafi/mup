import 'package:equatable/equatable.dart';
import '../../../department/domain/entities/department_entity.dart';

class Employee extends Equatable {
  final int id;
  final String name;
  final String email;
  final String phoneNumber;
  final String? password;
  final String nationality;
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
  final String? signatureUploadedAt;
  final Department? department;

  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    this.password,
    required this.nationality,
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
    this.department,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    phoneNumber,
    password,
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
    department,
  ];
}
