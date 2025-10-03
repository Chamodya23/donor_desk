import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';
import 'notification_service.dart';
import '../../shared/enums/donation_status.dart';

class RealTimeNotificationService {
  final NotificationService _notificationService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream controllers for real-time notifications
  final Map<String, StreamController<List<NotificationModel>>>
  _notificationStreams = {};
  final Map<String, StreamSubscription> _notificationSubscriptions = {};

  RealTimeNotificationService({
    required NotificationService notificationService,
  }) : _notificationService = notificationService;

  /// Listen to real-time notifications for a user
  Stream<List<NotificationModel>> watchUserNotifications(String userId) {
    if (!_notificationStreams.containsKey(userId)) {
      _notificationStreams[userId] =
          StreamController<List<NotificationModel>>.broadcast();

      _notificationSubscriptions[userId] = _firestore
          .collection('notifications')
          .where('recipientId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .snapshots()
          .listen(
            (snapshot) {
              if (!snapshot.metadata.hasPendingWrites) {
                try {
                  final notifications = snapshot.docs
                      .map((doc) => NotificationModel.fromFirestore(doc))
                      .toList();
                  if (!_notificationStreams[userId]!.isClosed) {
                    _notificationStreams[userId]!.add(notifications);
                  }
                } catch (e) {
                  print('Error processing notification updates: $e');
                }
              }
            },
            onError: (error) {
              print('Error in notification stream: $error');
              if (!_notificationStreams[userId]!.isClosed) {
                _notificationStreams[userId]!.addError(error);
              }
            },
          );
    }

    return _notificationStreams[userId]!.stream;
  }

  /// Send notification when a new donation is created
  Future<void> notifyNewDonationCreated({
    required String recipientId,
    required String donorName,
    required String donationId,
    required String requestTitle,
  }) async {
    try {
      final notification =
          NotificationService.createNewDonationReceivedNotification(
            recipientId: recipientId,
            donorName: donorName,
            donationId: donationId,
            requestTitle: requestTitle,
          );
      await _notificationService.sendNotification(notification);
    } catch (e) {
      print('Error sending new donation notification: $e');
    }
  }

  /// Send notification when donation status changes
  Future<void> notifyDonationStatusChanged({
    required String donorId,
    required String recipientName,
    required String donationId,
    required String requestTitle,
    required DonationStatus newStatus,
  }) async {
    try {
      NotificationModel notification;

      switch (newStatus) {
        case DonationStatus.inTransit:
          notification = NotificationService.createDonationApprovalNotification(
            donorId: donorId,
            donorName: 'Donor',
            recipientId: donorId,
            donationId: donationId,
            requestTitle: requestTitle,
          );
          break;
        case DonationStatus.completed:
          notification =
              NotificationService.createDonationApprovalAcceptedNotification(
                recipientId: donorId,
                donorName: 'Donor',
                donationId: donationId,
                requestTitle: requestTitle,
              );
          break;
        case DonationStatus.cancelled:
          notification = NotificationService.createDonationRejectedNotification(
            donorId: donorId,
            recipientName: recipientName,
            donationId: donationId,
            requestTitle: requestTitle,
            reason: 'Donation was rejected',
          );
          break;
        default:
          return; // No notification needed for other statuses
      }

      await _notificationService.sendNotification(notification);
    } catch (e) {
      print('Error sending donation status notification: $e');
    }
  }

  /// Send notification when request status changes
  Future<void> notifyRequestStatusChanged({
    required String recipientId,
    required String requestTitle,
    required String newStatus,
  }) async {
    try {
      final notification =
          NotificationService.createRequestStatusUpdatedNotification(
            recipientId: recipientId,
            requestTitle: requestTitle,
            newStatus: newStatus,
          );
      await _notificationService.sendNotification(notification);
    } catch (e) {
      print('Error sending request status notification: $e');
    }
  }

  /// Send notification when volunteer application is received
  Future<void> notifyVolunteerApplicationReceived({
    required String recipientId,
    required String volunteerName,
    required String requestTitle,
  }) async {
    try {
      final notification =
          NotificationService.createVolunteerApplicationReceivedNotification(
            recipientId: recipientId,
            volunteerName: volunteerName,
            requestTitle: requestTitle,
          );
      await _notificationService.sendNotification(notification);
    } catch (e) {
      print('Error sending volunteer application notification: $e');
    }
  }

  /// Send notification when volunteer application is approved/rejected
  Future<void> notifyVolunteerApplicationStatusChanged({
    required String volunteerId,
    required String recipientName,
    required String requestTitle,
    required bool isApproved,
    String? reason,
  }) async {
    try {
      NotificationModel notification;

      if (isApproved) {
        notification =
            NotificationService.createVolunteerApplicationApprovedNotification(
              volunteerId: volunteerId,
              recipientName: recipientName,
              requestTitle: requestTitle,
            );
      } else {
        notification =
            NotificationService.createVolunteerApplicationRejectedNotification(
              volunteerId: volunteerId,
              recipientName: recipientName,
              requestTitle: requestTitle,
              reason: reason ?? 'Application was not approved',
            );
      }

      await _notificationService.sendNotification(notification);
    } catch (e) {
      print('Error sending volunteer application status notification: $e');
    }
  }

  /// Send system announcement to all users
  Future<void> sendSystemAnnouncement({
    required String title,
    required String message,
    List<String>? targetUserIds,
  }) async {
    try {
      if (targetUserIds != null) {
        // Send to specific users
        for (final userId in targetUserIds) {
          final notification =
              NotificationService.createSystemAnnouncementNotification(
                recipientId: userId,
                title: title,
                message: message,
              );
          await _notificationService.sendNotification(notification);
        }
      } else {
        // Send to all users (get all user IDs from users collection)
        final usersSnapshot = await _firestore.collection('users').get();
        for (final userDoc in usersSnapshot.docs) {
          final notification =
              NotificationService.createSystemAnnouncementNotification(
                recipientId: userDoc.id,
                title: title,
                message: message,
              );
          await _notificationService.sendNotification(notification);
        }
      }
    } catch (e) {
      print('Error sending system announcement: $e');
    }
  }

  /// Get unread notification count for a user
  Future<int> getUnreadNotificationCount(String userId) async {
    try {
      return await _notificationService.getUnreadNotificationCount(userId);
    } catch (e) {
      print('Error getting unread notification count: $e');
      return 0;
    }
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _notificationService.markNotificationAsRead(notificationId);
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  /// Mark all notifications as read for a user
  Future<void> markAllNotificationsAsRead(String userId) async {
    try {
      await _notificationService.markAllNotificationsAsRead(userId);
    } catch (e) {
      print('Error marking all notifications as read: $e');
    }
  }

  /// Dispose all streams
  void dispose() {
    // Cancel all subscriptions
    for (final subscription in _notificationSubscriptions.values) {
      subscription.cancel();
    }

    // Close all stream controllers
    for (final stream in _notificationStreams.values) {
      if (!stream.isClosed) stream.close();
    }

    // Clear all maps
    _notificationStreams.clear();
    _notificationSubscriptions.clear();
  }

  /// Dispose specific user notification stream
  void disposeUserNotificationStream(String userId) {
    _notificationSubscriptions[userId]?.cancel();
    _notificationStreams[userId]?.close();
    _notificationStreams.remove(userId);
    _notificationSubscriptions.remove(userId);
  }
}
