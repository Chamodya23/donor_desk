import '../../core/models/donation_model.dart';
import '../../features/donations/data/datasources/donation_datasource.dart';
import '../../shared/enums/donation_status.dart';

class DonationRepository {
  final DonationDataSource _donationDataSource = DonationDataSource();

  // Create a new donation
  Future<DonationModel> createDonation(DonationModel donation) async {
    return await _donationDataSource.createDonation(donation);
  }

  // Get donations for a specific donor
  Future<List<DonationModel>> getDonorDonations(String donorId) async {
    return await _donationDataSource.getDonorDonations(donorId);
  }

  // Get donations for a specific request
  Future<List<DonationModel>> getRequestDonations(String requestId) async {
    return await _donationDataSource.getRequestDonations(requestId);
  }

  // Get donations for a specific recipient
  Future<List<DonationModel>> getRecipientDonations(String recipientId) async {
    return await _donationDataSource.getRecipientDonations(recipientId);
  }

  // Get a specific donation by ID
  Future<DonationModel?> getDonationById(String donationId) async {
    return await _donationDataSource.getDonationById(donationId);
  }

  // Update donation status
  Future<void> updateDonationStatus(
    String donationId,
    DonationStatus status,
  ) async {
    await _donationDataSource.updateDonationStatus(donationId, status);
  }

  // Update donation details
  Future<void> updateDonation(
    String donationId,
    Map<String, dynamic> updates,
  ) async {
    await _donationDataSource.updateDonation(donationId, updates);
  }

  // Delete a donation
  Future<void> deleteDonation(String donationId) async {
    await _donationDataSource.deleteDonation(donationId);
  }

  // Get donation statistics for a user
  Future<Map<String, dynamic>> getDonationStats(
    String userId,
    String userType,
  ) async {
    return await _donationDataSource.getDonationStats(userId, userType);
  }

  // Get donations by status
  Future<List<DonationModel>> getDonationsByStatus(String status) async {
    return await _donationDataSource.getDonationsByStatus(status);
  }

  // Get donations by type
  Future<List<DonationModel>> getDonationsByType(String type) async {
    return await _donationDataSource.getDonationsByType(type);
  }

  // Update request status
  Future<void> updateRequestStatus(String requestId, String status) async {
    await _donationDataSource.updateRequestStatus(requestId, status);
  }

  // Get confirmed donations for recipient (simplified workflow)
  Future<List<DonationModel>> getConfirmedDonationsForRecipient(
    String recipientId,
  ) async {
    return await _donationDataSource.getConfirmedDonationsForRecipient(
      recipientId,
    );
  }

  // Get in-transit donations for donor (simplified workflow)
  Future<List<DonationModel>> getInTransitDonationsForDonor(
    String donorId,
  ) async {
    return await _donationDataSource.getInTransitDonationsForDonor(donorId);
  }

  // Get completed donations for a recipient
  Future<List<DonationModel>> getCompletedDonationsForRecipient(
    String recipientId,
  ) async {
    return await _donationDataSource.getCompletedDonationsForRecipient(
      recipientId,
    );
  }

  // Mark donation as completed
  Future<void> markDonationAsCompleted(String donationId) async {
    await _donationDataSource.markDonationAsCompleted(donationId);
  }
}
