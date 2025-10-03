import 'package:equatable/equatable.dart';
import '../../../../core/models/donation_model.dart';

abstract class SimplifiedDonationEvent extends Equatable {
  const SimplifiedDonationEvent();

  @override
  List<Object?> get props => [];
}

class CreateAndConfirmDonationRequested extends SimplifiedDonationEvent {
  final String donorId;
  final String requestId;
  final String recipientId;
  final String recipientName;
  final String itemName;
  final int quantity;
  final double amount;
  final DeliveryMethod deliveryMethod;
  final String? notes;

  const CreateAndConfirmDonationRequested({
    required this.donorId,
    required this.requestId,
    required this.recipientId,
    required this.recipientName,
    required this.itemName,
    required this.quantity,
    required this.amount,
    required this.deliveryMethod,
    this.notes,
  });

  @override
  List<Object?> get props => [
    donorId,
    requestId,
    recipientId,
    recipientName,
    itemName,
    quantity,
    amount,
    deliveryMethod,
    notes,
  ];
}

class StartDeliveryRequested extends SimplifiedDonationEvent {
  final String donationId;
  final String? trackingNumber;
  final String? courierService;
  final String? courierDetails;

  const StartDeliveryRequested({
    required this.donationId,
    this.trackingNumber,
    this.courierService,
    this.courierDetails,
  });

  @override
  List<Object?> get props => [
    donationId,
    trackingNumber,
    courierService,
    courierDetails,
  ];
}

class MarkAsDeliveredRequested extends SimplifiedDonationEvent {
  final String donationId;
  final String? deliveryNotes;
  final List<String>? deliveryPhotos;

  const MarkAsDeliveredRequested({
    required this.donationId,
    this.deliveryNotes,
    this.deliveryPhotos,
  });

  @override
  List<Object?> get props => [donationId, deliveryNotes, deliveryPhotos];
}

class CompleteDonationProcessRequested extends SimplifiedDonationEvent {
  final String donationId;
  final String? completionNotes;

  const CompleteDonationProcessRequested({
    required this.donationId,
    this.completionNotes,
  });

  @override
  List<Object?> get props => [donationId, completionNotes];
}

class CancelDonationRequested extends SimplifiedDonationEvent {
  final String donationId;
  final String? reason;

  const CancelDonationRequested({required this.donationId, this.reason});

  @override
  List<Object?> get props => [donationId, reason];
}

class LoadDonorDonationsRequested extends SimplifiedDonationEvent {
  final String donorId;

  const LoadDonorDonationsRequested({required this.donorId});

  @override
  List<Object> get props => [donorId];
}

class LoadRequestDonationsRequested extends SimplifiedDonationEvent {
  final String requestId;

  const LoadRequestDonationsRequested({required this.requestId});

  @override
  List<Object> get props => [requestId];
}
