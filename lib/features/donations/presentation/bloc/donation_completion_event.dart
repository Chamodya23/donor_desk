abstract class DonationCompletionEvent {}

class CompleteDonation extends DonationCompletionEvent {
  final String donationId;
  final String? completionNotes;
  final String? trackingNumber;
  final List<String>? deliveryPhotos;

  CompleteDonation({
    required this.donationId,
    this.completionNotes,
    this.trackingNumber,
    this.deliveryPhotos,
  });
}

class LoadDonorCompletionStats extends DonationCompletionEvent {
  final String donorId;

  LoadDonorCompletionStats({required this.donorId});
}

class LoadRecipientCompletionStats extends DonationCompletionEvent {
  final String recipientId;

  LoadRecipientCompletionStats({required this.recipientId});
}

class LoadCompletedDonationsForRecipient extends DonationCompletionEvent {
  final String recipientId;

  LoadCompletedDonationsForRecipient({required this.recipientId});
}

class LoadRequestProgress extends DonationCompletionEvent {
  final String requestId;

  LoadRequestProgress({required this.requestId});
}

class LoadAllRequestsWithProgress extends DonationCompletionEvent {
  final String userId;

  LoadAllRequestsWithProgress({required this.userId});
}

class RefreshCompletionData extends DonationCompletionEvent {
  final String userId;
  final bool isDonor;

  RefreshCompletionData({required this.userId, required this.isDonor});
}

// Real-time update events
class StartRealTimeUpdates extends DonationCompletionEvent {
  final String userId;
  final bool isDonor;

  StartRealTimeUpdates({required this.userId, required this.isDonor});
}

class StopRealTimeUpdates extends DonationCompletionEvent {}

class WatchRequestProgress extends DonationCompletionEvent {
  final String requestId;

  WatchRequestProgress({required this.requestId});
}

class WatchUserRequests extends DonationCompletionEvent {
  final String userId;

  WatchUserRequests({required this.userId});
}

class WatchUserDonations extends DonationCompletionEvent {
  final String userId;

  WatchUserDonations({required this.userId});
}

class WatchCompletedDonations extends DonationCompletionEvent {
  final String recipientId;

  WatchCompletedDonations({required this.recipientId});
}

class CheckAndUpdateRequestStatus extends DonationCompletionEvent {
  final String requestId;

  CheckAndUpdateRequestStatus({required this.requestId});
}
