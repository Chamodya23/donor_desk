import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/volunteer_model.dart';

class VolunteerDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new volunteer application
  Future<String> createVolunteerApplication(VolunteerModel volunteer) async {
    try {
      final docRef = await _firestore.collection('volunteers').add(volunteer.toFirestoreMap());
      
      // Update the volunteer with the generated ID
      await _firestore.collection('volunteers').doc(docRef.id).update({
        'id': docRef.id,
      });
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create volunteer application: $e');
    }
  }

  // Get volunteer applications by user ID
  Future<List<VolunteerModel>> getVolunteerApplicationsByUser(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('volunteers')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get volunteer applications: $e');
    }
  }

  // Get all volunteer applications (for admin)
  Future<List<VolunteerModel>> getAllVolunteerApplications() async {
    try {
      final querySnapshot = await _firestore
          .collection('volunteers')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get all volunteer applications: $e');
    }
  }

  // Get volunteer application by ID
  Future<VolunteerModel?> getVolunteerApplicationById(String applicationId) async {
    try {
      final doc = await _firestore.collection('volunteers').doc(applicationId).get();
      if (doc.exists) {
        return VolunteerModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get volunteer application: $e');
    }
  }

  // Update volunteer application status
  Future<void> updateVolunteerStatus(String applicationId, String status) async {
    try {
      await _firestore.collection('volunteers').doc(applicationId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update volunteer status: $e');
    }
  }

  // Update volunteer application
  Future<void> updateVolunteerApplication(VolunteerModel volunteer) async {
    try {
      await _firestore.collection('volunteers').doc(volunteer.id).update({
        ...volunteer.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update volunteer application: $e');
    }
  }

  // Delete volunteer application
  Future<void> deleteVolunteerApplication(String applicationId) async {
    try {
      await _firestore.collection('volunteers').doc(applicationId).delete();
    } catch (e) {
      throw Exception('Failed to delete volunteer application: $e');
    }
  }

  // Get volunteer statistics
  Future<Map<String, dynamic>> getVolunteerStats(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection('volunteers')
          .where('userId', isEqualTo: userId)
          .get();

      final applications = querySnapshot.docs
          .map((doc) => VolunteerModel.fromMap(doc.data()))
          .toList();

      int totalApplications = applications.length;
      int pendingApplications = applications
          .where((a) => a.status == 'pending')
          .length;
      int approvedApplications = applications
          .where((a) => a.status == 'approved')
          .length;
      int activeApplications = applications
          .where((a) => a.status == 'active')
          .length;

      return {
        'totalApplications': totalApplications,
        'pendingApplications': pendingApplications,
        'approvedApplications': approvedApplications,
        'activeApplications': activeApplications,
      };
    } catch (e) {
      throw Exception('Failed to get volunteer stats: $e');
    }
  }

  // Get volunteers by type
  Future<List<VolunteerModel>> getVolunteersByType(String volunteerType) async {
    try {
      final querySnapshot = await _firestore
          .collection('volunteers')
          .where('volunteerType', isEqualTo: volunteerType)
          .where('status', isEqualTo: 'approved')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get volunteers by type: $e');
    }
  }

  // Get volunteers by area/district
  Future<List<VolunteerModel>> getVolunteersByArea(String area) async {
    try {
      final querySnapshot = await _firestore
          .collection('volunteers')
          .where('areaDistrict', isEqualTo: area)
          .where('status', isEqualTo: 'approved')
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => VolunteerModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to get volunteers by area: $e');
    }
  }
}
