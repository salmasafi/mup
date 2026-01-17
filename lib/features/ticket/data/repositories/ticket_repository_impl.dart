import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/ticket_entity.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../datasources/ticket_remote_data_source.dart';

@LazySingleton(as: TicketRepository)
class TicketRepositoryImpl implements TicketRepository {
  final TicketRemoteDataSource remoteDataSource;

  TicketRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, List<Ticket>>> getTickets({
    String filterType = 'All',
  }) async {
    try {
      final result = await remoteDataSource.getTickets(filterType);
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> createTicket(
    Map<String, dynamic> ticketData, {
    List<File>? files,
  }) async {
    try {
      await remoteDataSource.createTicket(ticketData, files);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateTicket(
    int id,
    Map<String, dynamic> updateData, {
    List<File>? files,
  }) async {
    try {
      await remoteDataSource.updateTicket(id, updateData, files);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteTicket(int id) async {
    try {
      await remoteDataSource.deleteTicket(id);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addComment(
    String ticketId,
    String commentText,
  ) async {
    try {
      await remoteDataSource.addComment(ticketId, commentText);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateComment(
    int commentId,
    String newText,
  ) async {
    try {
      await remoteDataSource.updateComment(commentId, newText);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteComment(int commentId) async {
    try {
      await remoteDataSource.deleteComment(commentId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAttachment(int attachmentId) async {
    try {
      await remoteDataSource.deleteAttachment(attachmentId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> downloadAttachment(
    String fileUrl,
    String fileName,
  ) async {
    try {
      final path = await remoteDataSource.downloadAttachment(fileUrl, fileName);
      return Right(path);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
