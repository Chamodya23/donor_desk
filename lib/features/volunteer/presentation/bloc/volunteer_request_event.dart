import '../../../../core/models/volunteer_request_model.dart';
import '../../../../core/models/volunteer_application_model.dart';

// Base event class
abstract class VolunteerRequestEvent {}

// Create volunteer request
class CreateVolunteerRequestRequested extends VolunteerRequestEvent {
  final VolunteerRequestModel request;
  CreateVolunteerRequestRequested({required this.request});
}

// Load volunteer requests
class LoadVolunteerRequestsRequested extends VolunteerRequestEvent {}

// Load volunteer requests by recipient
class LoadVolunteerRequestsByRecipientRequested extends VolunteerRequestEvent {
  final String recipientId;
  LoadVolunteerRequestsByRecipientRequested({required this.recipientId});
}

// Load volunteer requests by type
class LoadVolunteerRequestsByTypeRequested extends VolunteerRequestEvent {
  final VolunteerRequestType type;
  LoadVolunteerRequestsByTypeRequested({required this.type});
}

// Load volunteer requests by district
class LoadVolunteerRequestsByDistrictRequested extends VolunteerRequestEvent {
  final String district;
  LoadVolunteerRequestsByDistrictRequested({required this.district});
}

// Load specific volunteer request
class LoadVolunteerRequestByIdRequested extends VolunteerRequestEvent {
  final String requestId;
  LoadVolunteerRequestByIdRequested({required this.requestId});
}

// Update volunteer request
class UpdateVolunteerRequestRequested extends VolunteerRequestEvent {
  final VolunteerRequestModel request;
  UpdateVolunteerRequestRequested({required this.request});
}

// Apply to volunteer request
class ApplyToVolunteerRequestRequested extends VolunteerRequestEvent {
  final VolunteerApplicationModel application;
  ApplyToVolunteerRequestRequested({required this.application});
}

// Withdraw application
class WithdrawApplicationRequested extends VolunteerRequestEvent {
  final String applicationId;
  final String requestId;
  final String volunteerId;
  WithdrawApplicationRequested({
    required this.applicationId,
    required this.requestId,
    required this.volunteerId,
  });
}

// Load applications for request
class LoadApplicationsForRequestRequested extends VolunteerRequestEvent {
  final String requestId;
  LoadApplicationsForRequestRequested({required this.requestId});
}

// Load applications by volunteer
class LoadApplicationsByVolunteerRequested extends VolunteerRequestEvent {
  final String volunteerId;
  LoadApplicationsByVolunteerRequested({required this.volunteerId});
}

// Accept volunteer application
class AcceptVolunteerApplicationRequested extends VolunteerRequestEvent {
  final String applicationId;
  final String requestId;
  final List<String> selectedVolunteerIds;
  AcceptVolunteerApplicationRequested({
    required this.applicationId,
    required this.requestId,
    required this.selectedVolunteerIds,
  });
}

// Reject volunteer application
class RejectVolunteerApplicationRequested extends VolunteerRequestEvent {
  final String applicationId;
  final String rejectionReason;
  RejectVolunteerApplicationRequested({
    required this.applicationId,
    required this.rejectionReason,
  });
}

// Update request status
class UpdateRequestStatusRequested extends VolunteerRequestEvent {
  final String requestId;
  final VolunteerRequestStatus status;
  UpdateRequestStatusRequested({required this.requestId, required this.status});
}

// Delete volunteer request
class DeleteVolunteerRequestRequested extends VolunteerRequestEvent {
  final String requestId;
  DeleteVolunteerRequestRequested({required this.requestId});
}
