import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';

class DonationDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'donations';

  // Create a new donation
  Future<DonationModel> createDonation(DonationModel donation) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      // Set initial status to confirmed (simplified workflow)
      final donationWithId = donation.copyWith(
        id: docRef.id,
        status: DonationStatus.confirmed,
      );

      await docRef.set(donationWithId.toFirestoreMap());
      return donationWithId;
    } catch (e) {
      throw Exception('Failed to create donation: $e');
    }
  }

  // Get donations for a specific donor
  Future<List<DonationModel>> getDonorDonations(String donorId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donorId', isEqualTo: donorId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load donor donations: $e');
    }
  }

  // Get donations for a specific request
  Future<List<DonationModel>> getRequestDonations(String requestId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('requestId', isEqualTo: requestId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load request donations: $e');
    }
  }

  // Get donations for a specific recipient
  Future<List<DonationModel>> getRecipientDonations(String recipientId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: recipientId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load recipient donations: $e');
    }
  }

  // Get a specific donation by ID
  Future<DonationModel?> getDonationById(String donationId) async {
    try {
      final docSnapshot = await _firestore
          .collection(_collection)
          .doc(donationId)
          .get();

      if (docSnapshot.exists) {
        return DonationModel.fromMap({
          ...docSnapshot.data()!,
          'id': docSnapshot.id,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load donation: $e');
    }
  }

  // Update donation status
  Future<void> updateDonationStatus(
    String donationId,
    DonationStatus status,
  ) async {
    try {
      await _firestore.collection(_collection).doc(donationId).update({
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update donation status: $e');
    }
  }

  // Update donation details
  Future<void> updateDonation(
    String donationId,
    Map<String, dynamic> updates,
  ) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection(_collection).doc(donationId).update(updates);
    } catch (e) {
      throw Exception('Failed to update donation: $e');
    }
  }

  // Delete a donation
  Future<void> deleteDonation(String donationId) async {
    try {
      await _firestore.collection(_collection).doc(donationId).delete();
    } catch (e) {
      throw Exception('Failed to delete donation: $e');
    }
  }

  // Get donation statistics for a user
  Future<Map<String, dynamic>> getDonationStats(
    String userId,
    String userType,
  ) async {
    try {
      String fieldName = userType == 'donor' ? 'donorId' : 'recipientId';

      final querySnapshot = await _firestore
          .collection(_collection)
          .where(fieldName, isEqualTo: userId)
          .get();

      final donations = querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();

      int totalDonations = donations.length;
      int completedDonations = donations
          .where((d) => d.status == DonationStatus.completed)
          .length;
      int pendingDonations = donations
          .where((d) => d.status == DonationStatus.pending)
          .length;
      int confirmedDonations = donations
          .where((d) => d.status == DonationStatus.confirmed)
          .length;

      double totalAmount = donations
          .where((d) => d.donationType == DonationType.money)
          .fold(0.0, (sum, donation) => sum + donation.amount);

      int totalItems = donations
          .where((d) => d.donationType == DonationType.items)
          .fold(0, (sum, donation) => sum + donation.quantity);

      return {
        'totalDonations': totalDonations,
        'completedDonations': completedDonations,
        'pendingDonations': pendingDonations,
        'confirmedDonations': confirmedDonations,
        'totalAmount': totalAmount,
        'totalItems': totalItems,
      };
    } catch (e) {
      throw Exception('Failed to load donation statistics: $e');
    }
  }

  // Get donations by status
  Future<List<DonationModel>> getDonationsByStatus(String status) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load donations by status: $e');
    }
  }

  // Get donations by type
  Future<List<DonationModel>> getDonationsByType(String type) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donationType', isEqualTo: type)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load donations by type: $e');
    }
  }

  // Update request status
  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      await _firestore.collection('requests').doc(requestId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update request status: $e');
    }
  }

  // Get confirmed donations for recipient (simplified workflow)
  Future<List<DonationModel>> getConfirmedDonationsForRecipient(
    String recipientId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: recipientId)
          .where('status', isEqualTo: DonationStatus.confirmed.value)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load confirmed donations for recipient: $e');
    }
  }

  // Get in-transit donations for donor (simplified workflow)
  Future<List<DonationModel>> getInTransitDonationsForDonor(
    String donorId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donorId', isEqualTo: donorId)
          .where('status', isEqualTo: DonationStatus.inTransit.value)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load in-transit donations for donor: $e');
    }
  }

  // Get completed donations for a recipient
  Future<List<DonationModel>> getCompletedDonationsForRecipient(
    String recipientId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: recipientId)
          .where('status', isEqualTo: DonationStatus.completed.value)
          .orderBy('completedAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => DonationModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load completed donations: $e');
    }
  }

  // Update donation with completion timestamp
  Future<void> markDonationAsCompleted(String donationId) async {
    try {
      await _firestore.collection(_collection).doc(donationId).update({
        'status': DonationStatus.completed.value,
        'completedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to mark donation as completed: $e');
    }
  }
}
