import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/volunteer_request_model.dart';
import '../exceptions/firestore_exception.dart';

class VolunteerRequestRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'volunteer_requests';

  // Create a new volunteer request
  Future<String> createVolunteerRequest(VolunteerRequestModel request) async {
    try {
      final docRef = await _firestore
          .collection(_collection)
          .add(request.toFirestoreMap());
      await docRef.update({'id': docRef.id});
      return docRef.id;
    } catch (e) {
      throw FirestoreException(
        'Failed to create volunteer request: ${e.toString()}',
      );
    }
  }

  // Get all volunteer requests
  Future<List<VolunteerRequestModel>> getAllVolunteerRequests() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer requests: ${e.toString()}',
      );
    }
  }

  // Get volunteer requests by recipient ID
  Future<List<VolunteerRequestModel>> getVolunteerRequestsByRecipient(
    String recipientId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: recipientId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch recipient volunteer requests: ${e.toString()}',
      );
    }
  }

  // Get volunteer requests by type
  Future<List<VolunteerRequestModel>> getVolunteerRequestsByType(
    VolunteerRequestType type,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('type', isEqualTo: type.value)
          .where('status', isEqualTo: VolunteerRequestStatus.pending.value)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer requests by type: ${e.toString()}',
      );
    }
  }

  // Get volunteer requests by district
  Future<List<VolunteerRequestModel>> getVolunteerRequestsByDistrict(
    String district,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('district', isEqualTo: district)
          .where('status', isEqualTo: VolunteerRequestStatus.pending.value)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerRequestModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer requests by district: ${e.toString()}',
      );
    }
  }

  // Get a specific volunteer request by ID
  Future<VolunteerRequestModel?> getVolunteerRequestById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return VolunteerRequestModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer request: ${e.toString()}',
      );
    }
  }

  // Update volunteer request
  Future<void> updateVolunteerRequest(VolunteerRequestModel request) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(request.id)
          .update(request.toFirestoreMap());
    } catch (e) {
      throw FirestoreException(
        'Failed to update volunteer request: ${e.toString()}',
      );
    }
  }

  // Add volunteer application to request
  Future<void> addVolunteerApplication(
    String requestId,
    String volunteerId,
  ) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'appliedVolunteerIds': FieldValue.arrayUnion([volunteerId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException(
        'Failed to add volunteer application: ${e.toString()}',
      );
    }
  }

  // Remove volunteer application from request
  Future<void> removeVolunteerApplication(
    String requestId,
    String volunteerId,
  ) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'appliedVolunteerIds': FieldValue.arrayRemove([volunteerId]),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException(
        'Failed to remove volunteer application: ${e.toString()}',
      );
    }
  }

  // Select volunteers for request
  Future<void> selectVolunteers(
    String requestId,
    List<String> volunteerIds,
  ) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'selectedVolunteerIds': volunteerIds,
        'status': VolunteerRequestStatus.approved.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException('Failed to select volunteers: ${e.toString()}');
    }
  }

  // Update request status
  Future<void> updateRequestStatus(
    String requestId,
    VolunteerRequestStatus status,
  ) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw FirestoreException(
        'Failed to update request status: ${e.toString()}',
      );
    }
  }

  // Delete volunteer request
  Future<void> deleteVolunteerRequest(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw FirestoreException(
        'Failed to delete volunteer request: ${e.toString()}',
      );
    }
  }

  // Stream volunteer requests for real-time updates
  Stream<List<VolunteerRequestModel>> streamVolunteerRequests() {
    return _firestore
        .collection(_collection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VolunteerRequestModel.fromMap(doc.data()))
              .toList(),
        );
  }

  // Stream volunteer requests by recipient
  Stream<List<VolunteerRequestModel>> streamVolunteerRequestsByRecipient(
    String recipientId,
  ) {
    return _firestore
        .collection(_collection)
        .where('recipientId', isEqualTo: recipientId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VolunteerRequestModel.fromMap(doc.data()))
              .toList(),
        );
  }

  // Stream pending volunteer requests for volunteers
  Stream<List<VolunteerRequestModel>> streamPendingVolunteerRequests() {
    return _firestore
        .collection(_collection)
        .where('status', isEqualTo: VolunteerRequestStatus.pending.value)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VolunteerRequestModel.fromMap(doc.data()))
              .toList(),
        );
  }
}
