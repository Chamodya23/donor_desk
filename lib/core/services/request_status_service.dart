import '../models/request_model.dart';
import '../repositories/request_repository.dart';
import '../repositories/donation_repository.dart';
import '../exceptions/firestore_exception.dart';
import '../../shared/enums/donation_status.dart';

class RequestStatusService {
  final RequestRepository _requestRepository;
  final DonationRepository _donationRepository;

  RequestStatusService({
    required RequestRepository requestRepository,
    required DonationRepository donationRepository,
  }) : _requestRepository = requestRepository,
       _donationRepository = donationRepository;

  /// Update request status based on received donations
  Future<void> updateRequestStatus(String requestId) async {
    try {
      // 1. Get the request
      final request = await _requestRepository.getRequestById(requestId);
      if (request == null) {
        throw FirestoreException('Request not found');
      }

      // 2. Get all donations for this request
      final donations = await _donationRepository.getRequestDonations(
        requestId,
      );

      // 3. Calculate total received quantity from completed donations
      final totalReceived = donations
          .where((d) => d.status == DonationStatus.completed)
          .fold(0, (sum, donation) => sum + donation.quantity);

      // 4. Count active donations (confirmed, in transit, or delivered)
      final activeDonations = donations
          .where(
            (d) =>
                d.status == DonationStatus.confirmed ||
                d.status == DonationStatus.inTransit ||
                d.status == DonationStatus.delivered,
          )
          .length;

      // 5. Determine new status
      RequestStatus newStatus;
      if (totalReceived >= request.quantity) {
        newStatus = RequestStatus.completed;
      } else if (totalReceived > 0 || activeDonations > 0) {
        newStatus = RequestStatus
            .approved; // Partially fulfilled or has active donations
      } else {
        newStatus = request.status; // No change
      }

      // 6. Update request if status changed
      if (newStatus != request.status) {
        final updatedRequest = request.copyWith(
          receivedQuantity: totalReceived,
          donorCount: donations.length,
          status: newStatus,
          updatedAt: DateTime.now(),
        );

        await _requestRepository.updateRequestProgress(
          updatedRequest.id,
          0, // donorCount - not used in this context
          updatedRequest.receivedQuantity,
        );
      }
    } catch (e) {
      throw FirestoreException(
        'Failed to update request status: ${e.toString()}',
        code: 'UPDATE_REQUEST_STATUS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get request fulfillment progress
  Future<Map<String, dynamic>> getRequestProgress(String requestId) async {
    try {
      // 1. Get the request
      final request = await _requestRepository.getRequestById(requestId);
      if (request == null) {
        throw FirestoreException('Request not found');
      }

      // 2. Get all donations for this request
      final donations = await _donationRepository.getRequestDonations(
        requestId,
      );

      // 3. Calculate statistics
      final totalDonations = donations.length;
      final completedDonations = donations
          .where((d) => d.status == DonationStatus.completed)
          .length;
      final pendingDonations = donations
          .where((d) => d.status == DonationStatus.pending)
          .length;
      final inTransitDonations = donations
          .where((d) => d.status == DonationStatus.inTransit)
          .length;

      final totalReceived = donations
          .where((d) => d.status == DonationStatus.completed)
          .fold(0, (sum, donation) => sum + donation.quantity);

      final fulfillmentPercentage = request.quantity > 0
          ? ((totalReceived / request.quantity) * 100).round()
          : 0;

      final isFullyFulfilled = totalReceived >= request.quantity;
      final remainingQuantity = request.quantity - totalReceived;

      return {
        'requestId': requestId,
        'requestedQuantity': request.quantity,
        'receivedQuantity': totalReceived,
        'remainingQuantity': remainingQuantity > 0 ? remainingQuantity : 0,
        'fulfillmentPercentage': fulfillmentPercentage,
        'isFullyFulfilled': isFullyFulfilled,
        'totalDonations': totalDonations,
        'completedDonations': completedDonations,
        'pendingDonations': pendingDonations,
        'inTransitDonations': inTransitDonations,
        'status': request.status.name,
      };
    } catch (e) {
      throw FirestoreException(
        'Failed to get request progress: ${e.toString()}',
        code: 'GET_REQUEST_PROGRESS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get all requests with their fulfillment status
  Future<List<Map<String, dynamic>>> getAllRequestsWithProgress(
    String userId,
  ) async {
    try {
      // 1. Get all requests for the user
      final requests = await _requestRepository.getRecipientRequests(userId);

      // 2. Get progress for each request
      final requestsWithProgress = <Map<String, dynamic>>[];
      for (final request in requests) {
        final progress = await getRequestProgress(request.id);
        requestsWithProgress.add({
          'request': request.toMap(),
          'progress': progress,
        });
      }

      return requestsWithProgress;
    } catch (e) {
      throw FirestoreException(
        'Failed to get requests with progress: ${e.toString()}',
        code: 'GET_REQUESTS_WITH_PROGRESS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Check if a request can be marked as completed
  Future<bool> canCompleteRequest(String requestId) async {
    try {
      final progress = await getRequestProgress(requestId);
      return progress['isFullyFulfilled'] as bool;
    } catch (e) {
      return false;
    }
  }

  /// Get donor statistics for a specific request
  Future<Map<String, dynamic>> getRequestDonorStats(String requestId) async {
    try {
      final donations = await _donationRepository.getRequestDonations(
        requestId,
      );

      final donorCount = donations.map((d) => d.donorId).toSet().length;
      final totalDonatedAmount = donations
          .where((d) => d.status == DonationStatus.completed)
          .fold(0.0, (sum, donation) => sum + donation.amount);

      return {
        'donorCount': donorCount,
        'totalDonatedAmount': totalDonatedAmount,
        'averageDonationAmount': donations.isNotEmpty
            ? totalDonatedAmount / donations.length
            : 0.0,
      };
    } catch (e) {
      throw FirestoreException(
        'Failed to get donor stats: ${e.toString()}',
        code: 'GET_DONOR_STATS_ERROR',
        details: e.toString(),
      );
    }
  }
}
