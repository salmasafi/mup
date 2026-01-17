import 'package:equatable/equatable.dart';

class Ticket extends Equatable {
  final int id;
  final String title;
  final String description;
  final String status;
  final String priority;
  final String? category;
  final TicketUser createdBy;
  final TicketUser? assignedTo;
  final TicketDepartment? department;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TicketAttachment> attachments;
  final List<TicketComment> comments;

  const Ticket({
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

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    status,
    priority,
    category,
    createdBy,
    assignedTo,
    department,
    createdAt,
    updatedAt,
    attachments,
    comments,
  ];
}

class TicketUser extends Equatable {
  final int id;
  final String name;
  final String email;

  const TicketUser({required this.id, required this.name, required this.email});

  @override
  List<Object?> get props => [id, name, email];
}

class TicketDepartment extends Equatable {
  final int id;
  final String name;

  const TicketDepartment({required this.id, required this.name});

  @override
  List<Object?> get props => [id, name];
}

class TicketAttachment extends Equatable {
  final int id;
  final int ticketId;
  final String fileName;
  final String filePath;
  final DateTime uploadedAt;

  const TicketAttachment({
    required this.id,
    required this.ticketId,
    required this.fileName,
    required this.filePath,
    required this.uploadedAt,
  });

  @override
  List<Object?> get props => [id, ticketId, fileName, filePath, uploadedAt];
}

class TicketComment extends Equatable {
  final int id;
  final int ticketId;
  final TicketUser user;
  final String comment;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TicketComment({
    required this.id,
    required this.ticketId,
    required this.user,
    required this.comment,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    ticketId,
    user,
    comment,
    createdAt,
    updatedAt,
  ];
}
