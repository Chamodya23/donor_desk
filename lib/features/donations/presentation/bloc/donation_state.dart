import 'package:equatable/equatable.dart';
import '../../../../core/models/donation_model.dart';

abstract class DonationState extends Equatable {
  const DonationState();

  @override
  List<Object?> get props => [];
}

class DonationInitial extends DonationState {
  const DonationInitial();
}

class DonationLoading extends DonationState {
  const DonationLoading();
}

class DonationsLoaded extends DonationState {
  final List<DonationModel> donations;

  const DonationsLoaded({required this.donations});

  @override
  List<Object?> get props => [donations];
}

class DonationCreated extends DonationState {
  final DonationModel donation;

  const DonationCreated({required this.donation});

  @override
  List<Object?> get props => [donation];
}

class DonationUpdated extends DonationState {
  final DonationModel donation;

  const DonationUpdated({required this.donation});

  @override
  List<Object?> get props => [donation];
}

class DonationDeleted extends DonationState {
  final String donationId;

  const DonationDeleted({required this.donationId});

  @override
  List<Object?> get props => [donationId];
}

class DonationStatsLoaded extends DonationState {
  final Map<String, dynamic> stats;

  const DonationStatsLoaded({required this.stats});

  @override
  List<Object?> get props => [stats];
}

class DonationFailure extends DonationState {
  final String message;

  const DonationFailure({required this.message});

  @override
  List<Object?> get props => [message];
}

class DonationApproved extends DonationState {
  final DonationModel donation;

  const DonationApproved({required this.donation});

  @override
  List<Object?> get props => [donation];
}

class DonationApprovalAccepted extends DonationState {
  final DonationModel donation;

  const DonationApprovalAccepted({required this.donation});

  @override
  List<Object?> get props => [donation];
}

class DonationRejected extends DonationState {
  final String donationId;
  final String reason;

  const DonationRejected({required this.donationId, required this.reason});

  @override
  List<Object?> get props => [donationId, reason];
}
