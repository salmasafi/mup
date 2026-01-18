import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../domain/usecases/get_tickets_usecase.dart';
import '../../domain/usecases/manage_ticket_usecase.dart';
import '../../domain/usecases/misc_ticket_usecase.dart';
import 'ticket_state.dart';
export 'ticket_state.dart';

@injectable
class TicketCubit extends Cubit<TicketState> {
  final GetTicketsUseCase getTicketsUseCase;
  final CreateTicketUseCase createTicketUseCase;
  final UpdateTicketUseCase updateTicketUseCase;
  final DeleteTicketUseCase deleteTicketUseCase;
  final AddCommentUseCase addCommentUseCase;
  final DownloadAttachmentUseCase downloadAttachmentUseCase;

  TicketCubit(
    this.getTicketsUseCase,
    this.createTicketUseCase,
    this.updateTicketUseCase,
    this.deleteTicketUseCase,
    this.addCommentUseCase,
    this.downloadAttachmentUseCase,
  ) : super(TicketInitial());

  Future<void> loadTickets({
    String filterType = 'All',
    bool showLoading = true,
  }) async {
    if (showLoading) emit(TicketLoading());
    final result = await getTicketsUseCase(
      GetTicketsParams(filterType: filterType),
    );
    result.fold((failure) => emit(TicketError(failure.message)), (tickets) {
      final open = tickets.where((t) => t.status == 'Open').length;
      final prog = tickets
          .where((t) => t.status == 'In_Progress' || t.status == 'In Progress')
          .length;
      final closed = tickets.where((t) => t.status == 'Closed').length;
      emit(
        TicketsLoaded(
          tickets,
          openCount: open,
          progressCount: prog,
          closedCount: closed,
        ),
      );
    });
  }

  Future<void> createTicket(
    Map<String, dynamic> ticketData, {
    List<File>? files,
  }) async {
    emit(TicketLoading());
    final result = await createTicketUseCase(
      CreateTicketParams(ticketData: ticketData, files: files),
    );
    result.fold((failure) => emit(TicketError(failure.message)), (_) async {
      emit(const TicketOperationSuccess("Ticket created successfully"));
      await loadTickets(showLoading: false);
    });
  }

  Future<void> updateTicket(
    int id,
    Map<String, dynamic> updateData, {
    List<File>? files,
  }) async {
    if (updateData.containsKey('status') &&
        updateData['status'] == 'In Progress') {
      updateData['status'] = 'In_Progress';
    }
    emit(TicketLoading());
    final result = await updateTicketUseCase(
      UpdateTicketParams(id: id, updateData: updateData, files: files),
    );
    result.fold((failure) => emit(TicketError(failure.message)), (_) async {
      emit(const TicketOperationSuccess("Ticket updated successfully"));
      await loadTickets(showLoading: false);
    });
  }

  Future<void> deleteTicket(int id) async {
    emit(TicketLoading());
    final result = await deleteTicketUseCase(DeleteTicketParams(id));
    result.fold((failure) => emit(TicketError(failure.message)), (_) async {
      emit(const TicketOperationSuccess("Ticket deleted successfully"));
      await loadTickets(showLoading: false);
    });
  }

  Future<void> addComment(String ticketId, String commentText) async {
    emit(TicketLoading());
    final result = await addCommentUseCase(
      AddCommentParams(ticketId: ticketId, commentText: commentText),
    );
    result.fold((failure) => emit(TicketError(failure.message)), (_) async {
      emit(const TicketOperationSuccess("Comment added"));
      await loadTickets(showLoading: false);
    });
  }

  // Define dummy methods for missing usecases to prevent compile errors in UI if they are called
  Future<void> updateComment(int commentId, String newText) async {
    // TODO: Implement UpdateCommentUseCase
    emit(const TicketError("Update comment not implemented yet"));
  }

  Future<void> deleteComment(int commentId) async {
    // TODO: Implement DeleteCommentUseCase
    emit(const TicketError("Delete comment not implemented yet"));
  }

  Future<void> deleteAttachment(int attachmentId) async {
    // TODO: Implement DeleteAttachmentUseCase
    emit(const TicketError("Delete attachment not implemented yet"));
  }

  Future<void> downloadAttachment(String fileUrl, String fileName) async {
    final result = await downloadAttachmentUseCase(
      DownloadAttachmentParams(fileUrl: fileUrl, fileName: fileName),
    );
    result.fold((failure) => emit(TicketError(failure.message)), (path) {
      emit(const TicketOperationSuccess("File downloaded successfully"));
    });
  }
}
