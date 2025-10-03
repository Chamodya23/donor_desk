import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/repositories/location_repository.dart';
import '../../../../core/repositories/request_repository.dart';
import '../../../../core/repositories/donation_repository.dart';
import '../../../../core/services/smart_matching_service.dart';
import '../../../../core/models/location_model.dart';
import '../../../../core/models/request_model.dart';
import 'location_matching_event.dart';
import 'location_matching_state.dart';

class LocationMatchingBloc
    extends Bloc<LocationMatchingEvent, LocationMatchingState> {
  final LocationRepository _locationRepository;
  final RequestRepository _requestRepository;
  final DonationRepository _donationRepository;

  LocationMatchingBloc({
    required LocationRepository locationRepository,
    required RequestRepository requestRepository,
    required DonationRepository donationRepository,
  }) : _locationRepository = locationRepository,
       _requestRepository = requestRepository,
       _donationRepository = donationRepository,
       super(const LocationMatchingInitial()) {
    // Location matching events
    on<GenerateLocationMatchesForRequest>(_onGenerateLocationMatchesForRequest);
    on<GenerateLocationMatchesForDonation>(
      _onGenerateLocationMatchesForDonation,
    );
    on<GetLocationSuggestions>(_onGetLocationSuggestions);
    on<FindNearbyRequests>(_onFindNearbyRequests);
    on<FindNearbyDonors>(_onFindNearbyDonors);

    // Location management events
    on<GetDefaultLocation>(_onGetDefaultLocation);
    on<GetUserLocations>(_onGetUserLocations);
    on<CreateLocation>(_onCreateLocation);
    on<UpdateLocation>(_onUpdateLocation);
    on<SetDefaultLocation>(_onSetDefaultLocation);
    on<DeleteLocation>(_onDeleteLocation);
    on<SearchLocations>(_onSearchLocations);
    on<FindLocationsWithinRadius>(_onFindLocationsWithinRadius);
    on<RefreshLocationData>(_onRefreshLocationData);

    // Utility events
    on<ClearLocationMatching>(_onClearLocationMatching);
  }

  Future<void> _onGenerateLocationMatchesForRequest(
    GenerateLocationMatchesForRequest event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      // Get the request
      final request = await _requestRepository.getRequestById(event.requestId);
      if (request == null) {
        emit(const LocationMatchingError(message: 'Request not found'));
        return;
      }

      // Get all available donations
      final donations = await _donationRepository.getDonationsByStatus(
        'pending',
      );

      // Get all locations
      final allLocations = await _locationRepository.searchLocations(
        const LocationSearchFilters(),
      );

      // Separate recipient and donor locations
      final recipientLocations = allLocations
          .where((loc) => loc.userId == request.userId)
          .toList();
      final donorLocations = allLocations
          .where((loc) => loc.userId != request.userId)
          .toList();

      // Generate location-based matches
      final matches =
          SmartMatchingService.generateLocationBasedMatchesForRequest(
            request,
            donations,
            recipientLocations,
            donorLocations,
            maxDistanceKm: event.maxDistanceKm,
          );

      if (matches.isEmpty) {
        emit(
          const LocationMatchingEmpty(
            message: 'No location-based matches found',
          ),
        );
        return;
      }

      emit(
        LocationMatchesGenerated(
          matches: matches,
          targetId: event.requestId,
          isForRequest: true,
          maxDistanceKm: event.maxDistanceKm,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onGenerateLocationMatchesForDonation(
    GenerateLocationMatchesForDonation event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      // Get the donation
      final donation = await _donationRepository.getDonationById(
        event.donationId,
      );
      if (donation == null) {
        emit(const LocationMatchingError(message: 'Donation not found'));
        return;
      }

      // Get all approved requests
      final allRequests = await _requestRepository.getAllRequests();
      final requests = allRequests
          .where((request) => request.status == RequestStatus.approved)
          .toList();

      // Get all locations
      final allLocations = await _locationRepository.searchLocations(
        const LocationSearchFilters(),
      );

      // Separate donor and recipient locations
      final donorLocations = allLocations
          .where((loc) => loc.userId == donation.donorId)
          .toList();
      final recipientLocations = allLocations
          .where((loc) => loc.userId != donation.donorId)
          .toList();

      // Generate location-based matches
      final matches =
          SmartMatchingService.generateLocationBasedMatchesForDonation(
            donation,
            requests,
            donorLocations,
            recipientLocations,
            maxDistanceKm: event.maxDistanceKm,
          );

      if (matches.isEmpty) {
        emit(
          const LocationMatchingEmpty(
            message: 'No location-based matches found',
          ),
        );
        return;
      }

      emit(
        LocationMatchesGenerated(
          matches: matches,
          targetId: event.donationId,
          isForRequest: false,
          maxDistanceKm: event.maxDistanceKm,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onGetLocationSuggestions(
    GetLocationSuggestions event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      // Get all requests and donations
      final allRequests = await _requestRepository.getAllRequests();
      final allDonations = await _donationRepository.getDonationsByStatus(
        'pending',
      );

      // Get all locations
      final allLocations = await _locationRepository.searchLocations(
        const LocationSearchFilters(),
      );

      // Get location suggestions
      final suggestions = SmartMatchingService.getLocationSuggestions(
        event.userId,
        event.userLocation,
        allRequests,
        allDonations,
        allLocations,
        maxDistanceKm: event.maxDistanceKm,
        limit: event.limit,
      );

      if (suggestions.isEmpty) {
        emit(
          const LocationMatchingEmpty(message: 'No location suggestions found'),
        );
        return;
      }

      emit(
        LocationSuggestionsLoaded(
          suggestions: suggestions,
          userId: event.userId,
          maxDistanceKm: event.maxDistanceKm,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onFindNearbyRequests(
    FindNearbyRequests event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      // Get all approved requests
      final allRequests = await _requestRepository.getAllRequests();
      final requests = allRequests
          .where((request) => request.status == RequestStatus.approved)
          .toList();

      // Get all locations
      final allLocations = await _locationRepository.searchLocations(
        const LocationSearchFilters(),
      );

      // Find nearby requests
      final nearbyRequests = SmartMatchingService.findNearbyRequests(
        event.userLocation,
        requests,
        allLocations,
        maxDistanceKm: event.maxDistanceKm,
        limit: event.limit,
      );

      if (nearbyRequests.isEmpty) {
        emit(const LocationMatchingEmpty(message: 'No nearby requests found'));
        return;
      }

      emit(
        NearbyRequestsFound(
          requests: nearbyRequests,
          userLocation: event.userLocation,
          maxDistanceKm: event.maxDistanceKm,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onFindNearbyDonors(
    FindNearbyDonors event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      // Get all locations
      final allLocations = await _locationRepository.searchLocations(
        const LocationSearchFilters(),
      );

      // Find nearby donors
      final nearbyDonors = SmartMatchingService.findNearbyDonors(
        event.userLocation,
        allLocations,
        event.donorIds,
        maxDistanceKm: event.maxDistanceKm,
        limit: event.limit,
      );

      if (nearbyDonors.isEmpty) {
        emit(const LocationMatchingEmpty(message: 'No nearby donors found'));
        return;
      }

      emit(
        NearbyDonorsFound(
          donorIds: nearbyDonors,
          userLocation: event.userLocation,
          maxDistanceKm: event.maxDistanceKm,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onGetDefaultLocation(
    GetDefaultLocation event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      final location = await _locationRepository.getDefaultLocation(
        event.userId,
      );

      emit(DefaultLocationLoaded(location: location, userId: event.userId));
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onGetUserLocations(
    GetUserLocations event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      final locations = await _locationRepository.getUserLocations(
        event.userId,
      );
      final defaultLocation = locations
          .where((loc) => loc.isDefault)
          .firstOrNull;

      emit(
        UserLocationsLoaded(
          locations: locations,
          userId: event.userId,
          defaultLocation: defaultLocation,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onCreateLocation(
    CreateLocation event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      final createdLocation = await _locationRepository.createLocation(
        event.location,
      );

      emit(LocationCreated(location: createdLocation));
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onUpdateLocation(
    UpdateLocation event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      await _locationRepository.updateLocation(event.location);

      emit(LocationUpdated(location: event.location));
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onSetDefaultLocation(
    SetDefaultLocation event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      await _locationRepository.setDefaultLocation(
        event.userId,
        event.locationId,
      );

      emit(
        DefaultLocationSet(userId: event.userId, locationId: event.locationId),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onDeleteLocation(
    DeleteLocation event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      await _locationRepository.deleteLocation(event.locationId);

      emit(LocationDeleted(locationId: event.locationId));
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onSearchLocations(
    SearchLocations event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      final locations = await _locationRepository.searchLocations(
        event.filters,
      );

      if (locations.isEmpty) {
        emit(const LocationMatchingEmpty(message: 'No locations found'));
        return;
      }

      emit(LocationsSearched(locations: locations, filters: event.filters));
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onFindLocationsWithinRadius(
    FindLocationsWithinRadius event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      final locations = await _locationRepository.findLocationsWithinRadius(
        event.latitude,
        event.longitude,
        event.radiusKm,
        limit: event.limit,
      );

      if (locations.isEmpty) {
        emit(
          const LocationMatchingEmpty(
            message: 'No locations found within radius',
          ),
        );
        return;
      }

      emit(
        LocationsWithinRadiusFound(
          locations: locations,
          latitude: event.latitude,
          longitude: event.longitude,
          radiusKm: event.radiusKm,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  Future<void> _onRefreshLocationData(
    RefreshLocationData event,
    Emitter<LocationMatchingState> emit,
  ) async {
    try {
      emit(const LocationMatchingLoading());

      final locations = await _locationRepository.getUserLocations(
        event.userId,
      );
      final defaultLocation = locations
          .where((loc) => loc.isDefault)
          .firstOrNull;

      emit(
        LocationDataRefreshed(
          userId: event.userId,
          locations: locations,
          defaultLocation: defaultLocation,
        ),
      );
    } catch (e) {
      emit(LocationMatchingError(message: e.toString()));
    }
  }

  void _onClearLocationMatching(
    ClearLocationMatching event,
    Emitter<LocationMatchingState> emit,
  ) {
    emit(const LocationMatchingInitial());
  }
}
