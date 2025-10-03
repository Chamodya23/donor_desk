import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/donation_completion_service.dart';
import '../../../../core/services/request_status_service.dart';
import '../../../../core/services/real_time_update_service.dart';
import 'donation_completion_event.dart';
import 'donation_completion_state.dart';

class DonationCompletionBloc
    extends Bloc<DonationCompletionEvent, DonationCompletionState> {
  final DonationCompletionService _completionService;
  final RequestStatusService _requestStatusService;
  final RealTimeUpdateService _realTimeService;

  // Stream subscriptions for real-time updates
  StreamSubscription? _userRequestsSubscription;
  StreamSubscription? _userDonationsSubscription;
  StreamSubscription? _completedDonationsSubscription;
  StreamSubscription? _requestProgressSubscription;

  DonationCompletionBloc({
    required DonationCompletionService completionService,
    required RequestStatusService requestStatusService,
    required RealTimeUpdateService realTimeService,
  }) : _completionService = completionService,
       _requestStatusService = requestStatusService,
       _realTimeService = realTimeService,
       super(DonationCompletionInitial()) {
    on<CompleteDonation>(_onCompleteDonation);
    on<LoadDonorCompletionStats>(_onLoadDonorCompletionStats);
    on<LoadRecipientCompletionStats>(_onLoadRecipientCompletionStats);
    on<LoadCompletedDonationsForRecipient>(
      _onLoadCompletedDonationsForRecipient,
    );
    on<LoadRequestProgress>(_onLoadRequestProgress);
    on<LoadAllRequestsWithProgress>(_onLoadAllRequestsWithProgress);
    on<RefreshCompletionData>(_onRefreshCompletionData);

    // Real-time update event handlers
    on<StartRealTimeUpdates>(_onStartRealTimeUpdates);
    on<StopRealTimeUpdates>(_onStopRealTimeUpdates);
    on<WatchRequestProgress>(_onWatchRequestProgress);
    on<CheckAndUpdateRequestStatus>(_onCheckAndUpdateRequestStatus);
  }

  Future<void> _onCompleteDonation(
    CompleteDonation event,
    Emitter<DonationCompletionState> emit,
  ) async {
    emit(DonationCompletionLoading());

    try {
      // Get the donation to find the request ID
      final donation = await _completionService.getDonationById(
        event.donationId,
      );
      if (donation == null) {
        emit(DonationCompletionError(message: 'Donation not found'));
        return;
      }

      await _completionService.completeDonation(
        donationId: event.donationId,
        completionNotes: event.completionNotes,
        trackingNumber: event.trackingNumber,
        deliveryPhotos: event.deliveryPhotos,
      );

      // Trigger real-time status update after completion
      add(CheckAndUpdateRequestStatus(requestId: donation.requestId));

      emit(
        DonationCompletionSuccess(message: 'Donation completed successfully!'),
      );
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to complete donation: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadDonorCompletionStats(
    LoadDonorCompletionStats event,
    Emitter<DonationCompletionState> emit,
  ) async {
    emit(DonationCompletionLoading());

    try {
      final stats = await _completionService.getDonorCompletionStats(
        event.donorId,
      );
      emit(DonorStatsLoaded(stats: stats));
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to load donor stats: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadRecipientCompletionStats(
    LoadRecipientCompletionStats event,
    Emitter<DonationCompletionState> emit,
  ) async {
    emit(DonationCompletionLoading());

    try {
      final stats = await _completionService.getRecipientCompletionStats(
        event.recipientId,
      );
      emit(RecipientStatsLoaded(stats: stats));
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to load recipient stats: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadCompletedDonationsForRecipient(
    LoadCompletedDonationsForRecipient event,
    Emitter<DonationCompletionState> emit,
  ) async {
    emit(DonationCompletionLoading());

    try {
      final completedDonations = await _completionService
          .getCompletedDonationsForRecipient(event.recipientId);
      emit(CompletedDonationsLoaded(completedDonations: completedDonations));
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to load completed donations: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadRequestProgress(
    LoadRequestProgress event,
    Emitter<DonationCompletionState> emit,
  ) async {
    emit(DonationCompletionLoading());

    try {
      final progress = await _requestStatusService.getRequestProgress(
        event.requestId,
      );
      emit(RequestProgressLoaded(progress: progress));
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to load request progress: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onLoadAllRequestsWithProgress(
    LoadAllRequestsWithProgress event,
    Emitter<DonationCompletionState> emit,
  ) async {
    emit(DonationCompletionLoading());

    try {
      final requestsWithProgress = await _requestStatusService
          .getAllRequestsWithProgress(event.userId);
      emit(
        AllRequestsWithProgressLoaded(
          requestsWithProgress: requestsWithProgress,
        ),
      );
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to load requests with progress: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onRefreshCompletionData(
    RefreshCompletionData event,
    Emitter<DonationCompletionState> emit,
  ) async {
    emit(DonationCompletionLoading());

    try {
      Map<String, dynamic> data = {};

      if (event.isDonor) {
        final stats = await _completionService.getDonorCompletionStats(
          event.userId,
        );
        data['stats'] = stats;
      } else {
        final stats = await _completionService.getRecipientCompletionStats(
          event.userId,
        );
        final completedDonations = await _completionService
            .getCompletedDonationsForRecipient(event.userId);
        data['stats'] = stats;
        data['completedDonations'] = completedDonations;
      }

      emit(CompletionDataRefreshed(data: data));
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to refresh completion data: ${e.toString()}',
        ),
      );
    }
  }

  // Real-time update event handlers
  Future<void> _onStartRealTimeUpdates(
    StartRealTimeUpdates event,
    Emitter<DonationCompletionState> emit,
  ) async {
    try {
      // Cancel existing subscriptions first
      await _onStopRealTimeUpdates(StopRealTimeUpdates(), emit);

      if (event.isDonor) {
        // Start watching user donations
        _userDonationsSubscription = _realTimeService
            .watchUserDonations(event.userId)
            .listen(
              (donations) {
                emit(UserDonationsUpdated(donations: donations));
              },
              onError: (error) {
                emit(
                  DonationCompletionError(
                    message: 'Error in user donations stream: $error',
                  ),
                );
              },
            );
      } else {
        // Start watching user requests and completed donations
        _userRequestsSubscription = _realTimeService
            .watchUserRequests(event.userId)
            .listen(
              (requests) {
                emit(UserRequestsUpdated(requests: requests));

                // Check each request for status updates
                for (final request in requests) {
                  add(CheckAndUpdateRequestStatus(requestId: request.id));
                }
              },
              onError: (error) {
                emit(
                  DonationCompletionError(
                    message: 'Error in user requests stream: $error',
                  ),
                );
              },
            );

        _completedDonationsSubscription = _realTimeService
            .watchCompletedDonationsForRecipient(event.userId)
            .listen(
              (completedDonations) {
                emit(
                  CompletedDonationsUpdated(
                    completedDonations: completedDonations,
                  ),
                );
              },
              onError: (error) {
                emit(
                  DonationCompletionError(
                    message: 'Error in completed donations stream: $error',
                  ),
                );
              },
            );
      }

      emit(RealTimeUpdatesStarted());
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to start real-time updates: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onStopRealTimeUpdates(
    StopRealTimeUpdates event,
    Emitter<DonationCompletionState> emit,
  ) async {
    try {
      await _userRequestsSubscription?.cancel();
      await _userDonationsSubscription?.cancel();
      await _completedDonationsSubscription?.cancel();
      await _requestProgressSubscription?.cancel();

      _userRequestsSubscription = null;
      _userDonationsSubscription = null;
      _completedDonationsSubscription = null;
      _requestProgressSubscription = null;

      emit(RealTimeUpdatesStopped());
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to stop real-time updates: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onWatchRequestProgress(
    WatchRequestProgress event,
    Emitter<DonationCompletionState> emit,
  ) async {
    try {
      _requestProgressSubscription = _realTimeService
          .watchRequestProgress(event.requestId)
          .listen((progress) {
            emit(RequestProgressUpdated(progress: progress));
          });
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to watch request progress: ${e.toString()}',
        ),
      );
    }
  }

  Future<void> _onCheckAndUpdateRequestStatus(
    CheckAndUpdateRequestStatus event,
    Emitter<DonationCompletionState> emit,
  ) async {
    try {
      await _realTimeService.checkAndUpdateRequestStatus(event.requestId);

      // Get updated request to emit status update
      final request = await _requestStatusService.getRequestProgress(
        event.requestId,
      );
      emit(
        RequestStatusUpdated(
          requestId: event.requestId,
          newStatus: request['status'] as String,
          receivedQuantity: request['receivedQuantity'] as int,
          isFullyFulfilled: request['isFullyFulfilled'] as bool,
        ),
      );
    } catch (e) {
      emit(
        DonationCompletionError(
          message: 'Failed to check and update request status: ${e.toString()}',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _userRequestsSubscription?.cancel();
    await _userDonationsSubscription?.cancel();
    await _completedDonationsSubscription?.cancel();
    await _requestProgressSubscription?.cancel();

    // Dispose the real-time service
    _realTimeService.dispose();

    return super.close();
  }
}
