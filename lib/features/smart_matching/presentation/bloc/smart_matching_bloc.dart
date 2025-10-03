import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/repositories/smart_matching_repository.dart';
import '../../../../core/repositories/request_repository.dart';
import '../../../../core/repositories/donation_repository.dart';
import '../../../../core/repositories/location_repository.dart';
import '../../../../core/services/smart_matching_service.dart';
import '../../../../core/models/smart_match_model.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/models/location_model.dart';
import 'smart_matching_event.dart';
import 'smart_matching_state.dart';

class SmartMatchingBloc extends Bloc<SmartMatchingEvent, SmartMatchingState> {
  final SmartMatchingRepository _smartMatchingRepository;
  final RequestRepository _requestRepository;
  final DonationRepository _donationRepository;
  final LocationRepository _locationRepository;

  SmartMatchingBloc({
    required SmartMatchingRepository smartMatchingRepository,
    required RequestRepository requestRepository,
    required DonationRepository donationRepository,
    required LocationRepository locationRepository,
  }) : _smartMatchingRepository = smartMatchingRepository,
       _requestRepository = requestRepository,
       _donationRepository = donationRepository,
       _locationRepository = locationRepository,
       super(SmartMatchingInitial()) {
    on<GenerateMatchesForRequest>(_onGenerateMatchesForRequest);
    on<GenerateMatchesForDonation>(_onGenerateMatchesForDonation);
    on<LoadMatchesForRecipient>(_onLoadMatchesForRecipient);
    on<LoadMatchesForDonor>(_onLoadMatchesForDonor);
    on<LoadLocationBasedMatchesForDonor>(_onLoadLocationBasedMatchesForDonor);
    on<LoadPendingMatchesForRecipient>(_onLoadPendingMatchesForRecipient);
    on<LoadPendingMatchesForDonor>(_onLoadPendingMatchesForDonor);
    on<AcceptMatch>(_onAcceptMatch);
    on<RejectMatch>(_onRejectMatch);
    on<MarkMatchAsViewed>(_onMarkMatchAsViewed);
    on<DeleteMatch>(_onDeleteMatch);
    on<RefreshMatches>(_onRefreshMatches);
    on<LoadMatchStatistics>(_onLoadMatchStatistics);
    on<ClearMatches>(_onClearMatches);
  }

