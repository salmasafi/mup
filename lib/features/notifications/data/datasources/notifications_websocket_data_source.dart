import 'dart:async';
import 'dart:developer' as developer;
import 'package:injectable/injectable.dart';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../../../../core/constants/endpoints.dart';
import '../models/notification_model.dart';

abstract class NotificationsWebSocketDataSource {
  Future<void> connect(int userId, int appId);
  Future<void> disconnect();
  Stream<NotificationModel> get notificationStream;
  Stream<String> get notificationReadStream;
  Stream<void> get allNotificationsReadStream;
  void debugAddNotification(NotificationModel notification);
}

@LazySingleton(as: NotificationsWebSocketDataSource)
class NotificationsWebSocketDataSourceImpl
    implements NotificationsWebSocketDataSource {
  IO.Socket? _socket;
  final _notificationController =
      StreamController<NotificationModel>.broadcast();
  final _notificationReadController = StreamController<String>.broadcast();
  final _allNotificationsReadController = StreamController<void>.broadcast();

  int? _currentUserId;

  @override
  Future<void> connect(int userId, int appId) async {
    if (_socket != null && _socket!.connected) {
      if (_currentUserId == userId) {
        developer.log(
          'WebSocket already connected for user $userId',
          name: 'Notifications',
        );
        return;
      } else {
        developer.log(
          'Switching user from $_currentUserId to $userId - Disconnecting old socket',
          name: 'Notifications',
        );
        await disconnect();
      }
    }

    _currentUserId = userId;
    const wsUrl = '${ApiEndpoints.notificationsWebSocket}/notifications';
    developer.log('Connecting to WebSocket: $wsUrl', name: 'Notifications');
    developer.log(
      'Auth params - UserId: $userId, AppId: $appId',
      name: 'Notifications',
    );

    // Use default transports (polling first, then upgrade) for better compatibility
    _socket = IO.io(
      wsUrl,
      IO.OptionBuilder()
          .setTransports(['websocket', 'polling']) // Allow polling fallback
          .setAuth({'userId': userId, 'appId': appId})
          .enableAutoConnect() // Simplified connection
          .build(),
    );

    _socket!.onConnect((_) {
      developer.log(
        '✅ WebSocket connected successfully',
        name: 'Notifications',
      );
      developer.log('   User: $userId, App: $appId', name: 'Notifications');
    });

    _socket!.onConnectError((data) {
      developer.log(
        '❌ WebSocket connection error: $data',
        name: 'Notifications',
      );
      developer.log(
        '   Error details: ${data.toString()}',
        name: 'Notifications',
      );
    });

    _socket!.onError((data) {
      developer.log('❌ WebSocket generic error: $data', name: 'Notifications');
      developer.log(
        '   Error stack: ${StackTrace.current}',
        name: 'Notifications',
      );
    });

    _socket!.on('notification:new', (data) {
      try {
        developer.log(
          '🔔 New Notification Received: $data',
          name: 'Notifications',
        );
        // Ensure data is a Map
        if (data is Map<String, dynamic>) {
          final notification = NotificationModel.fromJson(data);
          _notificationController.add(notification);
          developer.log(
            '✅ Notification parsed and added to stream',
            name: 'Notifications',
          );
        } else {
          developer.log(
            '⚠️ Received notification data is not a Map: $data',
            name: 'Notifications',
          );
        }
      } catch (e, stack) {
        developer.log(
          '❌ Error parsing notification: $e',
          name: 'Notifications',
        );
        developer.log('   Stack trace: $stack', name: 'Notifications');
      }
    });

    _socket!.on('notification:read', (data) {
      try {
        developer.log(
          '📖 Notification Read Event: $data',
          name: 'Notifications',
        );
        if (data is Map<String, dynamic> && data['notificationId'] != null) {
          _notificationReadController.add(data['notificationId'].toString());
        }
      } catch (e) {
        developer.log('Error parsing read event: $e', name: 'Notifications');
      }
    });

    _socket!.on('notification:all-read', (_) {
      try {
        developer.log('📚 All Notifications Read Event', name: 'Notifications');
        _allNotificationsReadController.add(null);
      } catch (e) {
        developer.log(
          'Error parsing all-read event: $e',
          name: 'Notifications',
        );
      }
    });

    _socket!.onDisconnect((_) {
      developer.log('🔌 WebSocket disconnected', name: 'Notifications');
    });

    // Explicitly connect
    if (!_socket!.connected) {
      developer.log(
        'Attempting to connect WebSocket...',
        name: 'Notifications',
      );
      _socket!.connect();
    } else {
      developer.log(
        'WebSocket already connected, skipping connect()',
        name: 'Notifications',
      );
    }
  }

  @override
  Stream<NotificationModel> get notificationStream =>
      _notificationController.stream;

  @override
  Stream<String> get notificationReadStream =>
      _notificationReadController.stream;

  @override
  Stream<void> get allNotificationsReadStream =>
      _allNotificationsReadController.stream;

  @override
  void debugAddNotification(NotificationModel notification) {
    _notificationController.add(notification);
  }

  @override
  Future<void> disconnect() async {
    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;
    // We don't close the stream controller as it might be re-used or we want to keep listening if reconnect happens
    // But usually one would close it if the data source is destroyed.
    // Since it's a singleton, we keep it open.
  }
}
