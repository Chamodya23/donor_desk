import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/donation_model.dart';
import '../models/request_model.dart';
import 'real_time_update_service.dart';
import 'real_time_notification_service.dart';

class RealTimeIntegrationService {
  final RealTimeUpdateService _realTimeUpdateService;
  final RealTimeNotificationService _realTimeNotificationService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream subscriptions for monitoring changes
  final Map<String, StreamSubscription> _donationSubscriptions = {};
  final Map<String, StreamSubscription> _requestSubscriptions = {};

  RealTimeIntegrationService({
    required RealTimeUpdateService realTimeUpdateService,
    required RealTimeNotificationService realTimeNotificationService,
  }) : _realTimeUpdateService = realTimeUpdateService,
       _realTimeNotificationService = realTimeNotificationService;

  /// Start monitoring all donations for real-time updates and notifications
  void startMonitoringDonations() {
    _firestore.collection('donations').snapshots().listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          _handleNewDonation(change.doc);
        } else if (change.type == DocumentChangeType.modified) {
          _handleDonationUpdate(change.doc);
        }
      }
    });
  }

  /// Start monitoring all requests for real-time updates and notifications
  void startMonitoringRequests() {
    _firestore.collection('requests').snapshots().listen((snapshot) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.modified) {
          _handleRequestUpdate(change.doc);
        }
      }
    });
  }

  /// Handle new donation creation
  Future<void> _handleNewDonation(DocumentSnapshot doc) async {
    try {
      final donation = DonationModel.fromMap(
        doc.data() as Map<String, dynamic>,
      );

      // Send notification to recipient about new donation
      await _realTimeNotificationService.notifyNewDonationCreated(
        recipientId: donation.recipientId,
        donorName: 'Donor', // You might want to get the actual donor name
        donationId: donation.id,
        requestTitle: donation.itemName,
      );

      // Update request status if needed
      await _realTimeUpdateService.checkAndUpdateRequestStatus(
        donation.requestId,
      );
    } catch (e) {
      print('Error handling new donation: $e');
    }
  }

  /// Handle donation status updates
  Future<void> _handleDonationUpdate(DocumentSnapshot doc) async {
    try {
      final donation = DonationModel.fromMap(
        doc.data() as Map<String, dynamic>,
      );

      // Send notification based on status change
      await _realTimeNotificationService.notifyDonationStatusChanged(
        donorId: donation.donorId,
        recipientName:
            'Recipient', // You might want to get the actual recipient name
        donationId: donation.id,
        requestTitle: donation.itemName,
        newStatus: donation.status,
      );

      // Update request status if needed
      await _realTimeUpdateService.checkAndUpdateRequestStatus(
        donation.requestId,
      );
    } catch (e) {
      print('Error handling donation update: $e');
    }
  }

  /// Handle request status updates
  Future<void> _handleRequestUpdate(DocumentSnapshot doc) async {
    try {
      final request = RequestModel.fromMap(doc.data() as Map<String, dynamic>);

      // Send notification to recipient about status change
      await _realTimeNotificationService.notifyRequestStatusChanged(
        recipientId: request.userId,
        requestTitle: request.title,
        newStatus: request.status.name,
      );
    } catch (e) {
      print('Error handling request update: $e');
    }
  }

  /// Start monitoring volunteer applications for real-time updates
  void startMonitoringVolunteerApplications() {
    _firestore.collection('volunteer_applications').snapshots().listen((
      snapshot,
    ) {
      for (final change in snapshot.docChanges) {
        if (change.type == DocumentChangeType.added) {
          _handleNewVolunteerApplication(change.doc);
        } else if (change.type == DocumentChangeType.modified) {
          _handleVolunteerApplicationUpdate(change.doc);
        }
      }
    });
  }

  /// Handle new volunteer application
  Future<void> _handleNewVolunteerApplication(DocumentSnapshot doc) async {
    try {
      final data = doc.data() as Map<String, dynamic>;

      // Send notification to recipient about new volunteer application
      await _realTimeNotificationService.notifyVolunteerApplicationReceived(
        recipientId: data['recipientId'] ?? '',
        volunteerName: data['volunteerName'] ?? 'Volunteer',
        requestTitle: data['requestTitle'] ?? 'Volunteer Request',
      );
    } catch (e) {
      print('Error handling new volunteer application: $e');
    }
  }

  /// Handle volunteer application status updates
  Future<void> _handleVolunteerApplicationUpdate(DocumentSnapshot doc) async {
    try {
      final data = doc.data() as Map<String, dynamic>;
      final status = data['status'] ?? '';

      if (status == 'approved' || status == 'rejected') {
        await _realTimeNotificationService
            .notifyVolunteerApplicationStatusChanged(
              volunteerId: data['volunteerId'] ?? '',
              recipientName: data['recipientName'] ?? 'Recipient',
              requestTitle: data['requestTitle'] ?? 'Volunteer Request',
              isApproved: status == 'approved',
              reason: status == 'rejected' ? data['rejectionReason'] : null,
            );
      }
    } catch (e) {
      print('Error handling volunteer application update: $e');
    }
  }

  /// Start all real-time monitoring
  void startAllMonitoring() {
    startMonitoringDonations();
    startMonitoringRequests();
    startMonitoringVolunteerApplications();
  }

  /// Stop all monitoring
  void stopAllMonitoring() {
    for (final subscription in _donationSubscriptions.values) {
      subscription.cancel();
    }
    for (final subscription in _requestSubscriptions.values) {
      subscription.cancel();
    }
    _donationSubscriptions.clear();
    _requestSubscriptions.clear();
  }

  /// Dispose all services
  void dispose() {
    stopAllMonitoring();
    _realTimeUpdateService.dispose();
    _realTimeNotificationService.dispose();
  }
}
