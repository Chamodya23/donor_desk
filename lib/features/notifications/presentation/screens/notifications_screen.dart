import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/notification_model.dart';
import '../../../../shared/constants/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/notification_bloc.dart';
import '../bloc/notification_event.dart';
import '../bloc/notification_state.dart';
import '../../../authentication/presentation/bloc/auth_bloc.dart';
import '../../../authentication/presentation/bloc/auth_state.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  @override
  void dispose() {
    // Stop real-time notifications when screen is disposed
    context.read<NotificationBloc>().add(const StopRealTimeNotifications());
    super.dispose();
  }

  void _loadNotifications() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      // Load initial notifications
      context.read<NotificationBloc>().add(
        LoadNotificationsRequested(userId: authState.user.id),
      );

      // Start real-time notifications
      context.read<NotificationBloc>().add(
        StartRealTimeNotifications(userId: authState.user.id),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.notifications),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        actions: [
          BlocBuilder<NotificationBloc, NotificationState>(
            builder: (context, state) {
              if (state is NotificationsLoaded &&
                  state.notifications.isNotEmpty) {
                return TextButton(
                  onPressed: () {
                    final authState = context.read<AuthBloc>().state;
                    if (authState is AuthAuthenticated) {
                      context.read<NotificationBloc>().add(
                        MarkAllNotificationsAsReadRequested(
                          userId: authState.user.id,
                        ),
                      );
                    }
                  },
                  child: Text(
                    'Mark All as Read',
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocListener<NotificationBloc, NotificationState>(
        listener: (context, state) {
          if (state is NotificationFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.errorRed,
              ),
            );
          } else if (state is AllNotificationsMarkedAsRead) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('All notifications marked as read'),
                backgroundColor: AppColors.primaryGreen,
              ),
            );
          }
        },
        child: BlocBuilder<NotificationBloc, NotificationState>(
          builder: (context, state) {
            if (state is NotificationLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is NotificationFailure) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 64,
                      color: AppColors.errorRed,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      state.message,
                      style: const TextStyle(fontSize: 16),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _loadNotifications,
                      child: Text(AppLocalizations.of(context)!.retry),
                    ),
                  ],
                ),
              );
            } else if (state is NotificationsLoaded ||
                state is NotificationsUpdated) {
              final notifications = state is NotificationsLoaded
                  ? state.notifications
                  : (state as NotificationsUpdated).notifications;

              if (notifications.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        AppLocalizations.of(context)!.noNotifications,
                        style: const TextStyle(
                          fontSize: 18,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () async {
                  _loadNotifications();
                },
                child: ListView.builder(
                  itemCount: notifications.length,
                  itemBuilder: (context, index) {
                    final notification = notifications[index];
                    return NotificationCard(
                      notification: notification,
                      onTap: () => _handleNotificationTap(notification),
                    );
                  },
                ),
              );
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  void _handleNotificationTap(NotificationModel notification) {
    // Mark notification as read if not already read
    if (!notification.isRead) {
      context.read<NotificationBloc>().add(
        MarkNotificationAsReadRequested(notificationId: notification.id),
      );
    }

    // Handle navigation based on notification type
    switch (notification.type) {
      case NotificationType.donationApproved:
      case NotificationType.donationApprovalAccepted:
      case NotificationType.donationRejected:
      case NotificationType.donationCompleted:
      case NotificationType.newDonationReceived:
        // Navigate to donations screen
        Navigator.of(context).pushNamed('/donor-donations');
        break;
      case NotificationType.requestStatusUpdated:
        // Navigate to requests screen
        Navigator.of(context).pushNamed('/recipient-requests');
        break;
      case NotificationType.volunteerRequestCreated:
      case NotificationType.volunteerApplicationReceived:
      case NotificationType.volunteerApplicationApproved:
      case NotificationType.volunteerApplicationRejected:
        // Navigate to volunteer screen
        Navigator.of(context).pushNamed('/volunteer');
        break;
      case NotificationType.systemAnnouncement:
        // Show announcement dialog
        _showAnnouncementDialog(notification);
        break;
    }
  }

  void _showAnnouncementDialog(NotificationModel notification) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification.title),
        content: Text(notification.message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(AppLocalizations.of(context)!.close),
          ),
        ],
      ),
    );
  }
}

class NotificationCard extends StatelessWidget {
  final NotificationModel notification;
  final VoidCallback onTap;

  const NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getNotificationColor(notification.type),
          child: Icon(
            _getNotificationIcon(notification.type),
            color: Colors.white,
          ),
        ),
        title: Text(
          notification.title,
          style: TextStyle(
            fontWeight: notification.isRead
                ? FontWeight.normal
                : FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notification.message),
            const SizedBox(height: 4),
            Text(
              _formatDateTime(notification.createdAt),
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
        trailing: notification.isRead
            ? null
            : Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primaryBlue,
                  shape: BoxShape.circle,
                ),
              ),
        onTap: onTap,
      ),
    );
  }

  Color _getNotificationColor(NotificationType type) {
    switch (type) {
      case NotificationType.donationApproved:
      case NotificationType.donationApprovalAccepted:
      case NotificationType.donationCompleted:
        return AppColors.primaryGreen;
      case NotificationType.donationRejected:
        return AppColors.errorRed;
      case NotificationType.newDonationReceived:
        return AppColors.primaryBlue;
      case NotificationType.requestStatusUpdated:
        return Colors.orange;
      case NotificationType.volunteerRequestCreated:
      case NotificationType.volunteerApplicationReceived:
      case NotificationType.volunteerApplicationApproved:
      case NotificationType.volunteerApplicationRejected:
        return AppColors.purple;
      case NotificationType.systemAnnouncement:
        return AppColors.textSecondary;
    }
  }

  IconData _getNotificationIcon(NotificationType type) {
    switch (type) {
      case NotificationType.donationApproved:
      case NotificationType.donationApprovalAccepted:
      case NotificationType.donationCompleted:
        return Icons.check_circle;
      case NotificationType.donationRejected:
        return Icons.cancel;
      case NotificationType.newDonationReceived:
        return Icons.favorite;
      case NotificationType.requestStatusUpdated:
        return Icons.update;
      case NotificationType.volunteerRequestCreated:
      case NotificationType.volunteerApplicationReceived:
      case NotificationType.volunteerApplicationApproved:
      case NotificationType.volunteerApplicationRejected:
        return Icons.volunteer_activism;
      case NotificationType.systemAnnouncement:
        return Icons.announcement;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays == 1 ? '' : 's'} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours == 1 ? '' : 's'} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes == 1 ? '' : 's'} ago';
    } else {
      return 'Just now';
    }
  }
}
