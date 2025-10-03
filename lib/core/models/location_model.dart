import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Location model for storing geographical information
class LocationModel {
  final String id;
  final String userId;
  final String address;
  final String city;
  final String district;
  final String province;
  final double latitude;
  final double longitude;
  final String? postalCode;
  final String? landmark;
  final LocationType type;
  final bool isDefault;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LocationModel({
    required this.id,
    required this.userId,
    required this.address,
    required this.city,
    required this.district,
    required this.province,
    required this.latitude,
    required this.longitude,
    this.postalCode,
    this.landmark,
    required this.type,
    this.isDefault = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      province: map['province'] ?? '',
      latitude: (map['latitude'] ?? 0.0).toDouble(),
      longitude: (map['longitude'] ?? 0.0).toDouble(),
      postalCode: map['postalCode'],
      landmark: map['landmark'],
      type: _getLocationTypeFromString(map['type'] ?? 'home'),
      isDefault: map['isDefault'] ?? false,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is Timestamp
                ? (map['createdAt'] as Timestamp).toDate()
                : map['createdAt'] as DateTime)
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] is Timestamp
                ? (map['updatedAt'] as Timestamp).toDate()
                : map['updatedAt'] as DateTime)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'address': address,
      'city': city,
      'district': district,
      'province': province,
      'latitude': latitude,
      'longitude': longitude,
      'postalCode': postalCode,
      'landmark': landmark,
      'type': type.value,
      'isDefault': isDefault,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'userId': userId,
      'address': address,
      'city': city,
      'district': district,
      'province': province,
      'latitude': latitude,
      'longitude': longitude,
      'postalCode': postalCode,
      'landmark': landmark,
      'type': type.value,
      'isDefault': isDefault,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  LocationModel copyWith({
    String? id,
    String? userId,
    String? address,
    String? city,
    String? district,
    String? province,
    double? latitude,
    double? longitude,
    String? postalCode,
    String? landmark,
    LocationType? type,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return LocationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      address: address ?? this.address,
      city: city ?? this.city,
      district: district ?? this.district,
      province: province ?? this.province,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      postalCode: postalCode ?? this.postalCode,
      landmark: landmark ?? this.landmark,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Calculate distance to another location in kilometers
  double distanceTo(LocationModel other) {
    return _calculateDistance(
      latitude,
      longitude,
      other.latitude,
      other.longitude,
    );
  }

  /// Calculate distance to coordinates in kilometers
  double distanceToCoordinates(double lat, double lng) {
    return _calculateDistance(latitude, longitude, lat, lng);
  }

  /// Get full address string
  String get fullAddress {
    final parts = [
      address,
      city,
      district,
      province,
    ].where((part) => part.isNotEmpty);
    return parts.join(', ');
  }

  /// Get short address (city, district)
  String get shortAddress {
    final parts = [city, district].where((part) => part.isNotEmpty);
    return parts.join(', ');
  }

  /// Check if location is within specified radius (in km)
  bool isWithinRadius(LocationModel other, double radiusKm) {
    return distanceTo(other) <= radiusKm;
  }

  /// Check if coordinates are within specified radius (in km)
  bool isCoordinatesWithinRadius(double lat, double lng, double radiusKm) {
    return distanceToCoordinates(lat, lng) <= radiusKm;
  }

  static LocationType _getLocationTypeFromString(String value) {
    switch (value.toLowerCase()) {
      case 'home':
        return LocationType.home;
      case 'work':
        return LocationType.work;
      case 'school':
        return LocationType.school;
      case 'organization':
        return LocationType.organization;
      case 'other':
        return LocationType.other;
      default:
        return LocationType.home;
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

/// Location types for different purposes
enum LocationType { home, work, school, organization, other }

extension LocationTypeExtension on LocationType {
  String get value {
    switch (this) {
      case LocationType.home:
        return 'home';
      case LocationType.work:
        return 'work';
      case LocationType.school:
        return 'school';
      case LocationType.organization:
        return 'organization';
      case LocationType.other:
        return 'other';
    }
  }

  String get displayName {
    switch (this) {
      case LocationType.home:
        return 'Home';
      case LocationType.work:
        return 'Work';
      case LocationType.school:
        return 'School';
      case LocationType.organization:
        return 'Organization';
      case LocationType.other:
        return 'Other';
    }
  }
}

/// Location-based match result
class LocationMatchResult {
  final String id;
  final String requestId;
  final String donationId;
  final String recipientId;
  final String donorId;
  final double distanceKm;
  final LocationModel recipientLocation;
  final LocationModel donorLocation;
  final double matchScore;
  final List<String> matchReasons;
  final DateTime createdAt;

  const LocationMatchResult({
    required this.id,
    required this.requestId,
    required this.donationId,
    required this.recipientId,
    required this.donorId,
    required this.distanceKm,
    required this.recipientLocation,
    required this.donorLocation,
    required this.matchScore,
    required this.matchReasons,
    required this.createdAt,
  });

  factory LocationMatchResult.fromMap(Map<String, dynamic> map) {
    return LocationMatchResult(
      id: map['id'] ?? '',
      requestId: map['requestId'] ?? '',
      donationId: map['donationId'] ?? '',
      recipientId: map['recipientId'] ?? '',
      donorId: map['donorId'] ?? '',
      distanceKm: (map['distanceKm'] ?? 0.0).toDouble(),
      recipientLocation: LocationModel.fromMap(map['recipientLocation'] ?? {}),
      donorLocation: LocationModel.fromMap(map['donorLocation'] ?? {}),
      matchScore: (map['matchScore'] ?? 0.0).toDouble(),
      matchReasons: List<String>.from(map['matchReasons'] ?? []),
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is Timestamp
                ? (map['createdAt'] as Timestamp).toDate()
                : map['createdAt'] as DateTime)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestId': requestId,
      'donationId': donationId,
      'recipientId': recipientId,
      'donorId': donorId,
      'distanceKm': distanceKm,
      'recipientLocation': recipientLocation.toMap(),
      'donorLocation': donorLocation.toMap(),
      'matchScore': matchScore,
      'matchReasons': matchReasons,
      'createdAt': createdAt,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'requestId': requestId,
      'donationId': donationId,
      'recipientId': recipientId,
      'donorId': donorId,
      'distanceKm': distanceKm,
      'recipientLocation': recipientLocation.toMap(),
      'donorLocation': donorLocation.toMap(),
      'matchScore': matchScore,
      'matchReasons': matchReasons,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

/// Location search filters
class LocationSearchFilters {
  final double? maxDistanceKm;
  final String? city;
  final String? district;
  final String? province;
  final LocationType? type;
  final bool? isDefault;

  const LocationSearchFilters({
    this.maxDistanceKm,
    this.city,
    this.district,
    this.province,
    this.type,
    this.isDefault,
  });

  Map<String, dynamic> toMap() {
    return {
      'maxDistanceKm': maxDistanceKm,
      'city': city,
      'district': district,
      'province': province,
      'type': type?.value,
      'isDefault': isDefault,
    };
  }
}
