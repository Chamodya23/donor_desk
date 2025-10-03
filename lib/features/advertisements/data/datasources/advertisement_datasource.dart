import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/models/advertisement_model.dart';
import '../../../../core/repositories/advertisement_repository.dart';

class AdvertisementDataSource implements AdvertisementRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'advertisements';

  @override
  Future<AdvertisementModel> createAdvertisement(
    AdvertisementModel advertisement,
  ) async {
    try {
      final docRef = await _firestore.collection(_collection).add({
        ...advertisement.toFirestore(),
        'id': advertisement.id,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return advertisement.copyWith(id: docRef.id);
    } catch (e) {
      throw Exception('Failed to create advertisement: $e');
    }
  }

  @override
  Future<List<AdvertisementModel>> getActiveAdvertisements() async {
    try {
      final now = DateTime.now();
      // Get both active and pending advertisements since there's no approval system
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('status', whereIn: ['active', 'pending'])
          .orderBy('createdAt', descending: true)
          .get();

      // Filter expired advertisements in memory to avoid complex index
      final advertisements = querySnapshot.docs
          .map((doc) => AdvertisementModel.fromFirestore(doc))
          .where((ad) => ad.expiresAt == null || ad.expiresAt!.isAfter(now))
          .toList();

      return advertisements;
    } catch (e) {
      throw Exception('Failed to get active advertisements: $e');
    }
  }

  @override
  Future<List<AdvertisementModel>> getDonorAdvertisements(
    String donorId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('donorId', isEqualTo: donorId)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => AdvertisementModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get donor advertisements: $e');
    }
  }

  @override
  Future<AdvertisementModel?> getAdvertisementById(String id) async {
    try {
      final doc = await _firestore.collection(_collection).doc(id).get();
      if (doc.exists) {
        return AdvertisementModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get advertisement by id: $e');
    }
  }

  @override
  Future<AdvertisementModel> updateAdvertisement(
    AdvertisementModel advertisement,
  ) async {
    try {
      await _firestore.collection(_collection).doc(advertisement.id).update({
        ...advertisement.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return advertisement;
    } catch (e) {
      throw Exception('Failed to update advertisement: $e');
    }
  }

  @override
  Future<void> deleteAdvertisement(String id) async {
    try {
      await _firestore.collection(_collection).doc(id).delete();
    } catch (e) {
      throw Exception('Failed to delete advertisement: $e');
    }
  }

  @override
  Future<void> incrementViewCount(String advertisementId) async {
    try {
      await _firestore.collection(_collection).doc(advertisementId).update({
        'viewCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to increment view count: $e');
    }
  }

  @override
  Future<void> incrementClickCount(String advertisementId) async {
    try {
      await _firestore.collection(_collection).doc(advertisementId).update({
        'clickCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception('Failed to increment click count: $e');
    }
  }

  @override
  Future<List<AdvertisementModel>> getAdvertisementsByType(String type) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('type', isEqualTo: type)
          .orderBy('createdAt', descending: true)
          .get();

      // Filter active advertisements in memory to avoid complex index
      final advertisements = querySnapshot.docs
          .map((doc) => AdvertisementModel.fromFirestore(doc))
          .where((ad) => ad.status.toString().split('.').last == 'active')
          .toList();

      return advertisements;
    } catch (e) {
      throw Exception('Failed to get advertisements by type: $e');
    }
  }

  @override
  Future<List<AdvertisementModel>> getAdvertisementsByStatus(
    String status,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('status', isEqualTo: status)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => AdvertisementModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to get advertisements by status: $e');
    }
  }
}
