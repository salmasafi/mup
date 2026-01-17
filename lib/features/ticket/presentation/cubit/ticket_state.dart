import 'package:equatable/equatable.dart';

import '../../domain/entities/ticket_entity.dart';

abstract class TicketState extends Equatable {
  const TicketState();

  @override
  List<Object> get props => [];
}

class TicketInitial extends TicketState {}

class TicketLoading extends TicketState {}

class TicketsLoaded extends TicketState {
  final List<Ticket> tickets;
  final int openCount;
  final int progressCount;
  final int closedCount;

  const TicketsLoaded(
    this.tickets, {
    required this.openCount,
    required this.progressCount,
    required this.closedCount,
  });

  @override
  List<Object> get props => [tickets, openCount, progressCount, closedCount];
}

class TicketOperationSuccess extends TicketState {
  final String message;
  const TicketOperationSuccess(this.message);
  @override
  List<Object> get props => [message];
}

class TicketError extends TicketState {
  final String message;
  const TicketError(this.message);
  @override
  List<Object> get props => [message];
}
