import '../../../../core/models/donation_model.dart';
import '../../../../core/models/request_model.dart';

abstract class DonationCompletionState {}

class DonationCompletionInitial extends DonationCompletionState {}

class DonationCompletionLoading extends DonationCompletionState {}

class DonationCompletionSuccess extends DonationCompletionState {
  final String message;

  DonationCompletionSuccess({required this.message});
}

class DonationCompletionError extends DonationCompletionState {
  final String message;

  DonationCompletionError({required this.message});
}

class DonorStatsLoaded extends DonationCompletionState {
  final Map<String, int> stats;

  DonorStatsLoaded({required this.stats});
}

class RecipientStatsLoaded extends DonationCompletionState {
  final Map<String, int> stats;

  RecipientStatsLoaded({required this.stats});
}

class CompletedDonationsLoaded extends DonationCompletionState {
  final List<DonationModel> completedDonations;

  CompletedDonationsLoaded({required this.completedDonations});
}

class RequestProgressLoaded extends DonationCompletionState {
  final Map<String, dynamic> progress;

  RequestProgressLoaded({required this.progress});
}

class AllRequestsWithProgressLoaded extends DonationCompletionState {
  final List<Map<String, dynamic>> requestsWithProgress;

  AllRequestsWithProgressLoaded({required this.requestsWithProgress});
}

class CompletionDataRefreshed extends DonationCompletionState {
  final Map<String, dynamic> data;

  CompletionDataRefreshed({required this.data});
}

// Real-time update states
class RealTimeUpdatesStarted extends DonationCompletionState {}

class RealTimeUpdatesStopped extends DonationCompletionState {}

class RequestProgressUpdated extends DonationCompletionState {
  final Map<String, dynamic> progress;

  RequestProgressUpdated({required this.progress});
}

class UserRequestsUpdated extends DonationCompletionState {
  final List<RequestModel> requests;

  UserRequestsUpdated({required this.requests});
}

class UserDonationsUpdated extends DonationCompletionState {
  final List<DonationModel> donations;

  UserDonationsUpdated({required this.donations});
}

class CompletedDonationsUpdated extends DonationCompletionState {
  final List<DonationModel> completedDonations;

  CompletedDonationsUpdated({required this.completedDonations});
}

class RequestStatusUpdated extends DonationCompletionState {
  final String requestId;
  final String newStatus;
  final int receivedQuantity;
  final bool isFullyFulfilled;

  RequestStatusUpdated({
    required this.requestId,
    required this.newStatus,
    required this.receivedQuantity,
    required this.isFullyFulfilled,
  });
}
