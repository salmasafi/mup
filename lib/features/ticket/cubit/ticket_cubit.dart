import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../domain/usecases/get_tickets_usecase.dart';
import '../domain/usecases/manage_ticket_usecase.dart';
import '../domain/usecases/misc_ticket_usecase.dart';
import '../../notifications/domain/usecases/send_manual_notification_usecase.dart';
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
  final SendManualNotificationUseCase sendManualNotificationUseCase;

  TicketCubit(
    this.getTicketsUseCase,
    this.createTicketUseCase,
    this.updateTicketUseCase,
    this.deleteTicketUseCase,
    this.addCommentUseCase,
    this.downloadAttachmentUseCase,
    this.sendManualNotificationUseCase,
  ) : super(TicketInitial());

  Future<void> loadTickets({String filterType = 'All'}) async {
    emit(TicketLoading());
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

      // Manual Workaround: Trigger notification if assigned to someone
      if (ticketData.containsKey('assigned_to') &&
          ticketData['assigned_to'] != null) {
        await sendManualNotificationUseCase(
          type: 'ticket_assigned',
          title: 'New Ticket Assignment',
          message: 'You have been assigned to: ${ticketData['title']}',
          userIds: [ticketData['assigned_to'] as int],
          data: {
            'ticketId': 'new',
          }, // We don't have the ID yet from this usecase response, but we can send 'new'
        );
      }

      await loadTickets();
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
    final result = await updateTicketUseCase(
      UpdateTicketParams(id: id, updateData: updateData, files: files),
    );
    result.fold((failure) => emit(TicketError(failure.message)), (_) async {
      emit(const TicketOperationSuccess("Ticket updated successfully"));

      // Manual Workaround: Trigger notification if assignment changed or status changed
      if (updateData.containsKey('assigned_to') &&
          updateData['assigned_to'] != null) {
        await sendManualNotificationUseCase(
          type: 'ticket_assigned',
          title: 'Ticket Reassigned',
          message:
              'You have been assigned to: ${updateData['title'] ?? 'a ticket'}',
          userIds: [updateData['assigned_to'] as int],
          data: {'ticketId': id.toString()},
        );
      }

      await loadTickets();
    });
  }

  Future<void> deleteTicket(int id) async {
    final result = await deleteTicketUseCase(DeleteTicketParams(id));
    result.fold((failure) => emit(TicketError(failure.message)), (_) async {
      emit(const TicketOperationSuccess("Ticket deleted successfully"));
      await loadTickets();
    });
  }

  Future<void> addComment(String ticketId, String commentText) async {
    final result = await addCommentUseCase(
      AddCommentParams(ticketId: ticketId, commentText: commentText),
    );
    result.fold((failure) => emit(TicketError(failure.message)), (_) async {
      emit(const TicketOperationSuccess("Comment added"));
      await loadTickets();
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
