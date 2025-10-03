import 'package:equatable/equatable.dart';
import '../../../../core/models/notification_model.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {
  const NotificationInitial();
}

class NotificationLoading extends NotificationState {
  const NotificationLoading();
}

class NotificationsLoaded extends NotificationState {
  final List<NotificationModel> notifications;

  const NotificationsLoaded({required this.notifications});

  @override
  List<Object?> get props => [notifications];
}

class NotificationMarkedAsRead extends NotificationState {
  final String notificationId;

  const NotificationMarkedAsRead({required this.notificationId});

  @override
  List<Object?> get props => [notificationId];
}

class AllNotificationsMarkedAsRead extends NotificationState {
  const AllNotificationsMarkedAsRead();
}

class UnreadNotificationCountLoaded extends NotificationState {
  final int count;

  const UnreadNotificationCountLoaded({required this.count});

  @override
  List<Object?> get props => [count];
}

class NotificationFailure extends NotificationState {
  final String message;

  const NotificationFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class RealTimeNotificationsStarted extends NotificationState {
  const RealTimeNotificationsStarted();
}

class RealTimeNotificationsStopped extends NotificationState {
  const RealTimeNotificationsStopped();
}

class NotificationsUpdated extends NotificationState {
  final List<NotificationModel> notifications;

  const NotificationsUpdated({required this.notifications});

  @override
  List<Object?> get props => [notifications];
}
