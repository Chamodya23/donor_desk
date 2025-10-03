import 'package:equatable/equatable.dart';
import '../../../../core/models/donation_model.dart';
import '../../../../shared/enums/donation_status.dart';

abstract class DonationEvent extends Equatable {
  const DonationEvent();

  @override
  List<Object?> get props => [];
}

class CreateDonationRequested extends DonationEvent {
  final DonationModel donation;

  const CreateDonationRequested({required this.donation});

  @override
  List<Object?> get props => [donation];
}

class LoadDonorDonationsRequested extends DonationEvent {
  final String donorId;

  const LoadDonorDonationsRequested({required this.donorId});

  @override
  List<Object?> get props => [donorId];
}

class LoadRequestDonationsRequested extends DonationEvent {
  final String requestId;

  const LoadRequestDonationsRequested({required this.requestId});

  @override
  List<Object?> get props => [requestId];
}

class LoadRecipientDonationsRequested extends DonationEvent {
  final String recipientId;

  const LoadRecipientDonationsRequested({required this.recipientId});

  @override
  List<Object?> get props => [recipientId];
}

class UpdateDonationStatusRequested extends DonationEvent {
  final String donationId;
  final DonationStatus status;

  const UpdateDonationStatusRequested({
    required this.donationId,
    required this.status,
  });

  @override
  List<Object?> get props => [donationId, status];
}

class DeleteDonationRequested extends DonationEvent {
  final String donationId;

  const DeleteDonationRequested({required this.donationId});

  @override
  List<Object?> get props => [donationId];
}

class LoadDonationStatsRequested extends DonationEvent {
  final String userId;
  final String userType;

  const LoadDonationStatsRequested({
    required this.userId,
    required this.userType,
  });

  @override
  List<Object?> get props => [userId, userType];
}

class ApproveDonationRequested extends DonationEvent {
  final String donationId;
  final String recipientId;

  const ApproveDonationRequested({
    required this.donationId,
    required this.recipientId,
  });

  @override
  List<Object?> get props => [donationId, recipientId];
}

class AcceptDonationApprovalRequested extends DonationEvent {
  final String donationId;
  final String donorId;

  const AcceptDonationApprovalRequested({
    required this.donationId,
    required this.donorId,
  });

  @override
  List<Object?> get props => [donationId, donorId];
}

class RejectDonationRequested extends DonationEvent {
  final String donationId;
  final String recipientId;
  final String reason;

  const RejectDonationRequested({
    required this.donationId,
    required this.recipientId,
    required this.reason,
  });

  @override
  List<Object?> get props => [donationId, recipientId, reason];
}

class LoadDonationsAwaitingRecipientApprovalRequested extends DonationEvent {
  final String recipientId;

  const LoadDonationsAwaitingRecipientApprovalRequested({
    required this.recipientId,
  });

  @override
  List<Object?> get props => [recipientId];
}

class LoadDonationsAwaitingDonorAcceptanceRequested extends DonationEvent {
  final String donorId;

  const LoadDonationsAwaitingDonorAcceptanceRequested({required this.donorId});

  @override
  List<Object?> get props => [donorId];
}

class LoadCompletedDonationsForRecipientRequested extends DonationEvent {
  final String recipientId;

  const LoadCompletedDonationsForRecipientRequested({
    required this.recipientId,
  });

  @override
  List<Object?> get props => [recipientId];
}

class LoadDonationsForRequestRequested extends DonationEvent {
  final String requestId;
  final String recipientId;

  const LoadDonationsForRequestRequested({
    required this.requestId,
    required this.recipientId,
  });

  @override
  List<Object?> get props => [requestId, recipientId];
}
