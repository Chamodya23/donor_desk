import 'package:equatable/equatable.dart';
import '../../../../core/models/donation_model.dart';

abstract class SimplifiedDonationState extends Equatable {
  const SimplifiedDonationState();

  @override
  List<Object?> get props => [];
}

class SimplifiedDonationInitial extends SimplifiedDonationState {
  const SimplifiedDonationInitial();
}

class SimplifiedDonationLoading extends SimplifiedDonationState {
  const SimplifiedDonationLoading();
}

class SimplifiedDonationCreated extends SimplifiedDonationState {
  const SimplifiedDonationCreated();
}

class SimplifiedDonationDeliveryStarted extends SimplifiedDonationState {
  const SimplifiedDonationDeliveryStarted();
}

class SimplifiedDonationDelivered extends SimplifiedDonationState {
  const SimplifiedDonationDelivered();
}

class SimplifiedDonationCompleted extends SimplifiedDonationState {
  const SimplifiedDonationCompleted();
}

class SimplifiedDonationCancelled extends SimplifiedDonationState {
  const SimplifiedDonationCancelled();
}

class SimplifiedDonationsLoaded extends SimplifiedDonationState {
  final List<DonationModel> donations;

  const SimplifiedDonationsLoaded({required this.donations});

  @override
  List<Object> get props => [donations];
}

class SimplifiedDonationFailure extends SimplifiedDonationState {
  final String message;

  const SimplifiedDonationFailure({required this.message});

  @override
  List<Object> get props => [message];
}
