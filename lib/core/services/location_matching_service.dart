import 'dart:math';
import '../models/location_model.dart';
import '../models/request_model.dart';
import '../models/donation_model.dart';
import '../../shared/enums/donation_status.dart';

/// Service for location-based matching and suggestions
class LocationMatchingService {
  // Default search radius in kilometers
  static const double defaultSearchRadius = 50.0;

  // Maximum search radius in kilometers
  static const double maxSearchRadius = 200.0;

  // Minimum search radius in kilometers
  static const double minSearchRadius = 5.0;

  /// Generate location-based matches for a specific request
  static List<LocationMatchResult> generateLocationMatchesForRequest(
    RequestModel request,
    List<DonationModel> availableDonations,
    List<LocationModel> recipientLocations,
    List<LocationModel> donorLocations, {
    double? maxDistanceKm,
  }) {
    final List<LocationMatchResult> matches = [];
    final double searchRadius = maxDistanceKm ?? defaultSearchRadius;

    // Get recipient's default location or first available location
    final recipientLocation = _getDefaultLocation(recipientLocations);
    if (recipientLocation == null) return matches;

    for (DonationModel donation in availableDonations) {
      // Skip if donation is not available
      if (donation.status != DonationStatus.pending) continue;

      // Skip if donor is the same as recipient
      if (donation.donorId == request.userId) continue;

      // Find donor's location
      final donorLocation = donorLocations
          .where((loc) => loc.userId == donation.donorId)
          .firstOrNull;

      if (donorLocation == null) continue;

      // Calculate distance
      final double distance = recipientLocation.distanceTo(donorLocation);

      // Skip if distance exceeds search radius
      if (distance > searchRadius) continue;

      // Calculate location-based match score
      final double locationScore = _calculateLocationMatchScore(
        distance,
        searchRadius,
      );

      // Calculate overall match score (combine with existing smart matching)
      final double overallScore = _calculateOverallMatchScore(
        request,
        donation,
        locationScore,
        distance,
      );

      // Only include matches with score >= 60 (good or better)
      if (overallScore >= 60) {
        final matchReasons = _getLocationMatchReasons(
          request,
          donation,
          distance,
          locationScore,
        );

        matches.add(
          LocationMatchResult(
            id: _generateLocationMatchId(),
            requestId: request.id,
            donationId: donation.id,
            recipientId: request.userId,
            donorId: donation.donorId,
            distanceKm: distance,
            recipientLocation: recipientLocation,
            donorLocation: donorLocation,
            matchScore: overallScore,
            matchReasons: matchReasons,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    // Sort by match score (highest first), then by distance (closest first)
    matches.sort((a, b) {
      final scoreComparison = b.matchScore.compareTo(a.matchScore);
      if (scoreComparison != 0) return scoreComparison;
      return a.distanceKm.compareTo(b.distanceKm);
    });

    return matches;
  }

  /// Generate location-based matches for a specific donation
  static List<LocationMatchResult> generateLocationMatchesForDonation(
    DonationModel donation,
    List<RequestModel> availableRequests,
    List<LocationModel> donorLocations,
    List<LocationModel> recipientLocations, {
    double? maxDistanceKm,
  }) {
    final List<LocationMatchResult> matches = [];
    final double searchRadius = maxDistanceKm ?? defaultSearchRadius;

    // Get donor's default location or first available location
    final donorLocation = _getDefaultLocation(donorLocations);
    if (donorLocation == null) return matches;

    for (RequestModel request in availableRequests) {
      // Skip if request is not approved
      if (request.status != RequestStatus.approved) continue;

      // Skip if donor is the same as recipient
      if (donation.donorId == request.userId) continue;

      // Find recipient's location
      final recipientLocation = recipientLocations
          .where((loc) => loc.userId == request.userId)
          .firstOrNull;

      if (recipientLocation == null) continue;

      // Calculate distance
      final double distance = donorLocation.distanceTo(recipientLocation);

      // Skip if distance exceeds search radius
      if (distance > searchRadius) continue;

      // Calculate location-based match score
      final double locationScore = _calculateLocationMatchScore(
        distance,
        searchRadius,
      );

      // Calculate overall match score
      final double overallScore = _calculateOverallMatchScore(
        request,
        donation,
        locationScore,
        distance,
      );

      // Only include matches with score >= 60 (good or better)
      if (overallScore >= 60) {
        final matchReasons = _getLocationMatchReasons(
          request,
          donation,
          distance,
          locationScore,
        );

        matches.add(
          LocationMatchResult(
            id: _generateLocationMatchId(),
            requestId: request.id,
            donationId: donation.id,
            recipientId: request.userId,
            donorId: donation.donorId,
            distanceKm: distance,
            recipientLocation: recipientLocation,
            donorLocation: donorLocation,
            matchScore: overallScore,
            matchReasons: matchReasons,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    // Sort by match score (highest first), then by distance (closest first)
    matches.sort((a, b) {
      final scoreComparison = b.matchScore.compareTo(a.matchScore);
      if (scoreComparison != 0) return scoreComparison;
      return a.distanceKm.compareTo(b.distanceKm);
    });

    return matches;
  }

  /// Find nearby requests within specified radius
  static List<RequestModel> findNearbyRequests(
    LocationModel userLocation,
    List<RequestModel> allRequests,
    List<LocationModel> allLocations, {
    double? maxDistanceKm,
    int? limit,
  }) {
    final double searchRadius = maxDistanceKm ?? defaultSearchRadius;
    final List<RequestModel> nearbyRequests = [];

    for (RequestModel request in allRequests) {
      if (request.status != RequestStatus.approved) continue;

      // Find recipient's location
      final recipientLocation = allLocations
          .where((loc) => loc.userId == request.userId)
          .firstOrNull;

      if (recipientLocation == null) continue;

      // Calculate distance
      final double distance = userLocation.distanceTo(recipientLocation);

      // Include if within radius
      if (distance <= searchRadius) {
        nearbyRequests.add(request);
      }
    }

    // Sort by distance (closest first)
    nearbyRequests.sort((a, b) {
      final locationA = allLocations
          .where((loc) => loc.userId == a.userId)
          .firstOrNull;
      final locationB = allLocations
          .where((loc) => loc.userId == b.userId)
          .firstOrNull;

      if (locationA == null || locationB == null) return 0;

      final distanceA = userLocation.distanceTo(locationA);
      final distanceB = userLocation.distanceTo(locationB);

      return distanceA.compareTo(distanceB);
    });

    // Apply limit if specified
    if (limit != null && nearbyRequests.length > limit) {
      return nearbyRequests.take(limit).toList();
    }

    return nearbyRequests;
  }

  /// Find nearby donors within specified radius
  static List<String> findNearbyDonors(
    LocationModel userLocation,
    List<LocationModel> allLocations,
    List<String> donorIds, {
    double? maxDistanceKm,
    int? limit,
  }) {
    final double searchRadius = maxDistanceKm ?? defaultSearchRadius;
    final List<MapEntry<String, double>> nearbyDonors = [];

    for (String donorId in donorIds) {
      final donorLocation = allLocations
          .where((loc) => loc.userId == donorId)
          .firstOrNull;

      if (donorLocation == null) continue;

      final double distance = userLocation.distanceTo(donorLocation);

      if (distance <= searchRadius) {
        nearbyDonors.add(MapEntry(donorId, distance));
      }
    }

    // Sort by distance (closest first)
    nearbyDonors.sort((a, b) => a.value.compareTo(b.value));

    // Apply limit if specified
    if (limit != null && nearbyDonors.length > limit) {
      return nearbyDonors.take(limit).map((entry) => entry.key).toList();
    }

    return nearbyDonors.map((entry) => entry.key).toList();
  }

  /// Get location-based suggestions for a user
  static List<LocationSuggestion> getLocationSuggestions(
    String userId,
    LocationModel userLocation,
    List<RequestModel> allRequests,
    List<DonationModel> allDonations,
    List<LocationModel> allLocations, {
    double? maxDistanceKm,
    int? limit,
  }) {
    final double searchRadius = maxDistanceKm ?? defaultSearchRadius;
    final List<LocationSuggestion> suggestions = [];

    // Find nearby requests
    final nearbyRequests = findNearbyRequests(
      userLocation,
      allRequests,
      allLocations,
      maxDistanceKm: searchRadius,
      limit: limit,
    );

    for (RequestModel request in nearbyRequests) {
      final recipientLocation = allLocations
          .where((loc) => loc.userId == request.userId)
          .firstOrNull;

      if (recipientLocation == null) continue;

      final double distance = userLocation.distanceTo(recipientLocation);

      suggestions.add(
        LocationSuggestion(
          id: _generateSuggestionId(),
          type: SuggestionType.nearbyRequest,
          title: 'Nearby Request: ${request.title}',
          description:
              '${request.description.substring(0, min(100, request.description.length))}...',
          distanceKm: distance,
          location: recipientLocation,
          requestId: request.id,
          urgency: request.urgency,
          category: request.category,
          createdAt: DateTime.now(),
        ),
      );
    }

    // Sort by distance (closest first)
    suggestions.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

    // Apply limit if specified
    if (limit != null && suggestions.length > limit) {
      return suggestions.take(limit).toList();
    }

    return suggestions;
  }

  /// Calculate location-based match score (0.0 to 1.0)
  static double _calculateLocationMatchScore(
    double distance,
    double maxDistance,
  ) {
    if (distance <= 0) return 1.0;
    if (distance >= maxDistance) return 0.0;

    // Use exponential decay for better scoring
    // Closer distances get much higher scores
    final double normalizedDistance = distance / maxDistance;
    return exp(-3 * normalizedDistance); // Exponential decay
  }

  /// Calculate overall match score combining location and other factors
  static double _calculateOverallMatchScore(
    RequestModel request,
    DonationModel donation,
    double locationScore,
    double distance,
  ) {
    double totalScore = 0.0;

    // Location score (40% weight) - now more important
    totalScore += locationScore * 0.4;

    // Category matching (25% weight)
    final categoryScore = _calculateCategoryScore(
      request.category,
      donation.itemName,
    );
    totalScore += categoryScore * 0.25;

    // Quantity matching (20% weight)
    final quantityScore = _calculateQuantityScore(
      request.quantity,
      donation.quantity,
    );
    totalScore += quantityScore * 0.2;

    // Urgency bonus (10% weight)
    final urgencyScore = _calculateUrgencyScore(request.urgency);
    totalScore += urgencyScore * 0.1;

    // Distance penalty (5% weight) - closer is better
    final distanceScore = max(0, 1 - (distance / 100)); // Penalty for distance
    totalScore += distanceScore * 0.05;

    return (totalScore * 100).clamp(0, 100);
  }

  /// Calculate category match score
  static double _calculateCategoryScore(
    RequestCategory category,
    String itemName,
  ) {
    final itemNameLower = itemName.toLowerCase();

    switch (category) {
      case RequestCategory.books:
        return itemNameLower.contains('book') ||
                itemNameLower.contains('textbook')
            ? 1.0
            : 0.3;
      case RequestCategory.uniforms:
        return itemNameLower.contains('uniform') ||
                itemNameLower.contains('clothes')
            ? 1.0
            : 0.3;
      case RequestCategory.ict:
        return itemNameLower.contains('computer') ||
                itemNameLower.contains('laptop') ||
                itemNameLower.contains('tablet') ||
                itemNameLower.contains('projector')
            ? 1.0
            : 0.3;
      case RequestCategory.sports:
        return itemNameLower.contains('ball') ||
                itemNameLower.contains('sport') ||
                itemNameLower.contains('equipment')
            ? 1.0
            : 0.3;
      case RequestCategory.furniture:
        return itemNameLower.contains('desk') ||
                itemNameLower.contains('chair') ||
                itemNameLower.contains('table') ||
                itemNameLower.contains('furniture')
            ? 1.0
            : 0.3;
      case RequestCategory.specialNeeds:
        return itemNameLower.contains('special') ||
                itemNameLower.contains('adaptive')
            ? 1.0
            : 0.3;
      case RequestCategory.other:
        return 0.5; // Neutral score for other category
    }
  }

  /// Calculate quantity match score
  static double _calculateQuantityScore(
    int requestQuantity,
    int donationQuantity,
  ) {
    if (requestQuantity == donationQuantity) return 1.0;

    final ratio = donationQuantity / requestQuantity;
    if (ratio >= 1.0) return 0.9; // Donation has more than requested
    if (ratio >= 0.8) return 0.8; // Close match
    if (ratio >= 0.5) return 0.6; // Reasonable match
    return 0.3; // Partial match
  }

  /// Calculate urgency score
  static double _calculateUrgencyScore(RequestUrgency urgency) {
    switch (urgency) {
      case RequestUrgency.critical:
        return 1.0;
      case RequestUrgency.high:
        return 0.8;
      case RequestUrgency.medium:
        return 0.6;
      case RequestUrgency.low:
        return 0.4;
    }
  }

  /// Get location match reasons
  static List<String> _getLocationMatchReasons(
    RequestModel request,
    DonationModel donation,
    double distance,
    double locationScore,
  ) {
    final List<String> reasons = [];

    if (distance <= 5) {
      reasons.add('Very close location (${distance.toStringAsFixed(1)} km)');
    } else if (distance <= 15) {
      reasons.add('Nearby location (${distance.toStringAsFixed(1)} km)');
    } else if (distance <= 30) {
      reasons.add('Reasonable distance (${distance.toStringAsFixed(1)} km)');
    } else {
      reasons.add('Within search radius (${distance.toStringAsFixed(1)} km)');
    }

    if (locationScore >= 0.8) {
      reasons.add('Excellent location match');
    } else if (locationScore >= 0.6) {
      reasons.add('Good location match');
    }

    // Add category match reason
    final categoryScore = _calculateCategoryScore(
      request.category,
      donation.itemName,
    );
    if (categoryScore >= 0.8) {
      reasons.add('Perfect category match');
    } else if (categoryScore >= 0.6) {
      reasons.add('Good category match');
    }

    // Add urgency reason
    if (request.urgency == RequestUrgency.critical) {
      reasons.add('Critical urgency - immediate help needed');
    } else if (request.urgency == RequestUrgency.high) {
      reasons.add('High urgency - help needed soon');
    }

    return reasons;
  }

  /// Get default location from a list of locations
  static LocationModel? _getDefaultLocation(List<LocationModel> locations) {
    if (locations.isEmpty) return null;

    // Try to find default location first
    final defaultLocation = locations.where((loc) => loc.isDefault).firstOrNull;
    if (defaultLocation != null) return defaultLocation;

    // Return first location if no default found
    return locations.first;
  }

  /// Generate unique location match ID
  static String _generateLocationMatchId() {
    return 'loc_match_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }

  /// Generate unique suggestion ID
  static String _generateSuggestionId() {
    return 'suggestion_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }
}

/// Location-based suggestion model
class LocationSuggestion {
  final String id;
  final SuggestionType type;
  final String title;
  final String description;
  final double distanceKm;
  final LocationModel location;
  final String? requestId;
  final String? donationId;
  final RequestUrgency? urgency;
  final RequestCategory? category;
  final DateTime createdAt;

  const LocationSuggestion({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.distanceKm,
    required this.location,
    this.requestId,
    this.donationId,
    this.urgency,
    this.category,
    required this.createdAt,
  });

  factory LocationSuggestion.fromMap(Map<String, dynamic> map) {
    return LocationSuggestion(
      id: map['id'] ?? '',
      type: _getSuggestionTypeFromString(map['type'] ?? 'nearbyRequest'),
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      distanceKm: (map['distanceKm'] ?? 0.0).toDouble(),
      location: LocationModel.fromMap(map['location'] ?? {}),
      requestId: map['requestId'],
      donationId: map['donationId'],
      urgency: map['urgency'] != null
          ? _getUrgencyFromString(map['urgency'])
          : null,
      category: map['category'] != null
          ? _getCategoryFromString(map['category'])
          : null,
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] is DateTime
                ? map['createdAt'] as DateTime
                : DateTime.now())
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.value,
      'title': title,
      'description': description,
      'distanceKm': distanceKm,
      'location': location.toMap(),
      'requestId': requestId,
      'donationId': donationId,
      'urgency': urgency?.name,
      'category': category?.name,
      'createdAt': createdAt,
    };
  }

  static SuggestionType _getSuggestionTypeFromString(String value) {
    switch (value.toLowerCase()) {
      case 'nearbyRequest':
        return SuggestionType.nearbyRequest;
      case 'nearbyDonor':
        return SuggestionType.nearbyDonor;
      case 'urgentRequest':
        return SuggestionType.urgentRequest;
      default:
        return SuggestionType.nearbyRequest;
    }
  }

  static RequestUrgency _getUrgencyFromString(String value) {
    switch (value.toLowerCase()) {
      case 'low':
        return RequestUrgency.low;
      case 'medium':
        return RequestUrgency.medium;
      case 'high':
        return RequestUrgency.high;
      case 'critical':
        return RequestUrgency.critical;
      default:
        return RequestUrgency.medium;
    }
  }

  static RequestCategory _getCategoryFromString(String value) {
    switch (value.toLowerCase()) {
      case 'books':
        return RequestCategory.books;
      case 'uniforms':
        return RequestCategory.uniforms;
      case 'ict':
        return RequestCategory.ict;
      case 'sports':
        return RequestCategory.sports;
      case 'furniture':
        return RequestCategory.furniture;
      case 'specialNeeds':
        return RequestCategory.specialNeeds;
      default:
        return RequestCategory.other;
    }
  }
}

/// Types of location-based suggestions
enum SuggestionType { nearbyRequest, nearbyDonor, urgentRequest }

extension SuggestionTypeExtension on SuggestionType {
  String get value {
    switch (this) {
      case SuggestionType.nearbyRequest:
        return 'nearbyRequest';
      case SuggestionType.nearbyDonor:
        return 'nearbyDonor';
      case SuggestionType.urgentRequest:
        return 'urgentRequest';
    }
  }

  String get displayName {
    switch (this) {
      case SuggestionType.nearbyRequest:
        return 'Nearby Request';
      case SuggestionType.nearbyDonor:
        return 'Nearby Donor';
      case SuggestionType.urgentRequest:
        return 'Urgent Request';
    }
  }
}
