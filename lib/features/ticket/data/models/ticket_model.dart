import '../../domain/entities/ticket_entity.dart';

class TicketModel extends Ticket {
  const TicketModel({
    required super.id,
    required super.title,
    required super.description,
    required super.status,
    required super.priority,
    super.category,
    required super.createdBy,
    super.assignedTo,
    super.department,
    required super.createdAt,
    required super.updatedAt,
    required super.attachments,
    required super.comments,
  });

  factory TicketModel.fromJson(Map<String, dynamic> json) {
    return TicketModel(
      id: json['ticket_id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? 'Open',
      priority: json['priority'] ?? 'Medium',
      category: json['category'],
      createdBy: TicketUserModel.fromJson(
        json['created_by'] is Map<String, dynamic> ? json['created_by'] : {},
      ),
      assignedTo:
          json['assigned_to'] != null &&
              json['assigned_to'] is Map<String, dynamic>
          ? TicketUserModel.fromJson(json['assigned_to'])
          : null,
      department:
          json['department'] != null &&
              json['department'] is Map<String, dynamic>
          ? TicketDepartmentModel.fromJson(json['department'])
          : null,
      createdAt:
          DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt:
          DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      attachments:
          (json['attachments'] as List<dynamic>?)
              ?.map((e) => TicketAttachmentModel.fromJson(e))
              .toList() ??
          [],
      comments:
          (json['comments'] as List<dynamic>?)
              ?.map((e) => TicketCommentModel.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class TicketUserModel extends TicketUser {
  const TicketUserModel({
    required super.id,
    required super.name,
    required super.email,
  });

  factory TicketUserModel.fromJson(Map<String, dynamic> json) {
    return TicketUserModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class TicketDepartmentModel extends TicketDepartment {
  const TicketDepartmentModel({required super.id, required super.name});

  factory TicketDepartmentModel.fromJson(Map<String, dynamic> json) {
    return TicketDepartmentModel(id: json['id'] ?? 0, name: json['name'] ?? '');
  }
}

class TicketAttachmentModel extends TicketAttachment {
  const TicketAttachmentModel({
    required super.id,
    required super.ticketId,
    required super.fileName,
    required super.filePath,
    required super.uploadedAt,
  });

  factory TicketAttachmentModel.fromJson(Map<String, dynamic> json) {
    return TicketAttachmentModel(
      id: json['attachment_id'] ?? 0,
      ticketId: json['ticket_id'] ?? 0,
      fileName: json['file_name'] ?? '',
      filePath: json['file_path'] ?? '',
      uploadedAt:
          DateTime.tryParse(json['uploaded_at']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class TicketCommentModel extends TicketComment {
  const TicketCommentModel({
    required super.id,
    required super.ticketId,
    required super.user,
    required super.comment,
    required super.createdAt,
    required super.updatedAt,
  });

  factory TicketCommentModel.fromJson(Map<String, dynamic> json) {
    return TicketCommentModel(
      id: json['comment_id'] ?? 0,
      ticketId: json['ticket_id'] ?? 0,
      user: TicketUserModel.fromJson(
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
