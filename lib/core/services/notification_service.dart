import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationService {
  static const String _collection = 'notifications';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> sendNotification(NotificationModel notification) async {
    try {
      await _firestore.collection(_collection).add(notification.toFirestore());
    } catch (e) {
      throw Exception('Failed to send notification: $e');
    }
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection(_collection).doc(notificationId).update({
        'isRead': true,
      });
    } catch (e) {
      throw Exception('Failed to mark notification as read: $e');
    }
  }

  Future<void> markAllNotificationsAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      final notifications = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in notifications.docs) {
        batch.update(doc.reference, {'isRead': true});
      }

      await batch.commit();
    } catch (e) {
      throw Exception('Failed to mark all notifications as read: $e');
    }
  }

  Stream<List<NotificationModel>> getNotifications(String userId) {
    return _firestore
        .collection(_collection)
        .where('recipientId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => NotificationModel.fromFirestore(doc))
              .toList();
        });
  }

  Future<int> getUnreadNotificationCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Failed to get unread notification count: $e');
    }
  }

  // Helper method to create donation approval notification
  static NotificationModel createDonationApprovalNotification({
    required String donorId,
    required String donorName,
    required String recipientId,
    required String donationId,
    required String requestTitle,
  }) {
    return NotificationModel(
      id: '',
      recipientId: donorId,
      senderId: recipientId,
      senderName: 'Recipient',
      type: NotificationType.donationApproved,
      title: 'Donation Approved!',
      message:
          'Your donation for "$requestTitle" has been approved by the recipient.',
      donationId: donationId,
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create donation approval accepted notification
  static NotificationModel createDonationApprovalAcceptedNotification({
    required String recipientId,
    required String donorName,
    required String donationId,
    required String requestTitle,
  }) {
    return NotificationModel(
      id: '',
      recipientId: recipientId,
      senderId: '',
      senderName: donorName,
      type: NotificationType.donationApprovalAccepted,
      title: 'Donation Confirmed!',
      message:
          '$donorName has confirmed the donation for "$requestTitle". The request is now completed.',
      donationId: donationId,
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create donation rejected notification
  static NotificationModel createDonationRejectedNotification({
    required String donorId,
    required String recipientName,
    required String donationId,
    required String requestTitle,
    required String reason,
  }) {
    return NotificationModel(
      id: '',
      recipientId: donorId,
      senderId: '',
      senderName: recipientName,
      type: NotificationType.donationRejected,
      title: 'Donation Not Approved',
      message:
          'Your donation for "$requestTitle" was not approved. Reason: $reason',
      donationId: donationId,
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create new donation received notification
  static NotificationModel createNewDonationReceivedNotification({
    required String recipientId,
    required String donorName,
    required String donationId,
    required String requestTitle,
  }) {
    return NotificationModel(
      id: '',
      recipientId: recipientId,
      senderId: '',
      senderName: donorName,
      type: NotificationType.newDonationReceived,
      title: 'New Donation Received!',
      message:
          '$donorName has made a donation for "$requestTitle". Please review and approve.',
      donationId: donationId,
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create request status updated notification
  static NotificationModel createRequestStatusUpdatedNotification({
    required String recipientId,
    required String requestTitle,
    required String newStatus,
  }) {
    return NotificationModel(
      id: '',
      recipientId: recipientId,
      senderId: '',
      senderName: 'System',
      type: NotificationType.requestStatusUpdated,
      title: 'Request Status Updated',
      message:
          'Your request "$requestTitle" status has been updated to: $newStatus',
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create volunteer application received notification
  static NotificationModel createVolunteerApplicationReceivedNotification({
    required String recipientId,
    required String volunteerName,
    required String requestTitle,
  }) {
    return NotificationModel(
      id: '',
      recipientId: recipientId,
      senderId: '',
      senderName: volunteerName,
      type: NotificationType.volunteerApplicationReceived,
      title: 'New Volunteer Application',
      message:
          '$volunteerName has applied for your volunteer request "$requestTitle".',
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create volunteer application approved notification
  static NotificationModel createVolunteerApplicationApprovedNotification({
    required String volunteerId,
    required String recipientName,
    required String requestTitle,
  }) {
    return NotificationModel(
      id: '',
      recipientId: volunteerId,
      senderId: '',
      senderName: recipientName,
      type: NotificationType.volunteerApplicationApproved,
      title: 'Volunteer Application Approved!',
      message:
          'Your volunteer application for "$requestTitle" has been approved by $recipientName.',
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create volunteer application rejected notification
  static NotificationModel createVolunteerApplicationRejectedNotification({
    required String volunteerId,
    required String recipientName,
    required String requestTitle,
    required String reason,
  }) {
    return NotificationModel(
      id: '',
      recipientId: volunteerId,
      senderId: '',
      senderName: recipientName,
      type: NotificationType.volunteerApplicationRejected,
      title: 'Volunteer Application Not Approved',
      message:
          'Your volunteer application for "$requestTitle" was not approved. Reason: $reason',
      createdAt: DateTime.now(),
    );
  }

  // Helper method to create system announcement notification
  static NotificationModel createSystemAnnouncementNotification({
    required String recipientId,
    required String title,
    required String message,
  }) {
    return NotificationModel(
      id: '',
      recipientId: recipientId,
      senderId: '',
      senderName: 'System',
      type: NotificationType.systemAnnouncement,
      title: title,
      message: message,
      createdAt: DateTime.now(),
    );
  }
}