  Future<void> _onGenerateMatchesForRequest(
    GenerateMatchesForRequest event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      // Get the request
      final request = await _requestRepository.getRequestById(event.requestId);
      if (request == null) {
        emit(SmartMatchingError(message: 'Request not found'));
        return;
      }

      // Get all available donations
      final donations = await _donationRepository.getDonationsByStatus(
        'available',
      );

      // Generate matches using the smart matching service
      final matches = SmartMatchingService.generateMatchesForRequest(
        request,
        donations,
      );

      // Save matches to database
      if (matches.isNotEmpty) {
        await _smartMatchingRepository.createMatches(matches);
      }

      emit(
        MatchesGenerated(
          matches: matches,
          targetId: event.requestId,
          isForRequest: true,
        ),
      );
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onGenerateMatchesForDonation(
    GenerateMatchesForDonation event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      // Get the donation
      final donation = await _donationRepository.getDonationById(
        event.donationId,
      );
      if (donation == null) {
        emit(SmartMatchingError(message: 'Donation not found'));
        return;
      }

      // Get all requests and filter for active ones
      final allRequests = await _requestRepository.getAllRequests();
      final requests = allRequests
          .where((request) => request.status == RequestStatus.approved)
          .toList();

      // Generate matches using the smart matching service
      final matches = SmartMatchingService.generateMatchesForDonation(
        donation,
        requests,
      );

      // Save matches to database
      if (matches.isNotEmpty) {
        await _smartMatchingRepository.createMatches(matches);
      }

      emit(
        MatchesGenerated(
          matches: matches,
          targetId: event.donationId,
          isForRequest: false,
        ),
      );
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onLoadMatchesForRecipient(
    LoadMatchesForRecipient event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      final matches = await _smartMatchingRepository.getMatchesForRecipient(
        event.recipientId,
      );

      emit(SmartMatchingLoaded(matches: matches));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onLoadMatchesForDonor(
    LoadMatchesForDonor event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      final matches = await _smartMatchingRepository.getMatchesForDonor(
        event.donorId,
      );

      emit(SmartMatchingLoaded(matches: matches));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onLoadLocationBasedMatchesForDonor(
    LoadLocationBasedMatchesForDonor event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      // Get donor's locations
      final donorLocations = await _locationRepository.getUserLocations(
        event.donorId,
      );
      if (donorLocations.isEmpty) {
        emit(
          SmartMatchingError(
            message:
                'No location found for donor. Please add your location first.',
          ),
        );
        return;
      }

      // Get all approved requests
      final allRequests = await _requestRepository.getAllRequests();
      final approvedRequests = allRequests
          .where((request) => request.status == RequestStatus.approved)
          .toList();

      // Get all recipient locations
      final recipientLocations = <String, List<LocationModel>>{};
      for (final request in approvedRequests) {
        final locations = await _locationRepository.getUserLocations(
          request.userId,
        );
        recipientLocations[request.userId] = locations;
      }

      // Flatten recipient locations
      final allRecipientLocations = recipientLocations.values
          .expand((locations) => locations)
          .toList();

      // Generate location-based matches
      final matches = SmartMatchingService.generateLocationBasedMatchesForDonor(
        event.donorId,
        approvedRequests,
        donorLocations,
        allRecipientLocations,
        maxDistanceKm: event.maxDistanceKm,
      );

      // Save matches to database
      if (matches.isNotEmpty) {
        await _smartMatchingRepository.createMatches(matches);
      }

      emit(SmartMatchingLoaded(matches: matches));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onLoadPendingMatchesForRecipient(
    LoadPendingMatchesForRecipient event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      final matches = await _smartMatchingRepository
          .getPendingMatchesForRecipient(event.recipientId);

      emit(SmartMatchingLoaded(matches: matches));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onLoadPendingMatchesForDonor(
    LoadPendingMatchesForDonor event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      final matches = await _smartMatchingRepository.getPendingMatchesForDonor(
        event.donorId,
      );

      emit(SmartMatchingLoaded(matches: matches));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onAcceptMatch(
    AcceptMatch event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      // Get the match first
      final match = await _smartMatchingRepository.getMatchById(event.matchId);
      if (match == null) {
        emit(SmartMatchingError(message: 'Match not found'));
        return;
      }

      // Update match status
      await _smartMatchingRepository.updateMatchStatus(
        event.matchId,
        isAccepted: true,
        notes: event.notes,
      );

      // Update the local match object
      final updatedMatch = match.copyWith(isAccepted: true, notes: event.notes);

      emit(MatchAccepted(match: updatedMatch));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onRejectMatch(
    RejectMatch event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      // Get the match first
      final match = await _smartMatchingRepository.getMatchById(event.matchId);
      if (match == null) {
        emit(SmartMatchingError(message: 'Match not found'));
        return;
      }

      // Update match status
      await _smartMatchingRepository.updateMatchStatus(
        event.matchId,
        isRejected: true,
        notes: event.reason,
      );

      // Update the local match object
      final updatedMatch = match.copyWith(
        isRejected: true,
        notes: event.reason,
      );

      emit(MatchRejected(match: updatedMatch));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onMarkMatchAsViewed(
    MarkMatchAsViewed event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      await _smartMatchingRepository.markMatchAsViewed(event.matchId);

      // Get the updated match
      final match = await _smartMatchingRepository.getMatchById(event.matchId);
      if (match != null) {
        emit(MatchMarkedAsViewed(match: match));
      }
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onDeleteMatch(
    DeleteMatch event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      await _smartMatchingRepository.deleteMatch(event.matchId);
      emit(MatchDeleted(matchId: event.matchId));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onRefreshMatches(
    RefreshMatches event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      emit(SmartMatchingLoading());

      List<SmartMatchModel> matches;
      if (event.isRecipient) {
        matches = await _smartMatchingRepository.getMatchesForRecipient(
          event.userId,
        );
      } else {
        matches = await _smartMatchingRepository.getMatchesForDonor(
          event.userId,
        );
      }

      emit(SmartMatchingLoaded(matches: matches));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onLoadMatchStatistics(
    LoadMatchStatistics event,
    Emitter<SmartMatchingState> emit,
  ) async {
    try {
      final statistics = await _smartMatchingRepository.getMatchStatistics(
        event.userId,
        isRecipient: event.isRecipient,
      );

      emit(MatchStatisticsLoaded(statistics: statistics));
    } catch (e) {
      emit(SmartMatchingError(message: e.toString()));
    }
  }

  Future<void> _onClearMatches(
    ClearMatches event,
    Emitter<SmartMatchingState> emit,
  ) async {
    emit(SmartMatchingInitial());
  }
}
