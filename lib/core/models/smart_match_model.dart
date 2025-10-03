import 'package:cloud_firestore/cloud_firestore.dart';
import 'request_model.dart';
import 'donation_model.dart';
import 'location_model.dart';

enum MatchType { category, urgency, location, combined, locationBased }

enum SmartMatchType { category, urgency, location, combined, locationBased }

enum MatchScore {
  perfect(100),
  excellent(90),
  veryGood(80),
  good(70),
  fair(60),
  poor(50);

  const MatchScore(this.value);
  final int value;
}

class SmartMatchModel {
  final String id;
  final String requestId;
  final String donationId;
  final String recipientId;
  final String donorId;
  final MatchType matchType;
  final MatchScore matchScore;
  final Map<String, dynamic> matchReasons;
  final DateTime createdAt;
  final DateTime? viewedAt;
  final bool isAccepted;
  final bool isRejected;
  final String? notes;
  final double? distanceKm;
  final LocationModel? recipientLocation;
  final LocationModel? donorLocation;

  const SmartMatchModel({
    required this.id,
    required this.requestId,
    required this.donationId,
    required this.recipientId,
    required this.donorId,
    required this.matchType,
    required this.matchScore,
    required this.matchReasons,
    required this.createdAt,
    this.viewedAt,
    this.isAccepted = false,
    this.isRejected = false,
    this.notes,
    this.distanceKm,
    this.recipientLocation,
    this.donorLocation,
  });

  factory SmartMatchModel.fromMap(Map<String, dynamic> map) {
    return SmartMatchModel(
      id: map['id'] ?? '',
      requestId: map['requestId'] ?? '',
      donationId: map['donationId'] ?? '',
      recipientId: map['recipientId'] ?? '',
      donorId: map['donorId'] ?? '',
      matchType: MatchType.values.firstWhere(
        (e) => e.name == map['matchType'],
        orElse: () => MatchType.combined,
      ),
      matchScore: MatchScore.values.firstWhere(
        (e) => e.value == map['matchScore'],
        orElse: () => MatchScore.fair,
      ),
      matchReasons: Map<String, dynamic>.from(map['matchReasons'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      viewedAt: map['viewedAt'] != null
          ? (map['viewedAt'] as Timestamp).toDate()
          : null,
      isAccepted: map['isAccepted'] ?? false,
      isRejected: map['isRejected'] ?? false,
      notes: map['notes'],
      distanceKm: map['distanceKm']?.toDouble(),
      recipientLocation: map['recipientLocation'] != null
          ? LocationModel.fromMap(
              Map<String, dynamic>.from(map['recipientLocation']),
            )
          : null,
      donorLocation: map['donorLocation'] != null
          ? LocationModel.fromMap(
              Map<String, dynamic>.from(map['donorLocation']),
            )
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'requestId': requestId,
      'donationId': donationId,
      'recipientId': recipientId,
      'donorId': donorId,
      'matchType': matchType.name,
      'matchScore': matchScore.value,
      'matchReasons': matchReasons,
      'createdAt': Timestamp.fromDate(createdAt),
      'viewedAt': viewedAt != null ? Timestamp.fromDate(viewedAt!) : null,
      'isAccepted': isAccepted,
      'isRejected': isRejected,
      'notes': notes,
      'distanceKm': distanceKm,
      'recipientLocation': recipientLocation?.toMap(),
      'donorLocation': donorLocation?.toMap(),
    };
  }

  SmartMatchModel copyWith({
    String? id,
    String? requestId,
    String? donationId,
    String? recipientId,
    String? donorId,
    MatchType? matchType,
    MatchScore? matchScore,
    Map<String, dynamic>? matchReasons,
    DateTime? createdAt,
    DateTime? viewedAt,
    bool? isAccepted,
    bool? isRejected,
    String? notes,
    double? distanceKm,
    LocationModel? recipientLocation,
    LocationModel? donorLocation,
  }) {
    return SmartMatchModel(
      id: id ?? this.id,
      requestId: requestId ?? this.requestId,
      donationId: donationId ?? this.donationId,
      recipientId: recipientId ?? this.recipientId,
      donorId: donorId ?? this.donorId,
      matchType: matchType ?? this.matchType,
      matchScore: matchScore ?? this.matchScore,
      matchReasons: matchReasons ?? this.matchReasons,
      createdAt: createdAt ?? this.createdAt,
      viewedAt: viewedAt ?? this.viewedAt,
      isAccepted: isAccepted ?? this.isAccepted,
      isRejected: isRejected ?? this.isRejected,
      notes: notes ?? this.notes,
      distanceKm: distanceKm ?? this.distanceKm,
      recipientLocation: recipientLocation ?? this.recipientLocation,
      donorLocation: donorLocation ?? this.donorLocation,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SmartMatchModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SmartMatchModel(id: $id, requestId: $requestId, donationId: $donationId, matchScore: ${matchScore.value})';
  }
}

class MatchSuggestionModel {
  final SmartMatchModel match;
  final RequestModel request;
  final DonationModel donation;
  final double compatibilityScore;
  final List<String> matchingFactors;

  const MatchSuggestionModel({
    required this.match,
    required this.request,
    required this.donation,
    required this.compatibilityScore,
    required this.matchingFactors,
  });

  factory MatchSuggestionModel.fromMatch(
    SmartMatchModel match,
    RequestModel request,
    DonationModel donation,
  ) {
    return MatchSuggestionModel(
      match: match,
      request: request,
      donation: donation,
      compatibilityScore: match.matchScore.value / 100.0,
      matchingFactors: _extractMatchingFactors(match.matchReasons),
    );
  }

  static List<String> _extractMatchingFactors(Map<String, dynamic> reasons) {
    List<String> factors = [];

    if (reasons['categoryMatch'] == true) {
      factors.add('Category Match');
    }
    if (reasons['urgencyMatch'] == true) {
      factors.add('Urgency Match');
    }
    if (reasons['locationMatch'] == true) {
      factors.add('Location Match');
    }
    if (reasons['quantityMatch'] == true) {
      factors.add('Quantity Match');
    }
    if (reasons['descriptionMatch'] == true) {
      factors.add('Description Match');
    }

    return factors;
  }
}
