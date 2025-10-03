import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/volunteer_request_service.dart';
import 'volunteer_request_event.dart';
import 'volunteer_request_state.dart';

class VolunteerRequestBloc
    extends Bloc<VolunteerRequestEvent, VolunteerRequestState> {
  final VolunteerRequestService _volunteerRequestService;

  VolunteerRequestBloc({
    required VolunteerRequestService volunteerRequestService,
  }) : _volunteerRequestService = volunteerRequestService,
       super(VolunteerRequestInitial()) {
    // Create volunteer request
    on<CreateVolunteerRequestRequested>(_onCreateVolunteerRequest);

    // Load volunteer requests
    on<LoadVolunteerRequestsRequested>(_onLoadVolunteerRequests);

    // Load volunteer requests by recipient
    on<LoadVolunteerRequestsByRecipientRequested>(
      _onLoadVolunteerRequestsByRecipient,
    );

    // Load volunteer requests by type
    on<LoadVolunteerRequestsByTypeRequested>(_onLoadVolunteerRequestsByType);

    // Load volunteer requests by district
    on<LoadVolunteerRequestsByDistrictRequested>(
      _onLoadVolunteerRequestsByDistrict,
    );

    // Load specific volunteer request
    on<LoadVolunteerRequestByIdRequested>(_onLoadVolunteerRequestById);

    // Update volunteer request
    on<UpdateVolunteerRequestRequested>(_onUpdateVolunteerRequest);

    // Apply to volunteer request
    on<ApplyToVolunteerRequestRequested>(_onApplyToVolunteerRequest);

    // Withdraw application
    on<WithdrawApplicationRequested>(_onWithdrawApplication);

    // Load applications for request
    on<LoadApplicationsForRequestRequested>(_onLoadApplicationsForRequest);

    // Load applications by volunteer
    on<LoadApplicationsByVolunteerRequested>(_onLoadApplicationsByVolunteer);

    // Accept volunteer application
    on<AcceptVolunteerApplicationRequested>(_onAcceptVolunteerApplication);

    // Reject volunteer application
    on<RejectVolunteerApplicationRequested>(_onRejectVolunteerApplication);

    // Update request status
    on<UpdateRequestStatusRequested>(_onUpdateRequestStatus);

    // Delete volunteer request
    on<DeleteVolunteerRequestRequested>(_onDeleteVolunteerRequest);
  }

  Future<void> _onCreateVolunteerRequest(
    CreateVolunteerRequestRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final requestId = await _volunteerRequestService.createVolunteerRequest(
        event.request,
      );
      emit(VolunteerRequestCreated(requestId: requestId));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteerRequests(
    LoadVolunteerRequestsRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final requests = await _volunteerRequestService.getAllVolunteerRequests();
      emit(VolunteerRequestsLoaded(requests: requests));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteerRequestsByRecipient(
    LoadVolunteerRequestsByRecipientRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final requests = await _volunteerRequestService
          .getVolunteerRequestsByRecipient(event.recipientId);
      emit(VolunteerRequestsLoaded(requests: requests));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteerRequestsByType(
    LoadVolunteerRequestsByTypeRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final requests = await _volunteerRequestService
          .getVolunteerRequestsByType(event.type);
      emit(VolunteerRequestsLoaded(requests: requests));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteerRequestsByDistrict(
    LoadVolunteerRequestsByDistrictRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final requests = await _volunteerRequestService
          .getVolunteerRequestsByDistrict(event.district);
      emit(VolunteerRequestsLoaded(requests: requests));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadVolunteerRequestById(
    LoadVolunteerRequestByIdRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final request = await _volunteerRequestService.getVolunteerRequestById(
        event.requestId,
      );
      if (request != null) {
        emit(VolunteerRequestLoaded(request: request));
      } else {
        emit(VolunteerRequestFailure(message: 'Volunteer request not found'));
      }
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onUpdateVolunteerRequest(
    UpdateVolunteerRequestRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      await _volunteerRequestService.updateVolunteerRequest(event.request);
      emit(VolunteerRequestUpdated());
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onApplyToVolunteerRequest(
    ApplyToVolunteerRequestRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final applicationId = await _volunteerRequestService
          .applyToVolunteerRequest(event.application);
      emit(VolunteerApplicationCreated(applicationId: applicationId));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onWithdrawApplication(
    WithdrawApplicationRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      await _volunteerRequestService.withdrawApplication(
        event.applicationId,
        event.requestId,
        event.volunteerId,
      );
      emit(VolunteerApplicationWithdrawn());
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadApplicationsForRequest(
    LoadApplicationsForRequestRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final applications = await _volunteerRequestService
          .getApplicationsForRequest(event.requestId);
      emit(VolunteerApplicationsLoaded(applications: applications));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadApplicationsByVolunteer(
    LoadApplicationsByVolunteerRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      final applications = await _volunteerRequestService
          .getApplicationsByVolunteer(event.volunteerId);
      emit(VolunteerApplicationsLoaded(applications: applications));
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onAcceptVolunteerApplication(
    AcceptVolunteerApplicationRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      await _volunteerRequestService.acceptVolunteerApplication(
        event.applicationId,
        event.requestId,
        event.selectedVolunteerIds,
      );
      emit(VolunteerApplicationAccepted());
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onRejectVolunteerApplication(
    RejectVolunteerApplicationRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      await _volunteerRequestService.rejectVolunteerApplication(
        event.applicationId,
        event.rejectionReason,
      );
      emit(VolunteerApplicationRejected());
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onUpdateRequestStatus(
    UpdateRequestStatusRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      await _volunteerRequestService.updateRequestStatus(
        event.requestId,
        event.status,
      );
      emit(VolunteerRequestStatusUpdated());
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }

  Future<void> _onDeleteVolunteerRequest(
    DeleteVolunteerRequestRequested event,
    Emitter<VolunteerRequestState> emit,
  ) async {
    emit(VolunteerRequestLoading());
    try {
      await _volunteerRequestService.deleteVolunteerRequest(event.requestId);
      emit(VolunteerRequestDeleted());
    } catch (e) {
      emit(VolunteerRequestFailure(message: e.toString()));
    }
  }
}
