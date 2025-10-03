import 'package:equatable/equatable.dart';
import '../../../../core/models/location_model.dart';

/// Base class for location matching events
abstract class LocationMatchingEvent extends Equatable {
  const LocationMatchingEvent();

  @override
  List<Object?> get props => [];
}

/// Event to generate location-based matches for a request
class GenerateLocationMatchesForRequest extends LocationMatchingEvent {
  final String requestId;
  final double? maxDistanceKm;

  const GenerateLocationMatchesForRequest({
    required this.requestId,
    this.maxDistanceKm,
  });

  @override
  List<Object?> get props => [requestId, maxDistanceKm];
}

/// Event to generate location-based matches for a donation
class GenerateLocationMatchesForDonation extends LocationMatchingEvent {
  final String donationId;
  final double? maxDistanceKm;

  const GenerateLocationMatchesForDonation({
    required this.donationId,
    this.maxDistanceKm,
  });

  @override
  List<Object?> get props => [donationId, maxDistanceKm];
}

/// Event to get location-based suggestions for a user
class GetLocationSuggestions extends LocationMatchingEvent {
  final String userId;
  final LocationModel userLocation;
  final double? maxDistanceKm;
  final int? limit;

  const GetLocationSuggestions({
    required this.userId,
    required this.userLocation,
    this.maxDistanceKm,
    this.limit,
  });

  @override
  List<Object?> get props => [userId, userLocation, maxDistanceKm, limit];
}

/// Event to find nearby requests
class FindNearbyRequests extends LocationMatchingEvent {
  final LocationModel userLocation;
  final double? maxDistanceKm;
  final int? limit;

  const FindNearbyRequests({
    required this.userLocation,
    this.maxDistanceKm,
    this.limit,
  });

  @override
  List<Object?> get props => [userLocation, maxDistanceKm, limit];
}

/// Event to find nearby donors
class FindNearbyDonors extends LocationMatchingEvent {
  final LocationModel userLocation;
  final List<String> donorIds;
  final double? maxDistanceKm;
  final int? limit;

  const FindNearbyDonors({
    required this.userLocation,
    required this.donorIds,
    this.maxDistanceKm,
    this.limit,
  });

  @override
  List<Object?> get props => [userLocation, donorIds, maxDistanceKm, limit];
}

/// Event to get user's default location
class GetDefaultLocation extends LocationMatchingEvent {
  final String userId;

  const GetDefaultLocation({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Event to get all user locations
class GetUserLocations extends LocationMatchingEvent {
  final String userId;

  const GetUserLocations({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Event to create a new location
class CreateLocation extends LocationMatchingEvent {
  final LocationModel location;

  const CreateLocation({required this.location});

  @override
  List<Object?> get props => [location];
}

/// Event to update a location
class UpdateLocation extends LocationMatchingEvent {
  final LocationModel location;

  const UpdateLocation({required this.location});

  @override
  List<Object?> get props => [location];
}

/// Event to set default location
class SetDefaultLocation extends LocationMatchingEvent {
  final String userId;
  final String locationId;

  const SetDefaultLocation({required this.userId, required this.locationId});

  @override
  List<Object?> get props => [userId, locationId];
}

/// Event to delete a location
class DeleteLocation extends LocationMatchingEvent {
  final String locationId;

  const DeleteLocation({required this.locationId});

  @override
  List<Object?> get props => [locationId];
}

/// Event to search locations with filters
class SearchLocations extends LocationMatchingEvent {
  final LocationSearchFilters filters;

  const SearchLocations({required this.filters});

  @override
  List<Object?> get props => [filters];
}

/// Event to find locations within radius
class FindLocationsWithinRadius extends LocationMatchingEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;
  final int? limit;

  const FindLocationsWithinRadius({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
    this.limit,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm, limit];
}

/// Event to clear location matching state
class ClearLocationMatching extends LocationMatchingEvent {
  const ClearLocationMatching();
}

/// Event to refresh location data
class RefreshLocationData extends LocationMatchingEvent {
  final String userId;

  const RefreshLocationData({required this.userId});

  @override
  List<Object?> get props => [userId];
}
