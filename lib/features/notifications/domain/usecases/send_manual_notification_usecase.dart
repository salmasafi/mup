import 'package:injectable/injectable.dart';
import '../repositories/notifications_repository.dart';

@injectable
class SendManualNotificationUseCase {
  final NotificationsRepository repository;

  SendManualNotificationUseCase(this.repository);

  Future<void> call({
    required String type,
    required String title,
    required String message,
    required List<int> userIds,
    Map<String, dynamic>? data,
  }) async {
    return repository.sendNotification(
      type: type,
      title: title,
      message: message,
      userIds: userIds,
      data: data,
    );
  }
}
