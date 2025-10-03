import '../models/volunteer_request_model.dart';
import '../models/volunteer_application_model.dart';
import '../repositories/volunteer_request_repository.dart';
import '../repositories/volunteer_application_repository.dart';
import '../exceptions/firestore_exception.dart';

class VolunteerRequestService {
  final VolunteerRequestRepository _volunteerRequestRepository;
  final VolunteerApplicationRepository _volunteerApplicationRepository;

  VolunteerRequestService({
    required VolunteerRequestRepository volunteerRequestRepository,
    required VolunteerApplicationRepository volunteerApplicationRepository,
  }) : _volunteerRequestRepository = volunteerRequestRepository,
       _volunteerApplicationRepository = volunteerApplicationRepository;

  // Create a new volunteer request
  Future<String> createVolunteerRequest(VolunteerRequestModel request) async {
    try {
      return await _volunteerRequestRepository.createVolunteerRequest(request);
    } catch (e) {
      throw FirestoreException(
        'Failed to create volunteer request: ${e.toString()}',
      );
    }
  }

  // Get all volunteer requests
  Future<List<VolunteerRequestModel>> getAllVolunteerRequests() async {
    try {
      return await _volunteerRequestRepository.getAllVolunteerRequests();
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer requests: ${e.toString()}',
      );
    }
  }

  // Get volunteer requests by recipient
  Future<List<VolunteerRequestModel>> getVolunteerRequestsByRecipient(
    String recipientId,
  ) async {
    try {
      return await _volunteerRequestRepository.getVolunteerRequestsByRecipient(
        recipientId,
      );
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch recipient volunteer requests: ${e.toString()}',
      );
    }
  }

  // Get volunteer requests by type
  Future<List<VolunteerRequestModel>> getVolunteerRequestsByType(
    VolunteerRequestType type,
  ) async {
    try {
      return await _volunteerRequestRepository.getVolunteerRequestsByType(type);
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer requests by type: ${e.toString()}',
      );
    }
  }

  // Get volunteer requests by district
  Future<List<VolunteerRequestModel>> getVolunteerRequestsByDistrict(
    String district,
  ) async {
    try {
      return await _volunteerRequestRepository.getVolunteerRequestsByDistrict(
        district,
      );
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer requests by district: ${e.toString()}',
      );
    }
  }

  // Get a specific volunteer request
  Future<VolunteerRequestModel?> getVolunteerRequestById(String id) async {
    try {
      return await _volunteerRequestRepository.getVolunteerRequestById(id);
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer request: ${e.toString()}',
      );
    }
  }

  // Update volunteer request
  Future<void> updateVolunteerRequest(VolunteerRequestModel request) async {
    try {
      await _volunteerRequestRepository.updateVolunteerRequest(request);
    } catch (e) {
      throw FirestoreException(
        'Failed to update volunteer request: ${e.toString()}',
      );
    }
  }

  // Apply to volunteer request
  Future<String> applyToVolunteerRequest(
    VolunteerApplicationModel application,
  ) async {
    try {
      // Check if volunteer has already applied
      final hasApplied = await _volunteerApplicationRepository
          .hasVolunteerApplied(
            application.volunteerRequestId,
            application.volunteerId,
          );

      if (hasApplied) {
        throw FirestoreException(
          'You have already applied to this volunteer request',
        );
      }

      // Create application
      final applicationId = await _volunteerApplicationRepository
          .createVolunteerApplication(application);

      // Add volunteer to request's applied list
      await _volunteerRequestRepository.addVolunteerApplication(
        application.volunteerRequestId,
        application.volunteerId,
      );

      return applicationId;
    } catch (e) {
      throw FirestoreException(
        'Failed to apply to volunteer request: ${e.toString()}',
      );
    }
  }

  // Withdraw application
  Future<void> withdrawApplication(
    String applicationId,
    String requestId,
    String volunteerId,
  ) async {
    try {
      // Update application status
      await _volunteerApplicationRepository.updateApplicationStatus(
        applicationId,
        VolunteerApplicationStatus.withdrawn,
      );

      // Remove volunteer from request's applied list
      await _volunteerRequestRepository.removeVolunteerApplication(
        requestId,
        volunteerId,
      );
    } catch (e) {
      throw FirestoreException(
        'Failed to withdraw application: ${e.toString()}',
      );
    }
  }

  // Get applications for a request
  Future<List<VolunteerApplicationModel>> getApplicationsForRequest(
    String requestId,
  ) async {
    try {
      return await _volunteerApplicationRepository.getApplicationsByRequestId(
        requestId,
      );
    } catch (e) {
      throw FirestoreException('Failed to fetch applications: ${e.toString()}');
    }
  }

  // Get applications by volunteer
  Future<List<VolunteerApplicationModel>> getApplicationsByVolunteer(
    String volunteerId,
  ) async {
    try {
      return await _volunteerApplicationRepository.getApplicationsByVolunteerId(
        volunteerId,
      );
    } catch (e) {
      throw FirestoreException(
        'Failed to fetch volunteer applications: ${e.toString()}',
      );
    }
  }

  // Accept volunteer application
  Future<void> acceptVolunteerApplication(
    String applicationId,
    String requestId,
    List<String> selectedVolunteerIds,
  ) async {
    try {
      // Update application status
      await _volunteerApplicationRepository.updateApplicationStatus(
        applicationId,
        VolunteerApplicationStatus.accepted,
      );

      // Update request with selected volunteers
      await _volunteerRequestRepository.selectVolunteers(
        requestId,
        selectedVolunteerIds,
      );
    } catch (e) {
      throw FirestoreException(
        'Failed to accept volunteer application: ${e.toString()}',
      );
    }
  }

  // Reject volunteer application
  Future<void> rejectVolunteerApplication(
    String applicationId,
    String rejectionReason,
  ) async {
    try {
      await _volunteerApplicationRepository.updateApplicationStatus(
        applicationId,
        VolunteerApplicationStatus.rejected,
        rejectionReason: rejectionReason,
      );
    } catch (e) {
      throw FirestoreException(
        'Failed to reject volunteer application: ${e.toString()}',
      );
    }
  }

  // Update request status
  Future<void> updateRequestStatus(
    String requestId,
    VolunteerRequestStatus status,
  ) async {
    try {
      await _volunteerRequestRepository.updateRequestStatus(requestId, status);
    } catch (e) {
      throw FirestoreException(
        'Failed to update request status: ${e.toString()}',
      );
    }
  }

  // Delete volunteer request
  Future<void> deleteVolunteerRequest(String id) async {
    try {
      // First delete all applications for this request
      final applications = await _volunteerApplicationRepository
          .getApplicationsByRequestId(id);
      for (final application in applications) {
        await _volunteerApplicationRepository.deleteApplication(application.id);
      }

      // Then delete the request
      await _volunteerRequestRepository.deleteVolunteerRequest(id);
    } catch (e) {
      throw FirestoreException(
        'Failed to delete volunteer request: ${e.toString()}',
      );
    }
  }

  // Stream volunteer requests for real-time updates
  Stream<List<VolunteerRequestModel>> streamVolunteerRequests() {
    return _volunteerRequestRepository.streamVolunteerRequests();
  }

  // Stream volunteer requests by recipient
  Stream<List<VolunteerRequestModel>> streamVolunteerRequestsByRecipient(
    String recipientId,
  ) {
    return _volunteerRequestRepository.streamVolunteerRequestsByRecipient(
      recipientId,
    );
  }

  // Stream pending volunteer requests for volunteers
  Stream<List<VolunteerRequestModel>> streamPendingVolunteerRequests() {
    return _volunteerRequestRepository.streamPendingVolunteerRequests();
  }

  // Stream applications for a request
  Stream<List<VolunteerApplicationModel>> streamApplicationsForRequest(
    String requestId,
  ) {
    return _volunteerApplicationRepository.streamApplicationsByRequestId(
      requestId,
    );
  }

  // Stream applications by volunteer
  Stream<List<VolunteerApplicationModel>> streamApplicationsByVolunteer(
    String volunteerId,
  ) {
    return _volunteerApplicationRepository.streamApplicationsByVolunteerId(
      volunteerId,
    );
  }
}
