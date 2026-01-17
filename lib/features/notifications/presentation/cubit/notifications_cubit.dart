import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/connect_websocket_usecase.dart';
import '../../domain/usecases/get_notifications_usecase.dart';
import '../../domain/usecases/get_unread_count_usecase.dart';
import '../../domain/usecases/mark_all_as_read_usecase.dart';
import '../../domain/usecases/mark_as_read_usecase.dart';
import 'notifications_state.dart';
import '../../domain/repositories/notifications_repository.dart';

@injectable
class NotificationsCubit extends Cubit<NotificationsState> {
  final GetNotificationsUseCase getNotificationsUseCase;
  final GetUnreadCountUseCase getUnreadCountUseCase;
  final MarkAsReadUseCase markAsReadUseCase;
  final MarkAllAsReadUseCase markAllAsReadUseCase;
  final ConnectWebSocketUseCase connectWebSocketUseCase;
  final NotificationsRepository
  repository; // Directly using repo for stream, cleaner would be a usecase

  StreamSubscription? _notificationSubscription;
  List<NotificationEntity> _currentNotifications = [];
  int _currentOffset = 0;
  static const int _limit = 20;

  NotificationsCubit({
    required this.getNotificationsUseCase,
    required this.getUnreadCountUseCase,
    required this.markAsReadUseCase,
    required this.markAllAsReadUseCase,
    required this.connectWebSocketUseCase,
    required this.repository,
  }) : super(NotificationsInitial());

  Future<void> initialize({required int userId, required int appId}) async {
    developer.log(
      'Initializing NotificationsCubit - UserId: $userId, AppId: $appId',
      name: 'NotificationsCubit',
    );
    await connectWebSocket(userId: userId, appId: appId);
    await loadNotifications(refresh: true);
    await updateUnreadCount();
  }

  Future<void> connectWebSocket({
    required int userId,
    required int appId,
  }) async {
    developer.log(
      'Connecting WebSocket in NotificationsCubit',
      name: 'NotificationsCubit',
    );
    final result = await connectWebSocketUseCase(
      ConnectWebSocketParams(userId: userId, appId: appId),
    );

    result.fold(
      (failure) {
        developer.log(
          'Failed to connect WebSocket: ${failure.message}',
          name: 'NotificationsCubit',
        );
      },
      (_) {
        developer.log(
          'WebSocket connected successfully, setting up stream listener',
          name: 'NotificationsCubit',
        );

        // Listen to new notifications
        _notificationSubscription?.cancel();
        _notificationSubscription = repository.notificationStream.listen((
          notification,
        ) {
          _onNotificationReceived(notification);
        });

        // Listen to single read events
        repository.notificationReadStream.listen((notificationId) {
          _onNotificationReadEvent(notificationId);
        });

        // Listen to all-read events
        repository.allNotificationsReadStream.listen((_) {
          _onAllNotificationsReadEvent();
        });
      },
    );
  }

  void _onNotificationReceived(NotificationEntity notification) {
    // Add to top of list
    _currentNotifications.insert(0, notification);

    // Update state if currently loaded
    if (state is NotificationsLoaded) {
      final currentState = state as NotificationsLoaded;
      emit(
        currentState.copyWith(
          notifications: List.from(_currentNotifications),
          unreadCount: currentState.unreadCount + 1,
        ),
      );
    }
  }

  void _onNotificationReadEvent(String notificationId) {
    final index = _currentNotifications.indexWhere(
      (n) => n.id == notificationId,
    );
    if (index != -1 && !_currentNotifications[index].isRead) {
      // Mark as read locally
      _currentNotifications[index] = _currentNotifications[index].copyWith(
        isRead: true,
      );

      if (state is NotificationsLoaded) {
        final currentState = state as NotificationsLoaded;
        emit(
          currentState.copyWith(
            notifications: List.from(_currentNotifications),
            unreadCount: currentState.unreadCount > 0
                ? currentState.unreadCount - 1
                : 0,
          ),
        );
      }
    }
  }

