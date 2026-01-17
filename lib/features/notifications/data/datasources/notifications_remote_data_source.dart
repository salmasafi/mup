import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/errors/failures.dart';
import '../models/notification_model.dart';
import '../../../../core/constants/endpoints.dart';

abstract class NotificationsRemoteDataSource {
  Future<List<NotificationModel>> getNotifications({
    int limit = 50,
    int offset = 0,
  });

  Future<int> getUnreadCount();

  Future<void> markAsRead(String notificationId);

  Future<void> markAllAsRead();
}

@LazySingleton(as: NotificationsRemoteDataSource)
class NotificationsRemoteDataSourceImpl
    implements NotificationsRemoteDataSource {
  final Dio client;

  NotificationsRemoteDataSourceImpl(this.client);

  @override
  Future<List<NotificationModel>> getNotifications({
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      final response = await client.get(
        ApiEndpoints.notifications,
        queryParameters: {'limit': limit, 'offset': offset},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data.map((e) => NotificationModel.fromJson(e)).toList();
        }
        return [];
      } else {
        throw ServerFailure('Failed to fetch notifications');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<int> getUnreadCount() async {
    try {
      final response = await client.get(ApiEndpoints.notificationsCount);
      if (response.statusCode == 200) {
        return response.data['count'] as int;
      } else {
        throw ServerFailure('Failed to fetch unread count');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      final response = await client.put(
        ApiEndpoints.notificationRead(notificationId),
      );
      if (response.statusCode != 200) {
        throw ServerFailure('Failed to mark notification as read');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      final response = await client.put(ApiEndpoints.notificationsReadAll);
      if (response.statusCode != 200) {
        throw ServerFailure('Failed to mark all notifications as read');
      }
    } catch (e) {
      throw ServerFailure(e.toString());
    }
  }
}
