import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/notifications_repository.dart';

class MarkAsReadParams {
  final String notificationId;

  const MarkAsReadParams(this.notificationId);
}

@lazySingleton
class MarkAsReadUseCase implements UseCase<void, MarkAsReadParams> {
  final NotificationsRepository repository;

  MarkAsReadUseCase(this.repository);

  @override
  Future<Either<Failure, void>> call(MarkAsReadParams params) {
    return repository.markAsRead(params.notificationId);
  }
}
