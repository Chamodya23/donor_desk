abstract class SmartMatchingEvent {}

// Generate matches for a request
class GenerateMatchesForRequest extends SmartMatchingEvent {
  final String requestId;

  GenerateMatchesForRequest({required this.requestId});
}

// Generate matches for a donation
class GenerateMatchesForDonation extends SmartMatchingEvent {
  final String donationId;

  GenerateMatchesForDonation({required this.donationId});
}

// Load matches for recipient
class LoadMatchesForRecipient extends SmartMatchingEvent {
  final String recipientId;

  LoadMatchesForRecipient({required this.recipientId});
}

// Load matches for donor
class LoadMatchesForDonor extends SmartMatchingEvent {
  final String donorId;

  LoadMatchesForDonor({required this.donorId});
}

// Load location-based matches for donor
class LoadLocationBasedMatchesForDonor extends SmartMatchingEvent {
  final String donorId;
  final double? maxDistanceKm;

  LoadLocationBasedMatchesForDonor({required this.donorId, this.maxDistanceKm});
}

// Load pending matches for recipient
class LoadPendingMatchesForRecipient extends SmartMatchingEvent {
  final String recipientId;

  LoadPendingMatchesForRecipient({required this.recipientId});
}

// Load pending matches for donor
class LoadPendingMatchesForDonor extends SmartMatchingEvent {
  final String donorId;

  LoadPendingMatchesForDonor({required this.donorId});
}

// Accept a match
class AcceptMatch extends SmartMatchingEvent {
  final String matchId;
  final String? notes;

  AcceptMatch({required this.matchId, this.notes});
}

// Reject a match
class RejectMatch extends SmartMatchingEvent {
  final String matchId;
  final String? reason;

  RejectMatch({required this.matchId, this.reason});
}

// Mark match as viewed
class MarkMatchAsViewed extends SmartMatchingEvent {
  final String matchId;

  MarkMatchAsViewed({required this.matchId});
}

// Delete a match
class DeleteMatch extends SmartMatchingEvent {
  final String matchId;

  DeleteMatch({required this.matchId});
}

// Refresh matches
class RefreshMatches extends SmartMatchingEvent {
  final String userId;
  final bool isRecipient;

  RefreshMatches({required this.userId, required this.isRecipient});
}

// Load match statistics
class LoadMatchStatistics extends SmartMatchingEvent {
  final String userId;
  final bool isRecipient;

  LoadMatchStatistics({required this.userId, required this.isRecipient});
}

// Clear matches
class ClearMatches extends SmartMatchingEvent {}
