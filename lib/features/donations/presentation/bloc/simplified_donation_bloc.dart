import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/repositories/donation_repository.dart';
import '../../../../core/services/simplified_donation_workflow_service.dart';
import 'simplified_donation_event.dart';
import 'simplified_donation_state.dart';

class SimplifiedDonationBloc
    extends Bloc<SimplifiedDonationEvent, SimplifiedDonationState> {
  final SimplifiedDonationWorkflowService _workflowService;
  final DonationRepository _donationRepository;

  SimplifiedDonationBloc({
    required SimplifiedDonationWorkflowService workflowService,
    required DonationRepository donationRepository,
  }) : _workflowService = workflowService,
       _donationRepository = donationRepository,
       super(const SimplifiedDonationInitial()) {
    on<CreateAndConfirmDonationRequested>(_onCreateAndConfirmDonationRequested);
    on<StartDeliveryRequested>(_onStartDeliveryRequested);
    on<MarkAsDeliveredRequested>(_onMarkAsDeliveredRequested);
    on<CompleteDonationProcessRequested>(_onCompleteDonationProcessRequested);
    on<CancelDonationRequested>(_onCancelDonationRequested);
    on<LoadDonorDonationsRequested>(_onLoadDonorDonationsRequested);
    on<LoadRequestDonationsRequested>(_onLoadRequestDonationsRequested);
  }

  Future<void> _onCreateAndConfirmDonationRequested(
    CreateAndConfirmDonationRequested event,
    Emitter<SimplifiedDonationState> emit,
  ) async {
    emit(const SimplifiedDonationLoading());

    try {
      await _workflowService.createAndConfirmDonation(
        donorId: event.donorId,
        requestId: event.requestId,
        recipientId: event.recipientId,
        recipientName: event.recipientName,
        itemName: event.itemName,
        quantity: event.quantity,
        amount: event.amount,
        deliveryMethod: event.deliveryMethod,
        notes: event.notes,
      );

      emit(const SimplifiedDonationCreated());
    } catch (e) {
      emit(SimplifiedDonationFailure(message: e.toString()));
    }
  }

  Future<void> _onStartDeliveryRequested(
    StartDeliveryRequested event,
    Emitter<SimplifiedDonationState> emit,
  ) async {
    emit(const SimplifiedDonationLoading());

    try {
      await _workflowService.startDelivery(
        donationId: event.donationId,
        trackingNumber: event.trackingNumber,
        courierService: event.courierService,
        courierDetails: event.courierDetails,
      );

      emit(const SimplifiedDonationDeliveryStarted());
    } catch (e) {
      emit(SimplifiedDonationFailure(message: e.toString()));
    }
  }

  Future<void> _onMarkAsDeliveredRequested(
    MarkAsDeliveredRequested event,
    Emitter<SimplifiedDonationState> emit,
  ) async {
    emit(const SimplifiedDonationLoading());

    try {
      await _workflowService.markAsDelivered(
        donationId: event.donationId,
        deliveryNotes: event.deliveryNotes,
        deliveryPhotos: event.deliveryPhotos,
      );

      emit(const SimplifiedDonationDelivered());
    } catch (e) {
      emit(SimplifiedDonationFailure(message: e.toString()));
    }
  }

  Future<void> _onCompleteDonationProcessRequested(
    CompleteDonationProcessRequested event,
    Emitter<SimplifiedDonationState> emit,
  ) async {
    emit(const SimplifiedDonationLoading());

    try {
      await _workflowService.completeDonationProcess(
        donationId: event.donationId,
        completionNotes: event.completionNotes,
      );

      emit(const SimplifiedDonationCompleted());
    } catch (e) {
      emit(SimplifiedDonationFailure(message: e.toString()));
    }
  }

  Future<void> _onCancelDonationRequested(
    CancelDonationRequested event,
    Emitter<SimplifiedDonationState> emit,
  ) async {
    emit(const SimplifiedDonationLoading());

    try {
      await _workflowService.cancelDonation(
        donationId: event.donationId,
        reason: event.reason,
      );

      emit(const SimplifiedDonationCancelled());
    } catch (e) {
      emit(SimplifiedDonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadDonorDonationsRequested(
    LoadDonorDonationsRequested event,
    Emitter<SimplifiedDonationState> emit,
  ) async {
    emit(const SimplifiedDonationLoading());

    try {
      final donations = await _donationRepository.getDonorDonations(
        event.donorId,
      );
      emit(SimplifiedDonationsLoaded(donations: donations));
    } catch (e) {
      emit(SimplifiedDonationFailure(message: e.toString()));
    }
  }

  Future<void> _onLoadRequestDonationsRequested(
    LoadRequestDonationsRequested event,
    Emitter<SimplifiedDonationState> emit,
  ) async {
    emit(const SimplifiedDonationLoading());

    try {
      final donations = await _donationRepository.getRequestDonations(
        event.requestId,
      );
      emit(SimplifiedDonationsLoaded(donations: donations));
    } catch (e) {
      emit(SimplifiedDonationFailure(message: e.toString()));
    }
  }
}
