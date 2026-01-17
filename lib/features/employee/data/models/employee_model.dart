import '../../../department/data/models/department_model.dart';
import '../../domain/entities/employee_entity.dart';

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.name,
    required super.email,
    required super.phoneNumber,
    super.password,
    required super.nationality,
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
    super.department,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phoneNumber: json['phone_number'] as String? ?? '',
      password: json['password'] as String?,
      nationality: json['nationality'] as String? ?? '',
      departmentId: json['department_id'] as int?,
      extensionNumber: json['extension_number'] as String?,
      homeAddress: json['Home_Address'] as String?,
      personalEmail: json['Personal_Email'] as String?,
      appId: json['app_id'] as int? ?? 0,
      role: json['role'] as String? ?? 'employee',
      deleted: json['deleted'] as bool? ?? false,
      verified: json['verified'] as bool? ?? false,
      signatureMime: json['signature_mime'] as String?,
      signaturePath: json['signature_path'] as String?,
      signatureUploadedAt: json['signature_uploaded_at'] as String?,
      department:
          json['department'] != null &&
              json['department'] is Map<String, dynamic>
          ? DepartmentModel.fromJson(json['department'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone_number': phoneNumber,
      if (password != null) 'password': password,
      'nationality': nationality,
      if (departmentId != null) 'department_id': departmentId,
      if (extensionNumber != null) 'extension_number': extensionNumber,
      if (homeAddress != null) 'Home_Address': homeAddress,
      if (personalEmail != null) 'Personal_Email': personalEmail,
      'app_id': appId,
      'role': role,
      'deleted': deleted,
      'verified': verified,
      if (signatureMime != null) 'signature_mime': signatureMime,
      if (signaturePath != null) 'signature_path': signaturePath,
      if (signatureUploadedAt != null)
        'signature_uploaded_at': signatureUploadedAt,
    };
  }
}