  void _onAllNotificationsReadEvent() {
    for (var i = 0; i < _currentNotifications.length; i++) {
      _currentNotifications[i] = _currentNotifications[i].copyWith(
        isRead: true,
      );
    }

    if (state is NotificationsLoaded) {
      emit(
        (state as NotificationsLoaded).copyWith(
          notifications: List.from(_currentNotifications),
          unreadCount: 0,
        ),
      );
    }
  }

  Future<void> loadNotifications({bool refresh = false}) async {
    if (refresh) {
      _currentOffset = 0;
      _currentNotifications.clear();
      emit(NotificationsLoading());
    }

    final result = await getNotificationsUseCase(
      GetNotificationsParams(limit: _limit, offset: _currentOffset),
    );

    result.fold((failure) => emit(NotificationsError(failure.message)), (
      notifications,
    ) {
      _currentNotifications.addAll(notifications);
      _currentOffset += notifications.length;

      // If it was refresh, we need unread count too
      int unreadCount = 0;
      if (state is NotificationsLoaded) {
        unreadCount = (state as NotificationsLoaded).unreadCount;
      }

      emit(
        NotificationsLoaded(
          List.from(_currentNotifications),
          unreadCount: unreadCount,
          hasMore: notifications.length >= _limit,
        ),
      );

      if (refresh) updateUnreadCount();
    });
  }

  Future<void> loadMore() async {
    if (state is NotificationsLoaded &&
        (state as NotificationsLoaded).hasMore) {
      await loadNotifications();
    }
  }

  Future<void> updateUnreadCount() async {
    final result = await getUnreadCountUseCase(NoParams());
    result.fold(
      (failure) => null, // Ignore error for badge
      (count) {
        if (state is NotificationsLoaded) {
          emit((state as NotificationsLoaded).copyWith(unreadCount: count));
        } else {
          // If mostly initial/loading, we might want to just hold this info?
          // For now, assume loaded state handles it.
        }
      },
    );
  }

  Future<void> markAsRead(String notificationId) async {
    final result = await markAsReadUseCase(MarkAsReadParams(notificationId));
    result.fold((failure) => emit(NotificationsError(failure.message)), (_) {
      // Update local state to reflect read status
      final index = _currentNotifications.indexWhere(
        (n) => n.id == notificationId,
      );
      if (index != -1) {
        // Since our entity is immutable, we replace it.
        // Note: NotificationEntity doesn't technically have a mutable isRead from server in this snippet
        // but we added isRead to entity plan.
        // Assuming Entity has copyWith from previous step (I added it).
        // Wait, I did add copyWith and isRead to Entity.

        final updatedNotification = _currentNotifications[index].copyWith(
          isRead: true,
        );
        _currentNotifications[index] = updatedNotification;

        if (state is NotificationsLoaded) {
          final currentState = state as NotificationsLoaded;
          emit(
            currentState.copyWith(
              notifications: List.from(_currentNotifications),
              unreadCount: currentState.unreadCount > 0
                  ? currentState.unreadCount - 1
                  : 0,
            ),
          );
        }
      }
    });
  }

  Future<void> markAllAsRead() async {
    final result = await markAllAsReadUseCase(NoParams());
    result.fold((failure) => emit(NotificationsError(failure.message)), (_) {
      // Update all local
      for (var i = 0; i < _currentNotifications.length; i++) {
        _currentNotifications[i] = _currentNotifications[i].copyWith(
          isRead: true,
        );
      }

      if (state is NotificationsLoaded) {
        emit(
          (state as NotificationsLoaded).copyWith(
            notifications: List.from(_currentNotifications),
            unreadCount: 0,
          ),
        );
      }
    });
  }

  void simulateNotification() {
    final dummy = NotificationEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'ticket_assigned',
      title: 'Test Notification',
      message: 'This is a simulated notification for testing UI.',
      data: {'ticketId': '123'},
      createdAt: DateTime.now().millisecondsSinceEpoch,
      isRead: false,
    );
    repository.debugAddNotification(dummy);
  }

  @override
  Future<void> close() {
    _notificationSubscription?.cancel();
    repository.disconnectWebSocket();
    return super.close();
  }
}
