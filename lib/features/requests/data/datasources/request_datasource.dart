import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/request_model.dart';

class RequestDataSource {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'requests';

  // Create a new request
  Future<RequestModel> createRequest(RequestModel request) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final requestWithId = request.copyWith(id: docRef.id);

      await docRef.set(requestWithId.toFirestoreMap());
      return requestWithId;
    } catch (e) {
      throw Exception('Failed to create request: $e');
    }
  }

  // Get requests for a specific recipient
  Future<List<RequestModel>> getRecipientRequests(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RequestModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load recipient requests: $e');
    }
  }

  // Get all requests (for donors to browse) - including pending and approved
  Future<List<RequestModel>> getAllRequests() async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('status', whereIn: ['pending', 'approved'])
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RequestModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load requests: $e');
    }
  }

  // Get user details for a request
  Future<Map<String, dynamic>?> getUserDetails(String userId) async {
    try {
      final docSnapshot = await _firestore
          .collection('users')
          .doc(userId)
          .get();
      if (docSnapshot.exists) {
        return docSnapshot.data();
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load user details: $e');
    }
  }

  // Get a specific request by ID
  Future<RequestModel?> getRequestById(String requestId) async {
    try {
      final docSnapshot = await _firestore
          .collection(_collection)
          .doc(requestId)
          .get();

      if (docSnapshot.exists) {
        return RequestModel.fromMap({
          ...docSnapshot.data()!,
          'id': docSnapshot.id,
        });
      }
      return null;
    } catch (e) {
      throw Exception('Failed to load request: $e');
    }
  }

  // Update request status
  Future<void> updateRequestStatus(String requestId, String status) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update request status: $e');
    }
  }

  // Update request donor count and received quantity
  Future<void> updateRequestProgress(
    String requestId,
    int donorCount,
    int receivedQuantity,
  ) async {
    try {
      await _firestore.collection(_collection).doc(requestId).update({
        'donorCount': donorCount,
        'receivedQuantity': receivedQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to update request progress: $e');
    }
  }

  // Delete a request
  Future<void> deleteRequest(String requestId) async {
    try {
      await _firestore.collection(_collection).doc(requestId).delete();
    } catch (e) {
      throw Exception('Failed to delete request: $e');
    }
  }

  // Get request statistics for a user
  Future<Map<String, dynamic>> getRequestStats(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      final requests = querySnapshot.docs
          .map((doc) => RequestModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();

      int totalRequests = requests.length;
      int fulfilledRequests = requests
          .where((r) => r.status == RequestStatus.completed)
          .length;
      int pendingRequests = requests
          .where((r) => r.status == RequestStatus.pending)
          .length;
      int approvedRequests = requests
          .where((r) => r.status == RequestStatus.approved)
          .length;

      int totalItemsRequested = requests.fold(
        0,
        (sum, request) => sum + request.quantity,
      );
      int totalItemsReceived = requests.fold(
        0,
        (sum, request) => sum + request.receivedQuantity,
      );

      return {
        'totalRequests': totalRequests,
        'fulfilledRequests': fulfilledRequests,
        'pendingRequests': pendingRequests,
        'approvedRequests': approvedRequests,
        'totalItemsRequested': totalItemsRequested,
        'totalItemsReceived': totalItemsReceived,
      };
    } catch (e) {
      throw Exception('Failed to load request statistics: $e');
    }
  }

  // Get requests by category
  Future<List<RequestModel>> getRequestsByCategory(String category) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('category', isEqualTo: category)
          .where('status', whereIn: ['pending', 'approved'])
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RequestModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load requests by category: $e');
    }
  }

  // Get requests by urgency
  Future<List<RequestModel>> getRequestsByUrgency(String urgency) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('urgency', isEqualTo: urgency)
          .where('status', whereIn: ['pending', 'approved'])
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => RequestModel.fromMap({...doc.data(), 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to load requests by urgency: $e');
    }
  }
}
