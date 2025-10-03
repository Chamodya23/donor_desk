import '../../../../core/models/volunteer_request_model.dart';
import '../../../../core/models/volunteer_application_model.dart';

// Base state class
abstract class VolunteerRequestState {}

// Initial state
class VolunteerRequestInitial extends VolunteerRequestState {}

// Loading state
class VolunteerRequestLoading extends VolunteerRequestState {}

// Volunteer request created
class VolunteerRequestCreated extends VolunteerRequestState {
  final String requestId;
  VolunteerRequestCreated({required this.requestId});
}

// Volunteer requests loaded
class VolunteerRequestsLoaded extends VolunteerRequestState {
  final List<VolunteerRequestModel> requests;
  VolunteerRequestsLoaded({required this.requests});
}

// Single volunteer request loaded
class VolunteerRequestLoaded extends VolunteerRequestState {
  final VolunteerRequestModel request;
  VolunteerRequestLoaded({required this.request});
}

// Volunteer request updated
class VolunteerRequestUpdated extends VolunteerRequestState {}

// Volunteer request deleted
class VolunteerRequestDeleted extends VolunteerRequestState {}

// Volunteer request status updated
class VolunteerRequestStatusUpdated extends VolunteerRequestState {}

// Volunteer application created
class VolunteerApplicationCreated extends VolunteerRequestState {
  final String applicationId;
  VolunteerApplicationCreated({required this.applicationId});
}

// Volunteer application withdrawn
class VolunteerApplicationWithdrawn extends VolunteerRequestState {}

// Volunteer application accepted
class VolunteerApplicationAccepted extends VolunteerRequestState {}

// Volunteer application rejected
class VolunteerApplicationRejected extends VolunteerRequestState {}

// Volunteer applications loaded
class VolunteerApplicationsLoaded extends VolunteerRequestState {
  final List<VolunteerApplicationModel> applications;
  VolunteerApplicationsLoaded({required this.applications});
}

// Failure state
class VolunteerRequestFailure extends VolunteerRequestState {
  final String message;
  VolunteerRequestFailure({required this.message});
}
