import 'package:cloud_firestore/cloud_firestore.dart';

enum NotificationType {
  donationApproved,
  donationApprovalAccepted,
  donationRejected,
  donationCompleted,
  newDonationReceived,
  requestStatusUpdated,
  volunteerRequestCreated,
  volunteerApplicationReceived,
  volunteerApplicationApproved,
  volunteerApplicationRejected,
  systemAnnouncement,
}

class NotificationModel {
  final String id;
  final String recipientId;
  final String senderId;
  final String senderName;
  final NotificationType type;
  final String title;
  final String message;
  final String? donationId;
  final String? requestId;
  final bool isRead;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.recipientId,
    required this.senderId,
    required this.senderName,
    required this.type,
    required this.title,
    required this.message,
    this.donationId,
    this.requestId,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return NotificationModel(
      id: doc.id,
      recipientId: data['recipientId'] ?? '',
      senderId: data['senderId'] ?? '',
      senderName: data['senderName'] ?? '',
      type: _getNotificationTypeFromString(data['type'] ?? ''),
      title: data['title'] ?? '',
      message: data['message'] ?? '',
      donationId: data['donationId'],
      requestId: data['requestId'],
      isRead: data['isRead'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'recipientId': recipientId,
      'senderId': senderId,
      'senderName': senderName,
      'type': type.value,
      'title': title,
      'message': message,
      'donationId': donationId,
      'requestId': requestId,
      'isRead': isRead,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  NotificationModel copyWith({
    String? id,
    String? recipientId,
    String? senderId,
    String? senderName,
    NotificationType? type,
    String? title,
    String? message,
    String? donationId,
    String? requestId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      recipientId: recipientId ?? this.recipientId,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      donationId: donationId ?? this.donationId,
      requestId: requestId ?? this.requestId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static NotificationType _getNotificationTypeFromString(String value) {
    switch (value.toLowerCase()) {
      case 'donation_approved':
        return NotificationType.donationApproved;
      case 'donation_approval_accepted':
        return NotificationType.donationApprovalAccepted;
      case 'donation_rejected':
        return NotificationType.donationRejected;
      case 'donation_completed':
        return NotificationType.donationCompleted;
      case 'new_donation_received':
        return NotificationType.newDonationReceived;
      case 'request_status_updated':
        return NotificationType.requestStatusUpdated;
      case 'volunteer_request_created':
        return NotificationType.volunteerRequestCreated;
      case 'volunteer_application_received':
        return NotificationType.volunteerApplicationReceived;
      case 'volunteer_application_approved':
        return NotificationType.volunteerApplicationApproved;
      case 'volunteer_application_rejected':
        return NotificationType.volunteerApplicationRejected;
      case 'system_announcement':
        return NotificationType.systemAnnouncement;
      default:
        return NotificationType.donationApproved;
    }
  }
}

extension NotificationTypeExtension on NotificationType {
  String get value {
    switch (this) {
      case NotificationType.donationApproved:
        return 'donation_approved';
      case NotificationType.donationApprovalAccepted:
        return 'donation_approval_accepted';
      case NotificationType.donationRejected:
        return 'donation_rejected';
      case NotificationType.donationCompleted:
        return 'donation_completed';
      case NotificationType.newDonationReceived:
        return 'new_donation_received';
      case NotificationType.requestStatusUpdated:
        return 'request_status_updated';
      case NotificationType.volunteerRequestCreated:
        return 'volunteer_request_created';
      case NotificationType.volunteerApplicationReceived:
        return 'volunteer_application_received';
      case NotificationType.volunteerApplicationApproved:
        return 'volunteer_application_approved';
      case NotificationType.volunteerApplicationRejected:
        return 'volunteer_application_rejected';
      case NotificationType.systemAnnouncement:
        return 'system_announcement';
    }
  }
}
