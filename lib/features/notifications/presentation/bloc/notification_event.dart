import 'package:equatable/equatable.dart';

abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotificationsRequested extends NotificationEvent {
  final String userId;

  const LoadNotificationsRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class MarkNotificationAsReadRequested extends NotificationEvent {
  final String notificationId;

  const MarkNotificationAsReadRequested({required this.notificationId});

  @override
  List<Object?> get props => [notificationId];
}

class MarkAllNotificationsAsReadRequested extends NotificationEvent {
  final String userId;

  const MarkAllNotificationsAsReadRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class GetUnreadNotificationCountRequested extends NotificationEvent {
  final String userId;

  const GetUnreadNotificationCountRequested({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class StartRealTimeNotifications extends NotificationEvent {
  final String userId;

  const StartRealTimeNotifications({required this.userId});

  @override
  List<Object?> get props => [userId];
}

class StopRealTimeNotifications extends NotificationEvent {
  const StopRealTimeNotifications();

  @override
  List<Object?> get props => [];
}
