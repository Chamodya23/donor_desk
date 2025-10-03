import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/location_model.dart';
import '../exceptions/firestore_exception.dart';

class LocationRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _collection = 'user_locations';

  /// Create a new location for a user
  Future<LocationModel> createLocation(LocationModel location) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(location.id)
          .set(location.toFirestoreMap());
      return location;
    } catch (e) {
      throw FirestoreException(
        'Failed to create location: ${e.toString()}',
        code: 'CREATE_LOCATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get all locations for a specific user
  Future<List<LocationModel>> getUserLocations(String userId) async {
    try {
      // First try the optimized query with indexes
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('isDefault', descending: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => LocationModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      // If the indexed query fails, try a simpler query as fallback
      try {
        print('Indexed query failed, trying fallback query: $e');
        final fallbackQuery = await _firestore
            .collection(_collection)
            .where('userId', isEqualTo: userId)
            .get();

        final locations = fallbackQuery.docs
            .map((doc) => LocationModel.fromMap(doc.data()))
            .toList();

        // Sort manually since we can't use orderBy without index
        locations.sort((a, b) {
          // First sort by isDefault (true first)
          final defaultComparison = b.isDefault.toString().compareTo(
            a.isDefault.toString(),
          );
          if (defaultComparison != 0) return defaultComparison;
          // Then sort by createdAt (newest first)
          return b.createdAt.compareTo(a.createdAt);
        });

        return locations;
      } catch (fallbackError) {
        throw FirestoreException(
          'Failed to get user locations: ${e.toString()}. Fallback also failed: ${fallbackError.toString()}',
          code: 'GET_USER_LOCATIONS_ERROR',
          details: e.toString(),
        );
      }
    }
  }

  /// Get default location for a user
  Future<LocationModel?> getDefaultLocation(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('isDefault', isEqualTo: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return LocationModel.fromMap(querySnapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      throw FirestoreException(
        'Failed to get default location: ${e.toString()}',
        code: 'GET_DEFAULT_LOCATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Get location by ID
  Future<LocationModel?> getLocationById(String locationId) async {
    try {
      final doc = await _firestore
          .collection(_collection)
          .doc(locationId)
          .get();

      if (doc.exists && doc.data() != null) {
        return LocationModel.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw FirestoreException(
        'Failed to get location: ${e.toString()}',
        code: 'GET_LOCATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Update location
  Future<void> updateLocation(LocationModel location) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(location.id)
          .update(location.toMap());
    } catch (e) {
      throw FirestoreException(
        'Failed to update location: ${e.toString()}',
        code: 'UPDATE_LOCATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Set default location for a user
  Future<void> setDefaultLocation(String userId, String locationId) async {
    try {
      final batch = _firestore.batch();

      // Remove default flag from all user locations
      final userLocations = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      for (QueryDocumentSnapshot doc in userLocations.docs) {
        batch.update(doc.reference, {'isDefault': false});
      }

      // Set new default location
      batch.update(_firestore.collection(_collection).doc(locationId), {
        'isDefault': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();
    } catch (e) {
      throw FirestoreException(
        'Failed to set default location: ${e.toString()}',
        code: 'SET_DEFAULT_LOCATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Delete location
  Future<void> deleteLocation(String locationId) async {
    try {
      await _firestore.collection(_collection).doc(locationId).delete();
    } catch (e) {
      throw FirestoreException(
        'Failed to delete location: ${e.toString()}',
        code: 'DELETE_LOCATION_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Search locations by filters
  Future<List<LocationModel>> searchLocations(
    LocationSearchFilters filters,
  ) async {
    try {
      Query query = _firestore.collection(_collection);

      if (filters.city != null) {
        query = query.where('city', isEqualTo: filters.city);
      }

      if (filters.district != null) {
        query = query.where('district', isEqualTo: filters.district);
      }

      if (filters.province != null) {
        query = query.where('province', isEqualTo: filters.province);
      }

      if (filters.type != null) {
        query = query.where('type', isEqualTo: filters.type!.value);
      }

      if (filters.isDefault != null) {
        query = query.where('isDefault', isEqualTo: filters.isDefault);
      }

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map(
            (doc) => LocationModel.fromMap(doc.data() as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      throw FirestoreException(
        'Failed to search locations: ${e.toString()}',
        code: 'SEARCH_LOCATIONS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Find locations within radius (requires geospatial queries)
  Future<List<LocationModel>> findLocationsWithinRadius(
    double latitude,
    double longitude,
    double radiusKm, {
    int? limit,
  }) async {
    try {
      // Note: This is a simplified implementation
      // For production, consider using Firestore's geospatial queries or
      // a service like Algolia for better geospatial search performance

      final querySnapshot = await _firestore.collection(_collection).get();
      final List<LocationModel> locations = [];

      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        final location = LocationModel.fromMap(
          doc.data() as Map<String, dynamic>,
        );

        // Calculate distance using Haversine formula
        final distance = _calculateDistance(
          latitude,
          longitude,
          location.latitude,
          location.longitude,
        );

        if (distance <= radiusKm) {
          locations.add(location);
        }
      }

      // Sort by distance
      locations.sort((a, b) {
        final distanceA = _calculateDistance(
          latitude,
          longitude,
          a.latitude,
          a.longitude,
        );
        final distanceB = _calculateDistance(
          latitude,
          longitude,
          b.latitude,
          b.longitude,
        );
        return distanceA.compareTo(distanceB);
      });

      // Apply limit if specified
      if (limit != null && locations.length > limit) {
        return locations.take(limit).toList();
      }

      return locations;
    } catch (e) {
      throw FirestoreException(
        'Failed to find locations within radius: ${e.toString()}',
        code: 'FIND_LOCATIONS_RADIUS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Stream user locations
  Stream<List<LocationModel>> streamUserLocations(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('isDefault', descending: true)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => LocationModel.fromMap(doc.data()))
              .toList(),
        );
  }

  /// Stream default location for a user
  Stream<LocationModel?> streamDefaultLocation(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .where('isDefault', isEqualTo: true)
        .limit(1)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.isNotEmpty
              ? LocationModel.fromMap(snapshot.docs.first.data())
              : null,
        );
  }

  /// Get location statistics for a user
  Future<Map<String, int>> getLocationStatistics(String userId) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();

      final stats = <String, int>{
        'total': 0,
        'home': 0,
        'work': 0,
        'school': 0,
        'organization': 0,
        'other': 0,
      };

      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        final data = doc.data() as Map<String, dynamic>?;
        if (data != null) {
          stats['total'] = stats['total']! + 1;

          final type = data['type'] as String?;
          if (type != null && stats.containsKey(type)) {
            stats[type] = stats[type]! + 1;
          }
        }
      }

      return stats;
    } catch (e) {
      throw FirestoreException(
        'Failed to get location statistics: ${e.toString()}',
        code: 'GET_LOCATION_STATISTICS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Batch create locations
  Future<List<LocationModel>> batchCreateLocations(
    List<LocationModel> locations,
  ) async {
    try {
      final batch = _firestore.batch();

      for (LocationModel location in locations) {
        batch.set(
          _firestore.collection(_collection).doc(location.id),
          location.toFirestoreMap(),
        );
      }

      await batch.commit();
      return locations;
    } catch (e) {
      throw FirestoreException(
        'Failed to batch create locations: ${e.toString()}',
        code: 'BATCH_CREATE_LOCATIONS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Batch update locations
  Future<void> batchUpdateLocations(List<LocationModel> locations) async {
    try {
      final batch = _firestore.batch();

      for (LocationModel location in locations) {
        batch.update(
          _firestore.collection(_collection).doc(location.id),
          location.toMap(),
        );
      }

      await batch.commit();
    } catch (e) {
      throw FirestoreException(
        'Failed to batch update locations: ${e.toString()}',
        code: 'BATCH_UPDATE_LOCATIONS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Batch delete locations
  Future<void> batchDeleteLocations(List<String> locationIds) async {
    try {
      final batch = _firestore.batch();

      for (String locationId in locationIds) {
        batch.delete(_firestore.collection(_collection).doc(locationId));
      }

      await batch.commit();
    } catch (e) {
      throw FirestoreException(
        'Failed to batch delete locations: ${e.toString()}',
        code: 'BATCH_DELETE_LOCATIONS_ERROR',
        details: e.toString(),
      );
    }
  }

  /// Calculate distance between two coordinates using Haversine formula
  static double _calculateDistance(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double earthRadius = 6371; // Earth's radius in kilometers

    final double dLat = _degreesToRadians(lat2 - lat1);
    final double dLon = _degreesToRadians(lon2 - lon1);

    final double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final double c = 2 * asin(sqrt(a));

    return earthRadius * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (3.14159265359 / 180);
  }
}
