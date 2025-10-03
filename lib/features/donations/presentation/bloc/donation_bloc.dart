import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/repositories/donation_repository.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../shared/enums/donation_status.dart';
import 'donation_event.dart';
import 'donation_state.dart';

class DonationBloc extends Bloc<DonationEvent, DonationState> {
  final DonationRepository _donationRepository;
  final NotificationService _notificationService;

  DonationBloc({
    required DonationRepository donationRepository,
    required NotificationService notificationService,
  }) : _donationRepository = donationRepository,
       _notificationService = notificationService,
       super(const DonationInitial()) {
    on<CreateDonationRequested>(_onCreateDonationRequested);
    on<LoadDonorDonationsRequested>(_onLoadDonorDonationsRequested);
    on<LoadRequestDonationsRequested>(_onLoadRequestDonationsRequested);
    on<LoadRecipientDonationsRequested>(_onLoadRecipientDonationsRequested);
    on<UpdateDonationStatusRequested>(_onUpdateDonationStatusRequested);
    on<DeleteDonationRequested>(_onDeleteDonationRequested);
    on<LoadDonationStatsRequested>(_onLoadDonationStatsRequested);
    on<ApproveDonationRequested>(_onApproveDonationRequested);
    on<AcceptDonationApprovalRequested>(_onAcceptDonationApprovalRequested);
    on<RejectDonationRequested>(_onRejectDonationRequested);
    on<LoadDonationsAwaitingRecipientApprovalRequested>(
      _onLoadDonationsAwaitingRecipientApprovalRequested,
    );
    on<LoadDonationsAwaitingDonorAcceptanceRequested>(
      _onLoadDonationsAwaitingDonorAcceptanceRequested,
    );
    on<LoadCompletedDonationsForRecipientRequested>(
      _onLoadCompletedDonationsForRecipientRequested,
    );
    on<LoadDonationsForRequestRequested>(_onLoadDonationsForRequestRequested);
  }

  Future<void> _onCreateDonationRequested(
    CreateDonationRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donation = await _donationRepository.createDonation(event.donation);
      emit(DonationCreated(donation: donation));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadDonorDonationsRequested(
    LoadDonorDonationsRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donations = await _donationRepository.getDonorDonations(
        event.donorId,
      );
      emit(DonationsLoaded(donations: donations));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadRequestDonationsRequested(
    LoadRequestDonationsRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donations = await _donationRepository.getRequestDonations(
        event.requestId,
      );
      emit(DonationsLoaded(donations: donations));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadRecipientDonationsRequested(
    LoadRecipientDonationsRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donations = await _donationRepository.getRecipientDonations(
        event.recipientId,
      );
      emit(DonationsLoaded(donations: donations));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onUpdateDonationStatusRequested(
    UpdateDonationStatusRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      await _donationRepository.updateDonationStatus(
        event.donationId,
        event.status,
      );

      // Reload the donation to get updated data
      final updatedDonation = await _donationRepository.getDonationById(
        event.donationId,
      );
      if (updatedDonation != null) {
        emit(DonationUpdated(donation: updatedDonation));
      }
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onDeleteDonationRequested(
    DeleteDonationRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      await _donationRepository.deleteDonation(event.donationId);
      emit(DonationDeleted(donationId: event.donationId));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadDonationStatsRequested(
    LoadDonationStatsRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final stats = await _donationRepository.getDonationStats(
        event.userId,
        event.userType,
      );
      emit(DonationStatsLoaded(stats: stats));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onApproveDonationRequested(
    ApproveDonationRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      // Update donation status to in transit (simplified workflow)
      await _donationRepository.updateDonationStatus(
        event.donationId,
        DonationStatus.inTransit,
      );

      // Get the updated donation
      final donation = await _donationRepository.getDonationById(
        event.donationId,
      );
      if (donation == null) {
        emit(const DonationFailure(message: 'Donation not found'));
        return;
      }

      // Send notification to donor
      final notification =
          NotificationService.createDonationApprovalNotification(
            donorId: donation.donorId,
            donorName: 'Donor', // You might want to get the actual donor name
            recipientId: event.recipientId,
            donationId: event.donationId,
            requestTitle: donation.itemName,
          );
      await _notificationService.sendNotification(notification);

      emit(DonationApproved(donation: donation));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onAcceptDonationApprovalRequested(
    AcceptDonationApprovalRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      // Mark donation as completed with timestamp
      await _donationRepository.markDonationAsCompleted(event.donationId);

      // Get the updated donation
      final donation = await _donationRepository.getDonationById(
        event.donationId,
      );
      if (donation == null) {
        emit(const DonationFailure(message: 'Donation not found'));
        return;
      }

      // Update the request status to completed
      await _donationRepository.updateRequestStatus(
        donation.requestId,
        'completed',
      );

      // Send notification to recipient
      final notification =
          NotificationService.createDonationApprovalAcceptedNotification(
            recipientId: donation.recipientId,
            donorName: 'Donor', // You might want to get the actual donor name
            donationId: event.donationId,
            requestTitle: donation.itemName,
          );
      await _notificationService.sendNotification(notification);

      emit(DonationApprovalAccepted(donation: donation));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onRejectDonationRequested(
    RejectDonationRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      // Update donation status to cancelled
      await _donationRepository.updateDonationStatus(
        event.donationId,
        DonationStatus.cancelled,
      );

      // Get the donation to send notification
      final donation = await _donationRepository.getDonationById(
        event.donationId,
      );
      if (donation == null) {
        emit(const DonationFailure(message: 'Donation not found'));
        return;
      }

      // Send notification to donor
      final notification =
          NotificationService.createDonationRejectedNotification(
            donorId: donation.donorId,
            recipientName:
                'Recipient', // You might want to get the actual recipient name
            donationId: event.donationId,
            requestTitle: donation.itemName,
            reason: event.reason,
          );
      await _notificationService.sendNotification(notification);

      emit(
        DonationRejected(donationId: event.donationId, reason: event.reason),
      );
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadDonationsAwaitingRecipientApprovalRequested(
    LoadDonationsAwaitingRecipientApprovalRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donations = await _donationRepository
          .getConfirmedDonationsForRecipient(event.recipientId);
      emit(DonationsLoaded(donations: donations));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadDonationsAwaitingDonorAcceptanceRequested(
    LoadDonationsAwaitingDonorAcceptanceRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donations = await _donationRepository.getInTransitDonationsForDonor(
        event.donorId,
      );
      emit(DonationsLoaded(donations: donations));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadCompletedDonationsForRecipientRequested(
    LoadCompletedDonationsForRecipientRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donations = await _donationRepository
          .getCompletedDonationsForRecipient(event.recipientId);
      emit(DonationsLoaded(donations: donations));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadDonationsForRequestRequested(
    LoadDonationsForRequestRequested event,
    Emitter<DonationState> emit,
  ) async {
    emit(const DonationLoading());

    try {
      final donations = await _donationRepository.getRequestDonations(
        event.requestId,
      );

      // Filter donations for the specific recipient
      final filteredDonations = donations
          .where((donation) => donation.recipientId == event.recipientId)
          .toList();

      emit(DonationsLoaded(donations: filteredDonations));
    } catch (e) {
      emit(DonationFailure(message: e.toString()));
    }
  }
}
