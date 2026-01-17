// ticket_model.dart
class TicketModel {
  final int id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String? category;
  final UserInfo createdBy;
  final UserInfo? assignedTo;
  final Department? department;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TicketAttachment> attachments;
  final List<TicketComment> comments;

  TicketModel({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.priority,
    this.category,
    required this.createdBy,
    this.assignedTo,
    this.department,
    required this.createdAt,
    required this.updatedAt,
    required this.attachments,
    required this.comments,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['ticket_id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'Open',
      priority: json['priority'] ?? 'Medium',
      category: json['category'],
      createdBy: UserInfo.fromJson(
        json['created_by'] is Map<String, dynamic> ? json['created_by'] : {},
      ),
      assignedTo:
          json['assigned_to'] != null &&
              json['assigned_to'] is Map<String, dynamic>
          ? UserInfo.fromJson(json['assigned_to'])
          : null,
      department:
          json['department'] != null &&
              json['department'] is Map<String, dynamic>
          ? Department.fromJson(json['department'])
          : null,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      attachments:
          (json['attachments'] as List<dynamic>?)
              ?.map((e) => TicketAttachment.fromJson(e))
              .toList() ??
          [],
      comments:
          (json['comments'] as List<dynamic>?)
              ?.map((e) => TicketComment.fromJson(e))
              .toList() ??
          [],
    );
  }
}

// إضافة كلاس للمرفقات
class TicketAttachment {
  final int id;
  final int ticketId;
  final String fileName;
  final String filePath;
  final DateTime uploadedAt;

  TicketAttachment({
    required this.id,
    required this.ticketId,
    required this.fileName,
    required this.filePath,
    required this.uploadedAt,
  });

  factory TicketAttachment.fromJson(Map<String, dynamic> json) {
    return TicketAttachment(
      id: json['attachment_id'] ?? 0,
      ticketId: json['ticket_id'] ?? 0,
      fileName: json['file_name'] ?? '',
      filePath: json['file_path'] ?? '',
      uploadedAt:
          DateTime.tryParse(json['uploaded_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  // رابط التحميل الكامل
  String get downloadUrl => 'https://your-api-url.com/$filePath';
}

class TicketComment {
  final int id;
  final int ticketId;
  final UserInfo user;
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  TicketComment({
    required this.id,
    required this.ticketId,
    required this.user,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TicketComment.fromJson(Map<String, dynamic> json) {
    return TicketComment(
      id: json['comment_id'] ?? 0,
      ticketId: json['ticket_id'] ?? 0,
      user: UserInfo.fromJson(
        json['user'] is Map<String, dynamic> ? json['user'] : {},
      ),
      comment: json['comment'] ?? '',
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class UserInfo {
  final int id;
  final String name;
  final String email;

  UserInfo({required this.id, required this.name, required this.email});

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class Department {
  final int id;
  final String name;

  Department({required this.id, required this.name});

  factory Department.fromJson(Map<String, dynamic> json) {
    return Department(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
}
