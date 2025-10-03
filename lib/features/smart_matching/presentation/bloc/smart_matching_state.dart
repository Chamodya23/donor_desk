import '../../../../core/models/smart_match_model.dart';

abstract class SmartMatchingState {}

class SmartMatchingInitial extends SmartMatchingState {}

class SmartMatchingLoading extends SmartMatchingState {}

class SmartMatchingLoaded extends SmartMatchingState {
  final List<SmartMatchModel> matches;

  SmartMatchingLoaded({required this.matches});
}

class SmartMatchingError extends SmartMatchingState {
  final String message;

  SmartMatchingError({required this.message});
}

class MatchAccepted extends SmartMatchingState {
  final SmartMatchModel match;

  MatchAccepted({required this.match});
}

class MatchRejected extends SmartMatchingState {
  final SmartMatchModel match;

  MatchRejected({required this.match});
}

class MatchDeleted extends SmartMatchingState {
  final String matchId;

  MatchDeleted({required this.matchId});
}

class MatchMarkedAsViewed extends SmartMatchingState {
  final SmartMatchModel match;

  MatchMarkedAsViewed({required this.match});
}

class MatchesGenerated extends SmartMatchingState {
  final List<SmartMatchModel> matches;
  final String targetId;
  final bool isForRequest;

  MatchesGenerated({
    required this.matches,
    required this.targetId,
    required this.isForRequest,
  });
}

class MatchStatisticsLoaded extends SmartMatchingState {
  final Map<String, int> statistics;

  MatchStatisticsLoaded({required this.statistics});
}
