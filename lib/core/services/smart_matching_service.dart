import 'dart:math';
import '../models/request_model.dart';
import '../models/donation_model.dart';
import '../models/smart_match_model.dart';
import '../models/location_model.dart';
import '../services/location_matching_service.dart';
import '../../shared/enums/donation_status.dart';

class SmartMatchingService {
  /// Generate smart matches for a specific request
  static List<SmartMatchModel> generateMatchesForRequest(
    RequestModel request,
    List<DonationModel> availableDonations,
  ) {
    List<SmartMatchModel> matches = [];

    for (DonationModel donation in availableDonations) {
      // Skip if donation is not available
      if (donation.status != DonationStatus.pending) continue;

      // Skip if donor is the same as recipient (can't donate to own request)
      if (donation.donorId == request.userId) continue;

      final matchScore = _calculateMatchScore(request, donation);
      final matchReasons = _getMatchReasons(request, donation);
      final matchType = _determineMatchType(matchReasons);

      // Only create matches with score >= 50 (fair or better)
      if (matchScore.value >= 50) {
        matches.add(
          SmartMatchModel(
            id: _generateMatchId(),
            requestId: request.id,
            donationId: donation.id,
            recipientId: request.userId,
            donorId: donation.donorId,
            matchType: matchType,
            matchScore: matchScore,
            matchReasons: matchReasons,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    // Sort by match score (highest first)
    matches.sort((a, b) => b.matchScore.value.compareTo(a.matchScore.value));

    return matches;
  }

  /// Generate location-based smart matches for a donor
  static List<SmartMatchModel> generateLocationBasedMatchesForDonor(
    String donorId,
    List<RequestModel> availableRequests,
    List<LocationModel> donorLocations,
    List<LocationModel> recipientLocations, {
    double? maxDistanceKm,
  }) {
    List<SmartMatchModel> matches = [];
    final double searchRadius =
        maxDistanceKm ?? LocationMatchingService.defaultSearchRadius;

    // Get donor's default location
    final donorLocation = _getDefaultLocation(donorLocations);
    if (donorLocation == null) return matches;

    for (RequestModel request in availableRequests) {
      // Skip if request is not approved
      if (request.status != RequestStatus.approved) continue;

      // Skip if donor is the same as recipient
      if (donorId == request.userId) continue;

      // Try to find recipient's LocationModel first
      LocationModel? recipientLocation = recipientLocations
          .where((loc) => loc.userId == request.userId)
          .firstOrNull;

      // If no LocationModel found, try to create one from request location text
      if (recipientLocation == null && request.location.isNotEmpty) {
        recipientLocation = _createLocationFromText(
          request.location,
          request.userId,
        );
      }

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

      // Calculate enhanced match score (combine with category matching)
      final double enhancedScore = _calculateEnhancedLocationScore(
        request,
        locationScore,
        distance,
      );

      // Only include matches with score >= 40 (fair or better)
      if (enhancedScore >= 40) {
        final matchReasons = _getLocationMatchReasons(
          request,
          distance,
          locationScore,
        );

        matches.add(
          SmartMatchModel(
            id: _generateMatchId(),
            requestId: request.id,
            donationId: '', // Will be filled when donor creates donation
            recipientId: request.userId,
            donorId: donorId,
            matchType: MatchType.locationBased,
            matchScore: _getScoreFromValue(enhancedScore),
            matchReasons: _convertReasonsToMap(matchReasons),
            createdAt: DateTime.now(),
            distanceKm: distance,
            recipientLocation: recipientLocation,
            donorLocation: donorLocation,
          ),
        );
      }
    }

    // Sort by match score (highest first), then by distance (closest first)
    matches.sort((a, b) {
      final scoreComparison = b.matchScore.value.compareTo(a.matchScore.value);
      if (scoreComparison != 0) return scoreComparison;
      return (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0);
    });

    return matches;
  }

  /// Generate smart matches for a specific donation
  static List<SmartMatchModel> generateMatchesForDonation(
    DonationModel donation,
    List<RequestModel> availableRequests,
  ) {
    List<SmartMatchModel> matches = [];

    for (RequestModel request in availableRequests) {
      // Skip if request is not approved
      if (request.status != RequestStatus.approved) continue;

      // Skip if donor is the same as recipient
      if (donation.donorId == request.userId) continue;

      final matchScore = _calculateMatchScore(request, donation);
      final matchReasons = _getMatchReasons(request, donation);
      final matchType = _determineMatchType(matchReasons);

      // Only create matches with score >= 50 (fair or better)
      if (matchScore.value >= 50) {
        matches.add(
          SmartMatchModel(
            id: _generateMatchId(),
            requestId: request.id,
            donationId: donation.id,
            recipientId: request.userId,
            donorId: donation.donorId,
            matchType: matchType,
            matchScore: matchScore,
            matchReasons: matchReasons,
            createdAt: DateTime.now(),
          ),
        );
      }
    }

    // Sort by match score (highest first)
    matches.sort((a, b) => b.matchScore.value.compareTo(a.matchScore.value));

    return matches;
  }

  /// Calculate match score between request and donation
  static MatchScore _calculateMatchScore(
    RequestModel request,
    DonationModel donation,
  ) {
    double totalScore = 0.0;

    // Quantity matching (40% weight) - most important for donations
    final quantityScore = _calculateQuantityScore(
      request.quantity,
      donation.quantity,
    );
    totalScore += quantityScore * 0.4;

    // Item name matching (30% weight) - match item name with request description
    final itemScore = _calculateItemScore(
      request.description,
      donation.itemName,
    );
    totalScore += itemScore * 0.3;

    // Donation type matching (20% weight) - items vs money
    final typeScore = _calculateTypeScore(
      request.acceptMonetaryDonations,
      donation.donationType,
    );
    totalScore += typeScore * 0.2;

    // Location matching (10% weight) - simplified
    final locationScore = _calculateLocationScore(
      request.location,
      donation.recipientName, // Use recipient name as location proxy
    );
    totalScore += locationScore * 0.1;

    // Convert to percentage and return appropriate MatchScore
    final finalScore = (totalScore * 100).round();

    if (finalScore >= 95) return MatchScore.perfect;
    if (finalScore >= 85) return MatchScore.excellent;
    if (finalScore >= 75) return MatchScore.veryGood;
    if (finalScore >= 65) return MatchScore.good;
    if (finalScore >= 55) return MatchScore.fair;
    return MatchScore.poor;
  }

  /// Calculate item name match score
  static double _calculateItemScore(
    String requestDescription,
    String donationItemName,
  ) {
    if (requestDescription.isEmpty || donationItemName.isEmpty) return 0.0;

    final requestWords = _extractKeywords(requestDescription);
    final donationWords = _extractKeywords(donationItemName);

    if (requestWords.isEmpty || donationWords.isEmpty) return 0.0;

    int matches = 0;
    for (String word in requestWords) {
      if (donationWords.contains(word)) {
        matches++;
      }
    }

    return matches / max(requestWords.length, donationWords.length);
  }

  /// Calculate donation type match score
  static double _calculateTypeScore(
    bool acceptMonetaryDonations,
    DonationType donationType,
  ) {
    // If request accepts monetary donations and donation is money
    if (acceptMonetaryDonations && donationType == DonationType.money) {
      return 1.0;
    }

    // If donation is items (always acceptable)
    if (donationType == DonationType.items) {
      return 1.0;
    }

    // If request doesn't accept money but donation is money
    if (!acceptMonetaryDonations && donationType == DonationType.money) {
      return 0.0;
    }

    return 0.5; // Default
  }

  /// Calculate location match score
  static double _calculateLocationScore(
    String requestLocation,
    String donationLocation,
  ) {
    // Exact match
    if (requestLocation.toLowerCase() == donationLocation.toLowerCase()) {
      return 1.0;
    }

    // Same district (simplified check)
    final requestDistrict = _extractDistrict(requestLocation);
    final donationDistrict = _extractDistrict(donationLocation);

    if (requestDistrict.isNotEmpty &&
        requestDistrict.toLowerCase() == donationDistrict.toLowerCase()) {
      return 0.8;
    }

    // Same province (simplified check)
    final requestProvince = _extractProvince(requestLocation);
    final donationProvince = _extractProvince(donationLocation);

    if (requestProvince.isNotEmpty &&
        requestProvince.toLowerCase() == donationProvince.toLowerCase()) {
      return 0.6;
    }

    // Different locations
    return 0.2;
  }

  /// Calculate quantity match score
  static double _calculateQuantityScore(
    int requestQuantity,
    int donationQuantity,
  ) {
    // Exact match
    if (requestQuantity == donationQuantity) return 1.0;

    // Donation has more than requested
    if (donationQuantity > requestQuantity) {
      final ratio = requestQuantity / donationQuantity;
      if (ratio >= 0.8) return 0.9; // Close match
      if (ratio >= 0.5) return 0.7; // Reasonable match
      return 0.5; // Partial match
    }

    // Donation has less than requested
    final ratio = donationQuantity / requestQuantity;
    if (ratio >= 0.8) return 0.8; // Close match
    if (ratio >= 0.5) return 0.6; // Reasonable match
    return 0.3; // Partial match
  }

  /// Get match reasons for debugging and display
  static Map<String, dynamic> _getMatchReasons(
    RequestModel request,
    DonationModel donation,
  ) {
    return {
      'itemMatch':
          _calculateItemScore(request.description, donation.itemName) > 0.3,
      'typeMatch':
          _calculateTypeScore(
            request.acceptMonetaryDonations,
            donation.donationType,
          ) >
          0.5,
      'locationMatch':
          _calculateLocationScore(request.location, donation.recipientName) >
          0.5,
      'quantityMatch': request.quantity == donation.quantity,
      'itemScore': _calculateItemScore(request.description, donation.itemName),
      'typeScore': _calculateTypeScore(
        request.acceptMonetaryDonations,
        donation.donationType,
      ),
      'locationScore': _calculateLocationScore(
        request.location,
        donation.recipientName,
      ),
      'quantityScore': _calculateQuantityScore(
        request.quantity,
        donation.quantity,
      ),
    };
  }

  /// Determine the primary match type
  static MatchType _determineMatchType(Map<String, dynamic> reasons) {
    int matchCount = 0;
    if (reasons['itemMatch'] == true) matchCount++;
    if (reasons['typeMatch'] == true) matchCount++;
    if (reasons['locationMatch'] == true) matchCount++;

    if (matchCount >= 3) return MatchType.combined;
    if (reasons['itemMatch'] == true) return MatchType.category;
    if (reasons['typeMatch'] == true) return MatchType.urgency;
    if (reasons['locationMatch'] == true) return MatchType.location;
    return MatchType.combined;
  }

  /// Extract district from location string
  static String _extractDistrict(String location) {
    // Simple extraction - in real implementation, use proper address parsing
    final parts = location.split(',');
    if (parts.length >= 2) {
      return parts[1].trim();
    }
    return location;
  }

  /// Extract province from location string
  static String _extractProvince(String location) {
    // Simple extraction - in real implementation, use proper address parsing
    final parts = location.split(',');
    if (parts.length >= 3) {
      return parts[2].trim();
    }
    return location;
  }

  /// Extract keywords from description
  static List<String> _extractKeywords(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r'[^\w\s]'), '')
        .split(' ')
        .where((word) => word.length > 3)
        .toSet()
        .toList();
  }

  /// Get default location from a list of locations
  static LocationModel? _getDefaultLocation(List<LocationModel> locations) {
    if (locations.isEmpty) return null;

    // Try to find default location first
    final defaultLocation = locations.where((loc) => loc.isDefault).firstOrNull;

    if (defaultLocation != null) return defaultLocation;

    // If no default, return the first location
    return locations.first;
  }

  /// Calculate location-based match score
  static double _calculateLocationMatchScore(
    double distance,
    double maxDistance,
  ) {
    if (distance <= 0) return 100.0;
    if (distance >= maxDistance) return 0.0;

    // Exponential decay for better proximity scoring
    final ratio = distance / maxDistance;
    return 100.0 * exp(-2.0 * ratio);
  }

  /// Calculate enhanced location score combining location and request factors
  static double _calculateEnhancedLocationScore(
    RequestModel request,
    double locationScore,
    double distance,
  ) {
    double totalScore = 0.0;

    // Location score (40% weight)
    totalScore += locationScore * 0.4;

    // Distance bonus (20% weight) - closer is better
    final distanceBonus = max(0.0, 100.0 - (distance * 2.0));
    totalScore += distanceBonus * 0.2;

    // Urgency bonus (20% weight)
    final urgencyBonus = _getUrgencyBonus(request.urgency);
    totalScore += urgencyBonus * 0.2;

    // Category relevance (20% weight) - based on common categories
    final categoryBonus = _getCategoryRelevanceBonus(request.category);
    totalScore += categoryBonus * 0.2;

    return min(100.0, totalScore);
  }

  /// Get urgency bonus score
  static double _getUrgencyBonus(RequestUrgency urgency) {
    switch (urgency) {
      case RequestUrgency.critical:
        return 100.0;
      case RequestUrgency.high:
        return 80.0;
      case RequestUrgency.medium:
        return 60.0;
      case RequestUrgency.low:
        return 40.0;
    }
  }

  /// Get category relevance bonus
  static double _getCategoryRelevanceBonus(RequestCategory category) {
    // All categories are equally relevant for location-based matching
    return 70.0;
  }

  /// Get location-based match reasons
  static List<String> _getLocationMatchReasons(
    RequestModel request,
    double distance,
    double locationScore,
  ) {
    final reasons = <String>[];

    // Distance-based reasons
    if (distance <= 5.0) {
      reasons.add('Very close (${distance.toStringAsFixed(1)} km away)');
    } else if (distance <= 15.0) {
      reasons.add('Nearby (${distance.toStringAsFixed(1)} km away)');
    } else if (distance <= 30.0) {
      reasons.add(
        'Within reasonable distance (${distance.toStringAsFixed(1)} km away)',
      );
    } else {
      reasons.add(
        'Within search radius (${distance.toStringAsFixed(1)} km away)',
      );
    }

    // Urgency-based reasons
    if (request.urgency == RequestUrgency.critical) {
      reasons.add('Critical urgency request');
    } else if (request.urgency == RequestUrgency.high) {
      reasons.add('High urgency request');
    }

    // Category-based reasons
    reasons.add('${_getCategoryDisplayName(request.category)} category match');

    // Location score reasons
    if (locationScore >= 90) {
      reasons.add('Excellent location match');
    } else if (locationScore >= 70) {
      reasons.add('Good location match');
    } else {
      reasons.add('Decent location match');
    }

    return reasons;
  }

  /// Get category display name
  static String _getCategoryDisplayName(RequestCategory category) {
    switch (category) {
      case RequestCategory.books:
        return 'Books';
      case RequestCategory.uniforms:
        return 'Uniforms';
      case RequestCategory.ict:
        return 'ICT';
      case RequestCategory.sports:
        return 'Sports';
      case RequestCategory.furniture:
        return 'Furniture';
      case RequestCategory.specialNeeds:
        return 'Special Needs';
      case RequestCategory.other:
        return 'Other';
    }
  }

  /// Convert score value to MatchScore enum
  static MatchScore _getScoreFromValue(double score) {
    if (score >= 100) return MatchScore.perfect;
    if (score >= 90) return MatchScore.excellent;
    if (score >= 80) return MatchScore.veryGood;
    if (score >= 70) return MatchScore.good;
    if (score >= 60) return MatchScore.fair;
    return MatchScore.poor;
  }

  /// Convert reasons list to map format
  static Map<String, dynamic> _convertReasonsToMap(List<String> reasons) {
    final Map<String, dynamic> reasonMap = {};
    for (int i = 0; i < reasons.length; i++) {
      reasonMap['reason_$i'] = reasons[i];
    }
    return reasonMap;
  }

  /// Generate smart matches with location-based suggestions for a specific request
  static List<SmartMatchModel> generateLocationBasedMatchesForRequest(
    RequestModel request,
    List<DonationModel> availableDonations,
    List<LocationModel> recipientLocations,
    List<LocationModel> donorLocations, {
    double? maxDistanceKm,
  }) {
    // Get location-based matches
    final locationMatches =
        LocationMatchingService.generateLocationMatchesForRequest(
          request,
          availableDonations,
          recipientLocations,
          donorLocations,
          maxDistanceKm: maxDistanceKm,
        );

    // Convert location matches to smart matches
    final List<SmartMatchModel> smartMatches = [];

    for (final locationMatch in locationMatches) {
      // Find the corresponding donation
      final donation = availableDonations
          .where((d) => d.id == locationMatch.donationId)
          .firstOrNull;

      if (donation == null) continue;

      // Calculate enhanced match score combining location and other factors
      final enhancedScore = _calculateEnhancedMatchScore(
        request,
        donation,
        locationMatch.distanceKm,
        locationMatch.matchScore,
      );

      // Create smart match with location information
      smartMatches.add(
        SmartMatchModel(
          id: locationMatch.id,
          requestId: request.id,
          donationId: donation.id,
          recipientId: request.userId,
          donorId: donation.donorId,
          matchType: MatchType.location,
          matchScore: _convertToMatchScore(enhancedScore),
          matchReasons: {
            ..._getMatchReasons(request, donation),
            'locationDistance': locationMatch.distanceKm,
            'locationScore': locationMatch.matchScore,
            'locationReasons': locationMatch.matchReasons,
          },
          createdAt: DateTime.now(),
        ),
      );
    }

    // Sort by enhanced match score (highest first)
    smartMatches.sort(
      (a, b) => b.matchScore.value.compareTo(a.matchScore.value),
    );

    return smartMatches;
  }

  /// Generate smart matches with location-based suggestions for a specific donation
  static List<SmartMatchModel> generateLocationBasedMatchesForDonation(
    DonationModel donation,
    List<RequestModel> availableRequests,
    List<LocationModel> donorLocations,
    List<LocationModel> recipientLocations, {
    double? maxDistanceKm,
  }) {
    // Get location-based matches
    final locationMatches =
        LocationMatchingService.generateLocationMatchesForDonation(
          donation,
          availableRequests,
          donorLocations,
          recipientLocations,
          maxDistanceKm: maxDistanceKm,
        );

    // Convert location matches to smart matches
    final List<SmartMatchModel> smartMatches = [];

    for (final locationMatch in locationMatches) {
      // Find the corresponding request
      final request = availableRequests
          .where((r) => r.id == locationMatch.requestId)
          .firstOrNull;

      if (request == null) continue;

      // Calculate enhanced match score combining location and other factors
      final enhancedScore = _calculateEnhancedMatchScore(
        request,
        donation,
        locationMatch.distanceKm,
        locationMatch.matchScore,
      );

      // Create smart match with location information
      smartMatches.add(
        SmartMatchModel(
          id: locationMatch.id,
          requestId: request.id,
          donationId: donation.id,
          recipientId: request.userId,
          donorId: donation.donorId,
          matchType: MatchType.location,
          matchScore: _convertToMatchScore(enhancedScore),
          matchReasons: {
            ..._getMatchReasons(request, donation),
            'locationDistance': locationMatch.distanceKm,
            'locationScore': locationMatch.matchScore,
            'locationReasons': locationMatch.matchReasons,
          },
          createdAt: DateTime.now(),
        ),
      );
    }

    // Sort by enhanced match score (highest first)
    smartMatches.sort(
      (a, b) => b.matchScore.value.compareTo(a.matchScore.value),
    );

    return smartMatches;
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
    return LocationMatchingService.getLocationSuggestions(
      userId,
      userLocation,
      allRequests,
      allDonations,
      allLocations,
      maxDistanceKm: maxDistanceKm,
      limit: limit,
    );
  }

  /// Find nearby requests for a user
  static List<RequestModel> findNearbyRequests(
    LocationModel userLocation,
    List<RequestModel> allRequests,
    List<LocationModel> allLocations, {
    double? maxDistanceKm,
    int? limit,
  }) {
    return LocationMatchingService.findNearbyRequests(
      userLocation,
      allRequests,
      allLocations,
      maxDistanceKm: maxDistanceKm,
      limit: limit,
    );
  }

  /// Find nearby donors for a user
  static List<String> findNearbyDonors(
    LocationModel userLocation,
    List<LocationModel> allLocations,
    List<String> donorIds, {
    double? maxDistanceKm,
    int? limit,
  }) {
    return LocationMatchingService.findNearbyDonors(
      userLocation,
      allLocations,
      donorIds,
      maxDistanceKm: maxDistanceKm,
      limit: limit,
    );
  }

  /// Calculate enhanced match score combining location and other factors
  static double _calculateEnhancedMatchScore(
    RequestModel request,
    DonationModel donation,
    double distanceKm,
    double locationScore,
  ) {
    double totalScore = 0.0;

    // Location score (35% weight) - now more important
    totalScore += locationScore * 0.35;

    // Distance bonus (15% weight) - closer is better
    final distanceScore = max(0, 1 - (distanceKm / 100));
    totalScore += distanceScore * 0.15;

    // Quantity matching (25% weight)
    final quantityScore = _calculateQuantityScore(
      request.quantity,
      donation.quantity,
    );
    totalScore += quantityScore * 0.25;

    // Item name matching (15% weight)
    final itemScore = _calculateItemScore(
      request.description,
      donation.itemName,
    );
    totalScore += itemScore * 0.15;

    // Donation type matching (10% weight)
    final typeScore = _calculateTypeScore(
      request.acceptMonetaryDonations,
      donation.donationType,
    );
    totalScore += typeScore * 0.10;

    return (totalScore * 100).clamp(0, 100);
  }

  /// Convert numeric score to MatchScore enum
  static MatchScore _convertToMatchScore(double score) {
    if (score >= 95) return MatchScore.perfect;
    if (score >= 85) return MatchScore.excellent;
    if (score >= 75) return MatchScore.veryGood;
    if (score >= 65) return MatchScore.good;
    if (score >= 55) return MatchScore.fair;
    return MatchScore.poor;
  }

  /// Generate unique match ID
  static String _generateMatchId() {
    return 'match_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';
  }

  /// Create a LocationModel from text-based location string
  static LocationModel? _createLocationFromText(
    String locationText,
    String userId,
  ) {
    if (locationText.isEmpty) return null;

    try {
      // Parse location text (format: "City, District, Province")
      final parts = locationText.split(',').map((s) => s.trim()).toList();

      if (parts.length < 2) return null;

      final city = parts[0];
      final district = parts.length > 1 ? parts[1] : '';
      final province = parts.length > 2 ? parts[2] : '';

      // Create a basic LocationModel with estimated coordinates
      // This is a simplified approach - in production, you'd want to use geocoding
      return LocationModel(
        id: '',
        userId: userId,
        latitude: _getEstimatedLatitude(city, district, province),
        longitude: _getEstimatedLongitude(city, district, province),
        address: locationText,
        city: city,
        district: district,
        province: province,
        type: LocationType.home,
        isDefault: true,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
    } catch (e) {
      print('Error creating location from text: $e');
      return null;
    }
  }

  /// Get estimated latitude for Sri Lankan locations
  static double _getEstimatedLatitude(
    String city,
    String district,
    String province,
  ) {
    // Basic mapping for Sri Lankan locations
    final locationMap = {
      'colombo': 6.9271,
      'gampaha': 7.0912,
      'kalutara': 6.5854,
      'kandy': 7.2906,
      'matale': 7.4675,
      'nuwara eliya': 6.9497,
      'galle': 6.0535,
      'matara': 5.9483,
      'hambantota': 6.1244,
      'jaffna': 9.6615,
      'kilinochchi': 9.4001,
      'mannar': 8.9776,
      'vavuniya': 8.7519,
      'mullaitivu': 9.2670,
      'batticaloa': 7.7102,
      'ampara': 7.2975,
      'trincomalee': 8.5874,
      'kurunegala': 7.4863,
      'puttalam': 8.0370,
      'anuradhapura': 8.3114,
      'polonnaruwa': 7.9403,
      'badulla': 6.9934,
      'moneragala': 6.8728,
      'ratnapura': 6.6828,
      'kegalle': 7.2516,
    };

    final key = city.toLowerCase();
    return locationMap[key] ?? 7.8731; // Default to Sri Lanka center
  }

  /// Get estimated longitude for Sri Lankan locations
  static double _getEstimatedLongitude(
    String city,
    String district,
    String province,
  ) {
    // Basic mapping for Sri Lankan locations
    final locationMap = {
      'colombo': 79.8612,
      'gampaha': 80.0375,
      'kalutara': 79.9597,
      'kandy': 80.6337,
      'matale': 80.6234,
      'nuwara eliya': 80.7891,
      'galle': 80.2210,
      'matara': 80.5493,
      'hambantota': 81.1185,
      'jaffna': 80.0255,
      'kilinochchi': 80.3982,
      'mannar': 79.9025,
      'vavuniya': 80.4021,
      'mullaitivu': 80.8123,
      'batticaloa': 81.6924,
      'ampara': 81.6720,
      'trincomalee': 81.2151,
      'kurunegala': 80.3653,
      'puttalam': 79.8283,
      'anuradhapura': 80.4037,
      'polonnaruwa': 81.0008,
      'badulla': 81.0550,
      'moneragala': 81.3507,
      'ratnapura': 80.4014,
      'kegalle': 80.3464,
    };

    final key = city.toLowerCase();
    return locationMap[key] ?? 80.7718; // Default to Sri Lanka center
  }
}
