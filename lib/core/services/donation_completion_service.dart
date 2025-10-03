import '../models/donation_model.dart';
import '../models/request_model.dart';
import '../repositories/donation_repository.dart';
import '../repositories/request_repository.dart';
import '../exceptions/firestore_exception.dart';
import '../../shared/enums/donation_status.dart';

class DonationCompletionService {
  final DonationRepository _donationRepository;
  final RequestRepository _requestRepository;

  DonationCompletionService({
    required DonationRepository donationRepository,
    required RequestRepository requestRepository,
  }) : _donationRepository = donationRepository,
       _requestRepository = requestRepository;

  /// Complete a donation and update related request
  Future<void> completeDonation({
    required String donationId,
    String? completionNotes,
    String? trackingNumber,
    List<String>? deliveryPhotos,
  }) async {
    try {
      // 1. Get the donation
      final donation = await _donationRepository.getDonationById(donationId);
      if (donation == null) {
        throw FirestoreException('Donation not found');
      }

      // 2. Update donation status to completed
      final updatedDonation = donation.copyWith(
        status: DonationStatus.completed,
        completedAt: DateTime.now(),
        notes: completionNotes ?? donation.notes,
        trackingNumber: trackingNumber ?? donation.trackingNumber,
      );

      await _donationRepository.updateDonation(
        updatedDonation.id,
        updatedDonation.toMap(),
      );

      // 3. Update the associated request
      await _updateRequestCompletion(donation.requestId, donation.quantity);
    } catch (e) {
      throw FirestoreException(
        'Failed to complete donation: ${e.toString()}',
        code: 'COMPLETE_DONATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Update request completion status
  Future<void> _updateRequestCompletion(
    String requestId,
    int donatedQuantity,
  ) async {
    try {
      // 1. Get the request
      final request = await _requestRepository.getRequestById(requestId);
      if (request == null) {
        throw FirestoreException('Request not found');
      }

      // 2. Calculate new received quantity
      final newReceivedQuantity = request.receivedQuantity + donatedQuantity;

      // 3. Check if request is fully fulfilled
      final isFullyFulfilled = newReceivedQuantity >= request.quantity;
      final newStatus = isFullyFulfilled
          ? RequestStatus.completed
          : request.status;

      // 4. Update the request
      final updatedRequest = request.copyWith(
        receivedQuantity: newReceivedQuantity,
        status: newStatus,
        updatedAt: DateTime.now(),
      );

      await _requestRepository.updateRequestProgress(
        updatedRequest.id,
        0, // donorCount - not used in this context
        updatedRequest.receivedQuantity,
      );
    } catch (e) {
      throw FirestoreException(
        'Failed to update request completion: ${e.toString()}',
        code: 'UPDATE_REQUEST_COMPLETION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get completion statistics for a donor
  Future<Map<String, int>> getDonorCompletionStats(String donorId) async {
    try {
      final donations = await _donationRepository.getDonorDonations(donorId);

      int totalDonations = donations.length;
      int completedDonations = donations
          .where((d) => d.status == DonationStatus.completed)
          .length;
      int pendingDonations = donations
          .where((d) => d.status == DonationStatus.pending)
          .length;
      int inTransitDonations = donations
          .where((d) => d.status == DonationStatus.inTransit)
          .length;

      return {
        'total': totalDonations,
        'completed': completedDonations,
        'pending': pendingDonations,
        'inTransit': inTransitDonations,
        'completionRate': totalDonations > 0
            ? ((completedDonations / totalDonations) * 100).round()
            : 0,
      };
    } catch (e) {
      throw FirestoreException(
        'Failed to get completion stats: ${e.toString()}',
        code: 'GET_COMPLETION_STATS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get completion statistics for a recipient
  Future<Map<String, int>> getRecipientCompletionStats(
    String recipientId,
  ) async {
    try {
      final requests = await _requestRepository.getRecipientRequests(
        recipientId,
      );

      int totalRequests = requests.length;
      int completedRequests = requests
          .where((r) => r.status == RequestStatus.completed)
          .length;
      int pendingRequests = requests
          .where((r) => r.status == RequestStatus.pending)
          .length;
      int approvedRequests = requests
          .where((r) => r.status == RequestStatus.approved)
          .length;

      return {
        'total': totalRequests,
        'completed': completedRequests,
        'pending': pendingRequests,
        'approved': approvedRequests,
        'completionRate': totalRequests > 0
            ? ((completedRequests / totalRequests) * 100).round()
            : 0,
      };
    } catch (e) {
      throw FirestoreException(
        'Failed to get recipient completion stats: ${e.toString()}',
        code: 'GET_RECIPIENT_STATS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get completed donations for a recipient
  Future<List<DonationModel>> getCompletedDonationsForRecipient(
    String recipientId,
  ) async {
    try {
      final requests = await _requestRepository.getRecipientRequests(
        recipientId,
      );
      final requestIds = requests.map((r) => r.id).toList();

      final allDonations = <DonationModel>[];
      for (String requestId in requestIds) {
        final donations = await _donationRepository.getRequestDonations(
          requestId,
        );
        allDonations.addAll(donations);
      }

      return allDonations
          .where((d) => d.status == DonationStatus.completed)
          .toList()
        ..sort(
          (a, b) =>
              b.completedAt?.compareTo(a.completedAt ?? DateTime(1970)) ?? 0,
        );
    } catch (e) {
      throw FirestoreException(
        'Failed to get completed donations: ${e.toString()}',
        code: 'GET_COMPLETED_DONATIONS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get a donation by ID
  Future<DonationModel?> getDonationById(String donationId) async {
    try {
      return await _donationRepository.getDonationById(donationId);
    } catch (e) {
      throw FirestoreException(
        'Failed to get donation: ${e.toString()}',
        code: 'GET_DONATION_ERROR',
        details: e.toString(),
      );
    }
  }
}
