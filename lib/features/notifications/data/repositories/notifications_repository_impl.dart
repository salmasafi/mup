import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_data_source.dart';
import '../datasources/notifications_websocket_data_source.dart';
import '../models/notification_model.dart';

@LazySingleton(as: NotificationsRepository)
class NotificationsRepositoryImpl implements NotificationsRepository {
  final NotificationsRemoteDataSource remoteDataSource;
  final NotificationsWebSocketDataSource webSocketDataSource;

  NotificationsRepositoryImpl({
    required this.remoteDataSource,
    required this.webSocketDataSource,
  });

  @override
  Future<Either<Failure, List<NotificationEntity>>> getNotifications({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final result = await remoteDataSource.getNotifications(
        limit: limit,
        offset: offset,
      );
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getUnreadCount() async {
    try {
      final result = await remoteDataSource.getUnreadCount();
      return Right(result);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String notificationId) async {
    try {
      await remoteDataSource.markAsRead(notificationId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAllAsRead() async {
    try {
      await remoteDataSource.markAllAsRead();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<void> sendNotification({
    required String type,
    required String title,
    required String message,
    required List<int> userIds,
    Map<String, dynamic>? data,
  }) async {
    try {
      await remoteDataSource.sendNotification(
        type: type,
        title: title,
        message: message,
        userIds: userIds,
        data: data,
      );
    } catch (e) {
      // We don't return Either here to keep it simple for the workaround,
      // but we could if needed. For now, just let it fail or log.
    }
  }

  @override
  Stream<NotificationEntity> get notificationStream =>
      webSocketDataSource.notificationStream;

  @override
  void debugAddNotification(NotificationEntity notification) {
    // Manually convert Entity to Model for the data source
    // This is clean because we're in the Data Layer here.
    final model = NotificationModel(
      id: notification.id,
      type: notification.type,
      title: notification.title,
      message: notification.message,
      data: notification.data,
      createdAt: notification.createdAt,
      isRead: notification.isRead,
    );
    webSocketDataSource.debugAddNotification(model);
  }

  @override
  Stream<String> get notificationReadStream =>
      webSocketDataSource.notificationReadStream;

  @override
  Stream<void> get allNotificationsReadStream =>
      webSocketDataSource.allNotificationsReadStream;

  @override
  Future<Either<Failure, void>> connectWebSocket(int userId, int appId) async {
    try {
      await webSocketDataSource.connect(userId, appId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<void> disconnectWebSocket() async {
    await webSocketDataSource.disconnect();
  }
}
