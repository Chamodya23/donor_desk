import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/smart_match_model.dart';
import '../exceptions/firestore_exception.dart';

class SmartMatchingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'smart_matches';

  /// Create a new smart match
  Future<SmartMatchModel> createMatch(SmartMatchModel match) async {
    try {
      await _firestore.collection(_collection).doc(match.id).set(match.toMap());
      return match;
    } catch (e) {
      throw FirestoreException(
        'Failed to create smart match: ${e.toString()}',
        code: 'CREATE_MATCH_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Create multiple smart matches
  Future<List<SmartMatchModel>> createMatches(
    List<SmartMatchModel> matches,
  ) async {
    try {
      final batch = _firestore.batch();

      for (SmartMatchModel match in matches) {
        batch.set(
          _firestore.collection(_collection).doc(match.id),
          match.toMap(),
        );
      }

      await batch.commit();
      return matches;
    } catch (e) {
      throw FirestoreException(
        'Failed to create smart matches: ${e.toString()}',
        code: 'CREATE_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get smart match by ID
  Future<SmartMatchModel?> getMatchById(String matchId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(matchId).get();

      if (doc.exists) {
        return SmartMatchModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw FirestoreException(
        'Failed to get smart match: ${e.toString()}',
        code: 'GET_MATCH_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get all matches for a specific request
  Future<List<SmartMatchModel>> getMatchesForRequest(String requestId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('requestId', isEqualTo: requestId)
          .orderBy('matchScore', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SmartMatchModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get matches for request: ${e.toString()}',
        code: 'GET_REQUEST_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get all matches for a specific donation
  Future<List<SmartMatchModel>> getMatchesForDonation(String donationId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donationId', isEqualTo: donationId)
          .orderBy('matchScore', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SmartMatchModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get matches for donation: ${e.toString()}',
        code: 'GET_DONATION_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get all matches for a recipient
  Future<List<SmartMatchModel>> getMatchesForRecipient(
    String recipientId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: recipientId)
          .where('isRejected', isEqualTo: false)
          .orderBy('matchScore', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SmartMatchModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get matches for recipient: ${e.toString()}',
        code: 'GET_RECIPIENT_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get all matches for a donor
  Future<List<SmartMatchModel>> getMatchesForDonor(String donorId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donorId', isEqualTo: donorId)
          .where('isRejected', isEqualTo: false)
          .orderBy('matchScore', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SmartMatchModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get matches for donor: ${e.toString()}',
        code: 'GET_DONOR_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get pending matches for a recipient (not viewed yet)
  Future<List<SmartMatchModel>> getPendingMatchesForRecipient(
    String recipientId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('recipientId', isEqualTo: recipientId)
          .where('viewedAt', isNull: true)
          .where('isRejected', isEqualTo: false)
          .orderBy('matchScore', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SmartMatchModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get pending matches: ${e.toString()}',
        code: 'GET_PENDING_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get pending matches for a donor (not viewed yet)
  Future<List<SmartMatchModel>> getPendingMatchesForDonor(
    String donorId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donorId', isEqualTo: donorId)
          .where('viewedAt', isNull: true)
          .where('isRejected', isEqualTo: false)
          .orderBy('matchScore', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => SmartMatchModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to get pending matches: ${e.toString()}',
        code: 'GET_PENDING_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Update match status (accept/reject)
  Future<void> updateMatchStatus(
    String matchId, {
    bool? isAccepted,
    bool? isRejected,
    String? notes,
  }) async {
    try {
      final updateData = <String, dynamic>{};

      if (isAccepted != null) updateData['isAccepted'] = isAccepted;
      if (isRejected != null) updateData['isRejected'] = isRejected;
      if (notes != null) updateData['notes'] = notes;

      updateData['updatedAt'] = Timestamp.fromDate(DateTime.now());

      await _firestore.collection(_collection).doc(matchId).update(updateData);
    } catch (e) {
      throw FirestoreException(
        'Failed to update match status: ${e.toString()}',
        code: 'UPDATE_MATCH_STATUS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Mark match as viewed
  Future<void> markMatchAsViewed(String matchId) async {
    try {
      await _firestore.collection(_collection).doc(matchId).update({
        'viewedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw FirestoreException(
        'Failed to mark match as viewed: ${e.toString()}',
        code: 'MARK_VIEWED_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Delete a match
  Future<void> deleteMatch(String matchId) async {
    try {
      await _firestore.collection(_collection).doc(matchId).delete();
    } catch (e) {
      throw FirestoreException(
        'Failed to delete match: ${e.toString()}',
        code: 'DELETE_MATCH_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Delete all matches for a request
  Future<void> deleteMatchesForRequest(String requestId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('requestId', isEqualTo: requestId)
          .get();

      final batch = _firestore.batch();
      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw FirestoreException(
        'Failed to delete matches for request: ${e.toString()}',
        code: 'DELETE_REQUEST_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Delete all matches for a donation
  Future<void> deleteMatchesForDonation(String donationId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donationId', isEqualTo: donationId)
          .get();

      final batch = _firestore.batch();
      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw FirestoreException(
        'Failed to delete matches for donation: ${e.toString()}',
        code: 'DELETE_DONATION_MATCHES_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Stream matches for a recipient
  Stream<List<SmartMatchModel>> streamMatchesForRecipient(String recipientId) {
    return _firestore
        .collection(_collection)
        .where('recipientId', isEqualTo: recipientId)
        .where('isRejected', isEqualTo: false)
        .orderBy('matchScore', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SmartMatchModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Stream matches for a donor
  Stream<List<SmartMatchModel>> streamMatchesForDonor(String donorId) {
    return _firestore
        .collection(_collection)
        .where('donorId', isEqualTo: donorId)
        .where('isRejected', isEqualTo: false)
        .orderBy('matchScore', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => SmartMatchModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Get match statistics
  Future<Map<String, int>> getMatchStatistics(
    String userId, {
    bool isRecipient = true,
  }) async {
    try {
      final field = isRecipient ? 'recipientId' : 'donorId';

      final querySnapshot = await _firestore
          .collection(_collection)
          .where(field, isEqualTo: userId)
          .get();

      final stats = <String, int>{
        'total': 0,
        'accepted': 0,
        'rejected': 0,
        'pending': 0,
        'viewed': 0,
        'unviewed': 0,
      };

      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        stats['total'] = stats['total']! + 1;

        if (data['isAccepted'] == true) {
          stats['accepted'] = stats['accepted']! + 1;
        } else if (data['isRejected'] == true) {
          stats['rejected'] = stats['rejected']! + 1;
        } else {
          stats['pending'] = stats['pending']! + 1;
        }

        if (data['viewedAt'] != null) {
          stats['viewed'] = stats['viewed']! + 1;
        } else {
          stats['unviewed'] = stats['unviewed']! + 1;
        }
      }

      return stats;
    } catch (e) {
      throw FirestoreException(
        'Failed to get match statistics: ${e.toString()}',
        code: 'GET_STATISTICS_ERROR',
        details: e.toString(),
      );
    }
  }
}
