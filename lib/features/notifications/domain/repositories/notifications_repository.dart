import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/notification_entity.dart';

abstract class NotificationsRepository {
  /// Fetch paginated list of notifications
  Future<Either<Failure, List<NotificationEntity>>> getNotifications({
    int limit = 50,
    int offset = 0,
  });

  /// Get count of unread notifications
  Future<Either<Failure, int>> getUnreadCount();

  /// Mark a specific notification as read
  Future<Either<Failure, void>> markAsRead(String notificationId);

  /// Mark all notifications as read
  Future<Either<Failure, void>> markAllAsRead();

  Future<void> sendNotification({
    required String type,
    required String title,
    required String message,
    required List<int> userIds,
    Map<String, dynamic>? data,
  });

  /// Real-time notification stream from WebSocket
  Stream<NotificationEntity> get notificationStream;

  /// Debug: Simulate receiving a notification
  void debugAddNotification(NotificationEntity notification);

  /// Real-time stream for single notification read events
  Stream<String> get notificationReadStream;

  /// Real-time stream for "all read" events
  Stream<void> get allNotificationsReadStream;

  /// Connect to WebSocket for real-time notifications
  Future<Either<Failure, void>> connectWebSocket(int userId, int appId);

  /// Disconnect WebSocket
  Future<void> disconnectWebSocket();
}
