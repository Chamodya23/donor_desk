import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/volunteer_application_model.dart';
import '../exceptions/firestore_exception.dart';

class VolunteerApplicationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'volunteer_applications';

  // Create a new volunteer application
  Future<String> createVolunteerApplication(
    VolunteerApplicationModel application,
  ) async {
    try {
      final docRef = await _firestore
          .collection(_collection)
          .add(application.toFirestoreMap());
      await docRef.update({'id': docRef.id});
      return docRef.id;
    } catch (e) {
      throw FirestoreException(
        'Failed to create volunteer application: ${e.toString()}',
      );
    }
  }

  // Get all applications for a specific volunteer request
  Future<List<VolunteerApplicationModel>> getApplicationsByRequestId(
    String requestId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('volunteerRequestId', isEqualTo: requestId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerApplicationModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer applications: ${e.toString()}',
      );
    }
  }

  // Get all applications by a specific volunteer
  Future<List<VolunteerApplicationModel>> getApplicationsByVolunteerId(
    String volunteerId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('volunteerId', isEqualTo: volunteerId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerApplicationModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer applications: ${e.toString()}',
      );
    }
  }

  // Get a specific application by ID
  Future<VolunteerApplicationModel?> getApplicationById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return VolunteerApplicationModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer application: ${e.toString()}',
      );
    }
  }

  // Check if volunteer has already applied to a request
  Future<bool> hasVolunteerApplied(String requestId, String volunteerId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('volunteerRequestId', isEqualTo: requestId)
          .where('volunteerId', isEqualTo: volunteerId)
          .limit(1)
          .get();

      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      throw FirestoreException(
        'Failed to check application status: ${e.toString()}',
      );
    }
  }

  // Update application status
  Future<void> updateApplicationStatus(
    String applicationId,
    VolunteerApplicationStatus status, {
    String? rejectionReason,
  }) async {
    try {
      final updateData = {
        'status': status.value,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (rejectionReason != null) {
        updateData['rejectionReason'] = rejectionReason;
      }

      await _firestore
          .collection(_collection)
          .doc(applicationId)
          .update(updateData);
    } catch (e) {
      throw FirestoreException(
        'Failed to update application status: ${e.toString()}',
      );
    }
  }

  // Update application
  Future<void> updateApplication(VolunteerApplicationModel application) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(application.id)
          .update(application.toFirestoreMap());
    } catch (e) {
      throw FirestoreException(
        'Failed to update volunteer application: ${e.toString()}',
      );
    }
  }

  // Delete application
  Future<void> deleteApplication(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw FirestoreException(
        'Failed to delete volunteer application: ${e.toString()}',
      );
    }
  }

  // Stream applications for a specific request
  Stream<List<VolunteerApplicationModel>> streamApplicationsByRequestId(
    String requestId,
  ) {
    return _firestore
        .collection(_collection)
        .where('volunteerRequestId', isEqualTo: requestId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VolunteerApplicationModel.fromMap(doc.data()))
              .toList(),
        );
  }

  // Stream applications by volunteer
  Stream<List<VolunteerApplicationModel>> streamApplicationsByVolunteerId(
    String volunteerId,
  ) {
    return _firestore
        .collection(_collection)
        .where('volunteerId', isEqualTo: volunteerId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => VolunteerApplicationModel.fromMap(doc.data()))
              .toList(),
        );
  }
}
