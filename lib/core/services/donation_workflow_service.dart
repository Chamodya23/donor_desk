import '../models/donation_model.dart';
import '../models/request_model.dart';
import '../repositories/donation_repository.dart';
import '../repositories/request_repository.dart';
import 'notification_service.dart';
import '../../shared/enums/donation_status.dart';

class DonationWorkflowService {
  final DonationRepository _donationRepository;
  final RequestRepository _requestRepository;
  final NotificationService _notificationService;

  DonationWorkflowService({
    required DonationRepository donationRepository,
    required RequestRepository requestRepository,
    required NotificationService notificationService,
  }) : _donationRepository = donationRepository,
       _requestRepository = requestRepository,
       _notificationService = notificationService;

  /// Complete workflow: Donor creates donation -> Recipient approves -> Donor accepts -> Request completed
  /// Step 1: Donor creates donation (already implemented in donation creation)
  /// Step 2: Recipient approves donation
  Future<void> approveDonationByRecipient({
    required String donationId,
    required String recipientId,
  }) async {
    try {
      // Update donation status to awaiting donor acceptance
      await _donationRepository.updateDonationStatus(
        donationId,
        DonationStatus.inTransit,
      );

      // Get the donation details
      final donation = await _donationRepository.getDonationById(donationId);
      if (donation == null) {
        throw Exception('Donation not found');
      }

      // Send notification to donor
      final notification =
          NotificationService.createDonationApprovalNotification(
            donorId: donation.donorId,
            donorName: 'Donor', // You might want to get the actual donor name
            recipientId: recipientId,
            donationId: donationId,
            requestTitle: donation.itemName,
          );
      await _notificationService.sendNotification(notification);
    } catch (e) {
      throw Exception('Failed to approve donation: $e');
    }
  }

  /// Step 3: Donor accepts the approval and completes the donation
  Future<void> acceptDonationApprovalByDonor({
    required String donationId,
    required String donorId,
  }) async {
    try {
      // Mark donation as completed
      await _donationRepository.markDonationAsCompleted(donationId);

      // Get the donation details
      final donation = await _donationRepository.getDonationById(donationId);
      if (donation == null) {
        throw Exception('Donation not found');
      }

      // Update request status to completed
      await _donationRepository.updateRequestStatus(
        donation.requestId,
        'completed',
      );

      // Send notification to recipient
      final notification =
          NotificationService.createDonationApprovalAcceptedNotification(
            recipientId: donation.recipientId,
            donorName: 'Donor', // You might want to get the actual donor name
            donationId: donationId,
            requestTitle: donation.itemName,
          );
      await _notificationService.sendNotification(notification);
    } catch (e) {
      throw Exception('Failed to accept donation approval: $e');
    }
  }

  /// Reject donation by recipient
  Future<void> rejectDonationByRecipient({
    required String donationId,
    required String recipientId,
    required String reason,
  }) async {
    try {
      // Update donation status to cancelled
      await _donationRepository.updateDonationStatus(
        donationId,
        DonationStatus.cancelled,
      );

      // Get the donation details
      final donation = await _donationRepository.getDonationById(donationId);
      if (donation == null) {
        throw Exception('Donation not found');
      }

      // Send notification to donor
      final notification =
          NotificationService.createDonationRejectedNotification(
            donorId: donation.donorId,
            recipientName:
                'Recipient', // You might want to get the actual recipient name
            donationId: donationId,
            requestTitle: donation.itemName,
            reason: reason,
          );
      await _notificationService.sendNotification(notification);
    } catch (e) {
      throw Exception('Failed to reject donation: $e');
    }
  }

  /// Get confirmed donations for recipient (simplified workflow)
  Future<List<DonationModel>> getConfirmedDonationsForRecipient(
    String recipientId,
  ) async {
    return await _donationRepository.getConfirmedDonationsForRecipient(
      recipientId,
    );
  }

  /// Get in-transit donations for donor (simplified workflow)
  Future<List<DonationModel>> getInTransitDonationsForDonor(
    String donorId,
  ) async {
    return await _donationRepository.getInTransitDonationsForDonor(donorId);
  }

  /// Get completed donations for recipient
  Future<List<DonationModel>> getCompletedDonationsForRecipient(
    String recipientId,
  ) async {
    return await _donationRepository.getCompletedDonationsForRecipient(
      recipientId,
    );
  }

  /// Check if a request should be removed from donor's active requests
  bool shouldRemoveRequestFromDonorView(RequestModel request) {
    // Remove completed requests from donor's view
    return request.status == RequestStatus.completed;
  }

  /// Get active requests for donor (excluding completed ones)
  Future<List<RequestModel>> getActiveRequestsForDonor() async {
    final allRequests = await _requestRepository.getAllRequests();
    return allRequests
        .where(
          (request) =>
              request.status != RequestStatus.completed &&
              request.status != RequestStatus.cancelled,
        )
        .toList();
  }
}
