import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/ticket_entity.dart';
import '../repositories/ticket_repository.dart';

@lazySingleton
class GetTicketsUseCase implements UseCase<List<Ticket>, GetTicketsParams> {
  final TicketRepository repository;

  GetTicketsUseCase(this.repository);

  @override
  Future<Either<Failure, List<Ticket>>> call(GetTicketsParams params) async {
    return await repository.getTickets(filterType: params.filterType);
  }
}

class GetTicketsParams extends Equatable {
  final String filterType;
  const GetTicketsParams({this.filterType = 'All'});

  @override
  List<Object> get props => [filterType];
}
