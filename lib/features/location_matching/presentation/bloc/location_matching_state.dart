import 'package:equatable/equatable.dart';
import '../../../../core/models/location_model.dart';
import '../../../../core/models/request_model.dart';
import '../../../../core/models/smart_match_model.dart';
import '../../../../core/services/location_matching_service.dart';

/// Base class for location matching states
abstract class LocationMatchingState extends Equatable {
  const LocationMatchingState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class LocationMatchingInitial extends LocationMatchingState {
  const LocationMatchingInitial();
}

/// Loading state
class LocationMatchingLoading extends LocationMatchingState {
  const LocationMatchingLoading();
}

/// State when location-based matches are generated
class LocationMatchesGenerated extends LocationMatchingState {
  final List<SmartMatchModel> matches;
  final String targetId;
  final bool isForRequest;
  final double? maxDistanceKm;

  const LocationMatchesGenerated({
    required this.matches,
    required this.targetId,
    required this.isForRequest,
    this.maxDistanceKm,
  });

  @override
  List<Object?> get props => [matches, targetId, isForRequest, maxDistanceKm];
}

/// State when location suggestions are loaded
class LocationSuggestionsLoaded extends LocationMatchingState {
  final List<LocationSuggestion> suggestions;
  final String userId;
  final double? maxDistanceKm;

  const LocationSuggestionsLoaded({
    required this.suggestions,
    required this.userId,
    this.maxDistanceKm,
  });

  @override
  List<Object?> get props => [suggestions, userId, maxDistanceKm];
}

/// State when nearby requests are found
class NearbyRequestsFound extends LocationMatchingState {
  final List<RequestModel> requests;
  final LocationModel userLocation;
  final double? maxDistanceKm;

  const NearbyRequestsFound({
    required this.requests,
    required this.userLocation,
    this.maxDistanceKm,
  });

  @override
  List<Object?> get props => [requests, userLocation, maxDistanceKm];
}

/// State when nearby donors are found
class NearbyDonorsFound extends LocationMatchingState {
  final List<String> donorIds;
  final LocationModel userLocation;
  final double? maxDistanceKm;

  const NearbyDonorsFound({
    required this.donorIds,
    required this.userLocation,
    this.maxDistanceKm,
  });

  @override
  List<Object?> get props => [donorIds, userLocation, maxDistanceKm];
}

/// State when user locations are loaded
class UserLocationsLoaded extends LocationMatchingState {
  final List<LocationModel> locations;
  final String userId;
  final LocationModel? defaultLocation;

  const UserLocationsLoaded({
    required this.locations,
    required this.userId,
    this.defaultLocation,
  });

  @override
  List<Object?> get props => [locations, userId, defaultLocation];
}

/// State when default location is loaded
class DefaultLocationLoaded extends LocationMatchingState {
  final LocationModel? location;
  final String userId;

  const DefaultLocationLoaded({this.location, required this.userId});

  @override
  List<Object?> get props => [location, userId];
}

/// State when location is created
class LocationCreated extends LocationMatchingState {
  final LocationModel location;

  const LocationCreated({required this.location});

  @override
  List<Object?> get props => [location];
}

/// State when location is updated
class LocationUpdated extends LocationMatchingState {
  final LocationModel location;

  const LocationUpdated({required this.location});

  @override
  List<Object?> get props => [location];
}

/// State when default location is set
class DefaultLocationSet extends LocationMatchingState {
  final String userId;
  final String locationId;

  const DefaultLocationSet({required this.userId, required this.locationId});

  @override
  List<Object?> get props => [userId, locationId];
}

/// State when location is deleted
class LocationDeleted extends LocationMatchingState {
  final String locationId;

  const LocationDeleted({required this.locationId});

  @override
  List<Object?> get props => [locationId];
}

/// State when locations are searched
class LocationsSearched extends LocationMatchingState {
  final List<LocationModel> locations;
  final LocationSearchFilters filters;

  const LocationsSearched({required this.locations, required this.filters});

  @override
  List<Object?> get props => [locations, filters];
}

/// State when locations within radius are found
class LocationsWithinRadiusFound extends LocationMatchingState {
  final List<LocationModel> locations;
  final double latitude;
  final double longitude;
  final double radiusKm;

  const LocationsWithinRadiusFound({
    required this.locations,
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  });

  @override
  List<Object?> get props => [locations, latitude, longitude, radiusKm];
}

/// State when location data is refreshed
class LocationDataRefreshed extends LocationMatchingState {
  final String userId;
  final List<LocationModel> locations;
  final LocationModel? defaultLocation;

  const LocationDataRefreshed({
    required this.userId,
    required this.locations,
    this.defaultLocation,
  });

  @override
  List<Object?> get props => [userId, locations, defaultLocation];
}

/// Error state
class LocationMatchingError extends LocationMatchingState {
  final String message;
  final String? code;

  const LocationMatchingError({required this.message, this.code});

  @override
  List<Object?> get props => [message, code];
}

/// Empty state (no results found)
class LocationMatchingEmpty extends LocationMatchingState {
  final String message;

  const LocationMatchingEmpty({required this.message});

  @override
  List<Object?> get props => [message];
}
