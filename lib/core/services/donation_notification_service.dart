import '../models/donation_model.dart';
import '../models/request_model.dart';
import '../models/user_model.dart';
import '../repositories/user_repository.dart';
import '../exceptions/firestore_exception.dart';

class DonationNotificationService {
  final UserRepository _userRepository;

  DonationNotificationService({required UserRepository userRepository})
    : _userRepository = userRepository;

  /// Send notification to recipient about completed donation
  Future<void> notifyRecipientOfCompletion({
    required DonationModel donation,
    required RequestModel request,
  }) async {
    try {
      // 1. Get recipient information
      final recipient = await _userRepository.getUserById(donation.recipientId);
      if (recipient == null) {
        throw FirestoreException('Recipient not found');
      }

      // 2. Create notification data
      final notificationData = {
        'type': 'donation_completed',
        'title': 'Donation Completed!',
        'message': 'Your donation for "${request.title}" has been completed.',
        'donationId': donation.id,
        'requestId': request.id,
        'donorName': donation.donorId, // You might want to get donor name
        'itemName': donation.itemName,
        'quantity': donation.quantity,
        'amount': donation.amount,
        'completedAt': donation.completedAt?.toIso8601String(),
        'timestamp': DateTime.now().toIso8601String(),
      };

      // 3. Store notification in user's notifications
      await _storeNotification(donation.recipientId, notificationData);

      // 4. Send push notification (if implemented)
      await _sendPushNotification(recipient, notificationData);
    } catch (e) {
      throw FirestoreException(
        'Failed to send completion notification: ${e.toString()}',
        code: 'SEND_COMPLETION_NOTIFICATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Send notification to donor about request completion
  Future<void> notifyDonorOfRequestCompletion({
    required String donorId,
    required RequestModel request,
  }) async {
    try {
      // 1. Get donor information
      final donor = await _userRepository.getUserById(donorId);
      if (donor == null) {
        throw FirestoreException('Donor not found');
      }

      // 2. Create notification data
      final notificationData = {
        'type': 'request_completed',
        'title': 'Request Fulfilled!',
        'message': 'The request "${request.title}" has been fully fulfilled.',
        'requestId': request.id,
        'recipientName': request.userId, // You might want to get recipient name
        'requestedQuantity': request.quantity,
        'receivedQuantity': request.receivedQuantity,
        'completedAt': DateTime.now().toIso8601String(),
        'timestamp': DateTime.now().toIso8601String(),
      };

      // 3. Store notification in user's notifications
      await _storeNotification(donorId, notificationData);

      // 4. Send push notification (if implemented)
      await _sendPushNotification(donor, notificationData);
    } catch (e) {
      throw FirestoreException(
        'Failed to send request completion notification: ${e.toString()}',
        code: 'SEND_REQUEST_COMPLETION_NOTIFICATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Send notification about donation progress
  Future<void> notifyDonationProgress({
    required String recipientId,
    required String requestId,
    required int currentQuantity,
    required int totalQuantity,
  }) async {
    try {
      // 1. Get recipient information
      final recipient = await _userRepository.getUserById(recipientId);
      if (recipient == null) {
        throw FirestoreException('Recipient not found');
      }

      // 2. Calculate progress percentage
      final progressPercentage = totalQuantity > 0
          ? ((currentQuantity / totalQuantity) * 100).round()
          : 0;

      // 3. Create notification data
      final notificationData = {
        'type': 'donation_progress',
        'title': 'Donation Progress Update',
        'message':
            'Your request is ${progressPercentage}% fulfilled (${currentQuantity}/${totalQuantity} items received).',
        'requestId': requestId,
        'currentQuantity': currentQuantity,
        'totalQuantity': totalQuantity,
        'progressPercentage': progressPercentage,
        'timestamp': DateTime.now().toIso8601String(),
      };

      // 4. Store notification in user's notifications
      await _storeNotification(recipientId, notificationData);
    } catch (e) {
      throw FirestoreException(
        'Failed to send progress notification: ${e.toString()}',
        code: 'SEND_PROGRESS_NOTIFICATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Store notification in user's notification collection
  Future<void> _storeNotification(
    String userId,
    Map<String, dynamic> notificationData,
  ) async {
    try {
      // This would typically store in a notifications collection
      // For now, we'll just log it
      print('Notification for user $userId: $notificationData');

      // In a real implementation, you would:
      // 1. Create a notifications collection in Firestore
      // 2. Store the notification with user ID and timestamp
      // 3. Update user's unread notification count
    } catch (e) {
      print('Failed to store notification: $e');
    }
  }

  /// Send push notification (placeholder for actual implementation)
  Future<void> _sendPushNotification(
    UserModel user,
    Map<String, dynamic> notificationData,
  ) async {
    try {
      // This would integrate with Firebase Cloud Messaging (FCM)
      // For now, we'll just log it
      print(
        'Push notification to ${user.email}: ${notificationData['title']} - ${notificationData['message']}',
      );

      // In a real implementation, you would:
      // 1. Get user's FCM token
      // 2. Send notification via FCM
      // 3. Handle notification delivery status
    } catch (e) {
      print('Failed to send push notification: $e');
    }
  }

  /// Get notifications for a user
  Future<List<Map<String, dynamic>>> getUserNotifications(String userId) async {
    try {
      // This would retrieve from notifications collection
      // For now, return empty list
      return [];
    } catch (e) {
      throw FirestoreException(
        'Failed to get user notifications: ${e.toString()}',
        code: 'GET_USER_NOTIFICATIONS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Mark notification as read
  Future<void> markNotificationAsRead(
    String userId,
    String notificationId,
  ) async {
    try {
      // This would update notification status in Firestore
      print('Marking notification $notificationId as read for user $userId');
    } catch (e) {
      throw FirestoreException(
        'Failed to mark notification as read: ${e.toString()}',
        code: 'MARK_NOTIFICATION_READ_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get unread notification count
  Future<int> getUnreadNotificationCount(String userId) async {
    try {
      // This would count unread notifications in Firestore
      return 0; // Placeholder
    } catch (e) {
      throw FirestoreException(
        'Failed to get unread notification count: ${e.toString()}',
        code: 'GET_UNREAD_COUNT_ERROR',
        details: e.toString(),
      );
    }
  }
}
