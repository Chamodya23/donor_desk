import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/services/real_time_notification_service.dart';
import 'notification_event.dart';
import 'notification_state.dart';

class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationService _notificationService;
  final RealTimeNotificationService _realTimeNotificationService;

  NotificationBloc({
    required NotificationService notificationService,
    required RealTimeNotificationService realTimeNotificationService,
  }) : _notificationService = notificationService,
       _realTimeNotificationService = realTimeNotificationService,
       super(const NotificationInitial()) {
    on<LoadNotificationsRequested>(_onLoadNotificationsRequested);
    on<MarkNotificationAsReadRequested>(_onMarkNotificationAsReadRequested);
    on<MarkAllNotificationsAsReadRequested>(
      _onMarkAllNotificationsAsReadRequested,
    );
    on<GetUnreadNotificationCountRequested>(
      _onGetUnreadNotificationCountRequested,
    );
    on<StartRealTimeNotifications>(_onStartRealTimeNotifications);
    on<StopRealTimeNotifications>(_onStopRealTimeNotifications);
  }

  Future<void> _onLoadNotificationsRequested(
    LoadNotificationsRequested event,
    Emitter<NotificationState> emit,
  ) async {
    emit(const NotificationLoading());

    try {
      final notifications = await _notificationService
          .getNotifications(event.userId)
          .first;
      emit(NotificationsLoaded(notifications: notifications));
    } catch (e) {
      emit(NotificationFailure(message: e.toString()));
    }
  }

  Future<void> _onMarkNotificationAsReadRequested(
    MarkNotificationAsReadRequested event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _notificationService.markNotificationAsRead(event.notificationId);
      emit(NotificationMarkedAsRead(notificationId: event.notificationId));
    } catch (e) {
      emit(NotificationFailure(message: e.toString()));
    }
  }

  Future<void> _onMarkAllNotificationsAsReadRequested(
    MarkAllNotificationsAsReadRequested event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      await _notificationService.markAllNotificationsAsRead(event.userId);
      emit(const AllNotificationsMarkedAsRead());
    } catch (e) {
      emit(NotificationFailure(message: e.toString()));
    }
  }

  Future<void> _onGetUnreadNotificationCountRequested(
    GetUnreadNotificationCountRequested event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      final count = await _notificationService.getUnreadNotificationCount(
        event.userId,
      );
      emit(UnreadNotificationCountLoaded(count: count));
    } catch (e) {
      emit(NotificationFailure(message: e.toString()));
    }
  }

  Future<void> _onStartRealTimeNotifications(
    StartRealTimeNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      // Start listening to real-time notifications
      _realTimeNotificationService
          .watchUserNotifications(event.userId)
          .listen(
            (notifications) {
              emit(NotificationsUpdated(notifications: notifications));
            },
            onError: (error) {
              emit(
                NotificationFailure(
                  message: 'Real-time notification error: $error',
                ),
              );
            },
          );

      emit(const RealTimeNotificationsStarted());
    } catch (e) {
      emit(NotificationFailure(message: e.toString()));
    }
  }

  Future<void> _onStopRealTimeNotifications(
    StopRealTimeNotifications event,
    Emitter<NotificationState> emit,
  ) async {
    try {
      _realTimeNotificationService.dispose();
      emit(const RealTimeNotificationsStopped());
    } catch (e) {
      emit(NotificationFailure(message: e.toString()));
    }
  }
}
