import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/ticket_repository.dart';

@lazySingleton
class CreateTicketUseCase implements UseCase<void, CreateTicketParams> {
  final TicketRepository repository;
  CreateTicketUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(CreateTicketParams params) {
    return repository.createTicket(params.ticketData, files: params.files);
  }
}

@lazySingleton
class UpdateTicketUseCase implements UseCase<void, UpdateTicketParams> {
  final TicketRepository repository;
  UpdateTicketUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(UpdateTicketParams params) {
    return repository.updateTicket(
      params.id,
      params.updateData,
      files: params.files,
    );
  }
}

@lazySingleton
class DeleteTicketUseCase implements UseCase<void, DeleteTicketParams> {
  final TicketRepository repository;
  DeleteTicketUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(DeleteTicketParams params) {
    return repository.deleteTicket(params.id);
  }
}

class CreateTicketParams extends Equatable {
  final Map<String, dynamic> ticketData;
  final List<File>? files;
  const CreateTicketParams({required this.ticketData, this.files});
  @override
  List<Object?> get props => [ticketData, files];
}

class UpdateTicketParams extends Equatable {
  final int id;
  final Map<String, dynamic> updateData;
  final List<File>? files;
  const UpdateTicketParams({
    required this.id,
    required this.updateData,
    this.files,
  });
  @override
  List<Object?> get props => [id, updateData, files];
}

class DeleteTicketParams extends Equatable {
  final int id;
  const DeleteTicketParams(this.id);
  @override
  List<Object?> get props => [id];
}
