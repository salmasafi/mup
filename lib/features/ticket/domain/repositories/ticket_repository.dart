import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/ticket_entity.dart';

abstract class TicketRepository {
  Future<Either<Failure, List<Ticket>>> getTickets({String filterType = 'All'});

  Future<Either<Failure, void>> createTicket(
    Map<String, dynamic> ticketData, {
    List<File>? files,
  });

  Future<Either<Failure, void>> updateTicket(
    int id,
    Map<String, dynamic> updateData, {
    List<File>? files,
  });

  Future<Either<Failure, void>> deleteTicket(int id);

  Future<Either<Failure, void>> addComment(String ticketId, String commentText);

  Future<Either<Failure, void>> updateComment(int commentId, String newText);

  Future<Either<Failure, void>> deleteComment(int commentId);

  Future<Either<Failure, void>> deleteAttachment(int attachmentId);

  Future<Either<Failure, String>> downloadAttachment(
    String fileUrl,
    String fileName,
  );
}
