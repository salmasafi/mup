import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/ticket_repository.dart';

@lazySingleton
class AddCommentUseCase implements UseCase<void, AddCommentParams> {
  final TicketRepository repository;
  AddCommentUseCase(this.repository);
  @override
  Future<Either<Failure, void>> call(AddCommentParams params) {
    return repository.addComment(params.ticketId, params.commentText);
  }
}

class AddCommentParams extends Equatable {
  final String ticketId;
  final String commentText;
  const AddCommentParams({required this.ticketId, required this.commentText});
  @override
  List<Object?> get props => [ticketId, commentText];
}

// ... Additional UseCases for Update/Delete Comment and Attachments can be added here or strictly separated.
// For brevity and grouping, I will assume the Cubit might call Repository directly for simple actions strictly,
// OR I should implement them all. Clean Arch prefers UseCases.
// I will implement DownloadAttachmentUseCase as it returns a Path (String).

@lazySingleton
class DownloadAttachmentUseCase
    implements UseCase<String, DownloadAttachmentParams> {
  final TicketRepository repository;
  DownloadAttachmentUseCase(this.repository);
  @override
  Future<Either<Failure, String>> call(DownloadAttachmentParams params) {
    return repository.downloadAttachment(params.fileUrl, params.fileName);
  }
}

class DownloadAttachmentParams extends Equatable {
  final String fileUrl;
  final String fileName;
  const DownloadAttachmentParams({
    required this.fileUrl,
    required this.fileName,
  });
  @override
  List<Object?> get props => [fileUrl, fileName];
}
